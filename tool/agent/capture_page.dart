// Captures a web page with Chrome through the DevTools protocol, after the
// Flutter app on it has drawn. Used by web_screenshot.sh.
//
//   dart run tool/agent/capture_page.dart <url> <out.png> <width> <height> \
//       [--step <step>]...
//
// Steps run in order after the app has drawn, before the final capture:
//
//   click:X,Y      click at X,Y (logical pixels from the top left)
//   hover:X,Y      move the mouse to X,Y without clicking, to see hover states
//   type:TEXT      type TEXT into whatever has focus
//   wait:SECONDS   wait, for example for a search or an animation
//   shot:FILE.png  capture now as well
//
// Errors the page logs to its console, and uncaught exceptions, are printed
// to stderr, so a failure in the real app shows up.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

const _chromeEnvironment = 'CHROME';
const _defaultChrome =
    '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome';

Future<void> main(List<String> arguments) async {
  if (arguments.length < 4 || arguments.length.isOdd) {
    stderr.writeln(
      'Usage: capture_page.dart <url> <out.png> <width> <height> '
      '[--step <step>]...',
    );
    exit(2);
  }
  final [url, out, width, height, ...rest] = arguments;
  final steps = <String>[];
  for (var index = 0; index < rest.length; index += 2) {
    if (rest[index] != '--step') {
      stderr.writeln('Unknown option: ${rest[index]}');
      exit(2);
    }
    steps.add(rest[index + 1]);
  }
  final profile = await Directory.systemTemp.createTemp('capture_page');
  final port = await _freePort();
  final chrome = await Process.start(
    Platform.environment[_chromeEnvironment] ?? _defaultChrome,
    [
      '--headless=new',
      '--remote-debugging-port=$port',
      '--user-data-dir=${profile.path}',
      '--no-first-run',
      '--hide-scrollbars',
      'about:blank',
    ],
  );
  try {
    final page = await _connect(port);
    await page.send('Emulation.setDeviceMetricsOverride', {
      'width': int.parse(width),
      'height': int.parse(height),
      'deviceScaleFactor': 1,
      'mobile': false,
    });
    await page.send('Runtime.enable');
    await page.send('Page.navigate', {'url': url});
    await _waitForFlutter(page);
    for (final step in steps) {
      await _run(page, step);
    }
    await _capture(page, out);
    await page.close();
  } finally {
    chrome.kill();
    await chrome.exitCode;
    await profile.delete(recursive: true);
  }
}

Future<void> _run(_Page page, String step) async {
  final separator = step.indexOf(':');
  final kind = separator < 0 ? step : step.substring(0, separator);
  final argument = separator < 0 ? '' : step.substring(separator + 1);
  switch (kind) {
    case 'click':
      final [x, y] = argument.split(',').map(double.parse).toList();
      for (final type in ['mouseMoved', 'mousePressed', 'mouseReleased']) {
        await page.send('Input.dispatchMouseEvent', {
          'type': type,
          'x': x,
          'y': y,
          'button': 'left',
          'buttons': type == 'mousePressed' ? 1 : 0,
          'clickCount': 1,
        });
      }
      await Future<void>.delayed(const Duration(milliseconds: 500));
    case 'hover':
      final [x, y] = argument.split(',').map(double.parse).toList();
      await page.send('Input.dispatchMouseEvent', {
        'type': 'mouseMoved',
        'x': x,
        'y': y,
      });
      await Future<void>.delayed(const Duration(milliseconds: 500));
    case 'type':
      await page.send('Input.insertText', {'text': argument});
      await Future<void>.delayed(const Duration(milliseconds: 500));
    case 'wait':
      await Future<void>.delayed(
        Duration(milliseconds: (double.parse(argument) * 1000).round()),
      );
    case 'shot':
      await _capture(page, argument);
    default:
      throw ArgumentError.value(step, 'step', 'Unknown step');
  }
}

Future<void> _capture(_Page page, String path) async {
  final shot = await page.send('Page.captureScreenshot', {'format': 'png'});
  await File(path).writeAsBytes(base64Decode(shot['data'] as String));
}

/// Waits until Flutter has created its view and the page has been still for a
/// moment, so fonts and images have arrived.
Future<void> _waitForFlutter(_Page page) async {
  final deadline = DateTime.now().add(const Duration(seconds: 30));
  while (DateTime.now().isBefore(deadline)) {
    final result = await page.send('Runtime.evaluate', {
      'expression':
          "document.querySelector('flutter-view, flt-glass-pane') !== null",
      'returnByValue': true,
    });
    if ((result['result'] as Map)['value'] == true) {
      await Future<void>.delayed(const Duration(seconds: 2));
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 250));
  }
  throw TimeoutException('Flutter did not start within 30 seconds.');
}

Future<_Page> _connect(int port) async {
  final client = HttpClient();
  final deadline = DateTime.now().add(const Duration(seconds: 15));
  while (true) {
    try {
      final request = await client.getUrl(
        Uri.parse('http://127.0.0.1:$port/json/list'),
      );
      final response = await request.close();
      final targets =
          jsonDecode(await response.transform(utf8.decoder).join()) as List;
      final target = targets.cast<Map<String, Object?>>().firstWhere(
        (target) => target['type'] == 'page',
      );
      client.close();
      return _Page(
        await WebSocket.connect(target['webSocketDebuggerUrl']! as String),
      );
    } on Object {
      if (DateTime.now().isAfter(deadline)) {
        rethrow;
      }
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
  }
}

Future<int> _freePort() async {
  final socket = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
  final port = socket.port;
  await socket.close();
  return port;
}

/// One page, spoken to with DevTools protocol commands.
final class _Page {
  _Page(this._socket) {
    _socket.listen((message) {
      final json = jsonDecode(message as String) as Map<String, Object?>;
      _reportPageError(json);
      final pending = _pending.remove(json['id']);
      if (pending == null) {
        return;
      }
      if (json['error'] case final error?) {
        pending.completeError(StateError('$error'));
      } else {
        pending.complete((json['result'] ?? {}) as Map<String, Object?>);
      }
    });
  }

  final WebSocket _socket;
  final _pending = <int, Completer<Map<String, Object?>>>{};
  var _nextId = 0;

  Future<Map<String, Object?>> send(
    String method, [
    Map<String, Object?> parameters = const {},
  ]) {
    final id = ++_nextId;
    final completer = _pending[id] = Completer();
    _socket.add(jsonEncode({'id': id, 'method': method, 'params': parameters}));
    return completer.future.timeout(const Duration(seconds: 30));
  }

  Future<void> close() => _socket.close();

  /// Prints console errors and uncaught exceptions of the page to stderr.
  static void _reportPageError(Map<String, Object?> json) {
    final parameters = json['params'];
    if (parameters is! Map<String, Object?>) {
      return;
    }
    switch (json['method']) {
      case 'Runtime.exceptionThrown':
        final details = parameters['exceptionDetails'] as Map?;
        final exception = details?['exception'] as Map?;
        stderr.writeln(
          'Page exception: ${exception?['description'] ?? details?['text']}',
        );
      case 'Runtime.consoleAPICalled' when parameters['type'] == 'error':
        final arguments = (parameters['args'] as List? ?? const [])
            .cast<Map>()
            .map((argument) => argument['value'] ?? argument['description']);
        stderr.writeln('Page console error: ${arguments.join(' ')}');
    }
  }
}
