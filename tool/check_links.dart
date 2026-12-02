// Fails if a relative link in a Markdown file of the repository points to a
// file or folder that doesn't exist.
//
//   dart run tool/check_links.dart
import 'dart:io';

/// Files whose links are placeholders, not paths.
const _templates = {'docs/decisions/TEMPLATE.md'};

final _link = RegExp(r'\]\(([^)\s]+)\)');

/// Code blocks and code spans, where links are examples.
final _code = RegExp(r'```.*?```|`[^`\n]*`', dotAll: true);

Future<void> main() async {
  final root = File.fromUri(Platform.script).parent.parent;
  final listing = await Process.run('git', [
    'ls-files',
    '--cached',
    '--others',
    '--exclude-standard',
    '--',
    '*.md',
  ], workingDirectory: root.path);
  if (listing.exitCode != 0) {
    stderr.write(listing.stderr);
    exit(listing.exitCode);
  }

  final broken = <String>[];
  for (final path in (listing.stdout as String).split('\n')) {
    final file = File('${root.path}/$path');
    if (path.isEmpty || _templates.contains(path) || !file.existsSync()) {
      continue;
    }
    for (final match in _link.allMatches(
      file.readAsStringSync().replaceAll(_code, ''),
    )) {
      final target = match.group(1)!.split('#').first;
      if (target.isEmpty ||
          target.contains('://') ||
          target.startsWith('mailto:')) {
        continue;
      }
      final resolved = file.parent.uri.resolve(target).toFilePath();
      if (!File(resolved).existsSync() && !Directory(resolved).existsSync()) {
        broken.add('$path: ${match.group(1)}');
      }
    }
  }

  if (broken.isEmpty) {
    stdout.writeln('All relative links resolve.');
    return;
  }
  stderr
    ..writeln('Broken links (point them at the new path, or drop the link):')
    ..writeln(broken.map((link) => '  $link').join('\n'));
  exit(1);
}
