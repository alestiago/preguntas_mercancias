import 'dart:io';

import 'package:flutter/services.dart';

/// Loads Roboto and Material Icons from the Flutter SDK, so text and icons look
/// as they do in the app. Tests otherwise draw every glyph as a box.
///
/// Call it in `setUpAll`.
Future<void> loadAppFonts() async {
  final fonts = Directory(
    '${_flutterRoot()}/bin/cache/artifacts/material_fonts',
  );
  if (!fonts.existsSync()) {
    throw StateError('Material fonts not found in ${fonts.path}.');
  }

  final roboto = FontLoader('Roboto');
  for (final weight in ['Regular', 'Medium', 'Bold', 'Black']) {
    roboto.addFont(_read('${fonts.path}/Roboto-$weight.ttf'));
  }
  await roboto.load();
  await (FontLoader(
    'MaterialIcons',
  )..addFont(_read('${fonts.path}/MaterialIcons-Regular.otf'))).load();
}

Future<ByteData> _read(String path) async {
  return ByteData.sublistView(await File(path).readAsBytes());
}

/// The Flutter SDK running the tests: from FLUTTER_ROOT, or above the test
/// runner (`<sdk>/bin/cache/artifacts/engine/<platform>/flutter_tester`).
String _flutterRoot() {
  final fromEnvironment = Platform.environment['FLUTTER_ROOT'];
  if (fromEnvironment != null && fromEnvironment.isNotEmpty) {
    return fromEnvironment;
  }
  var directory = File(Platform.resolvedExecutable).parent;
  while (directory.parent.path != directory.path) {
    if (File('${directory.path}/bin/flutter').existsSync()) {
      return directory.path;
    }
    directory = directory.parent;
  }
  throw StateError('Cannot find the Flutter SDK. Set FLUTTER_ROOT.');
}
