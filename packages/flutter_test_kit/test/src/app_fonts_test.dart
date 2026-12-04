import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_kit/flutter_test_kit.dart';

/// Bundles the SDK's Roboto as a package font, as a package's pubspec would.
class _PackageFontBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    if (key == 'FontManifest.json') {
      return ByteData.sublistView(
        utf8.encode(
          jsonEncode([
            {
              'family': 'packages/some_kit/Bundled',
              'fonts': [
                {'asset': 'roboto'},
              ],
            },
          ]),
        ),
      );
    }
    // The test runner is inside the SDK: <sdk>/bin/cache/artifacts/engine/….
    var root = File(Platform.resolvedExecutable).parent;
    while (!File('${root.path}/bin/flutter').existsSync()) {
      root = root.parent;
    }
    return ByteData.sublistView(
      File('${root.path}/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf')
          .readAsBytesSync(),
    );
  }
}

void main() {
  setUpAll(() => loadAppFonts(bundle: _PackageFontBundle()));

  testWidgets('real fonts give text real widths', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('iiii', style: TextStyle(fontFamily: 'Roboto')),
              Text('MMMM', style: TextStyle(fontFamily: 'Roboto')),
            ],
          ),
        ),
      ),
    );

    // The test font draws every glyph as the same square.
    expect(
      tester.getSize(find.text('iiii')).width,
      lessThan(tester.getSize(find.text('MMMM')).width),
    );
  });

  testWidgets('loads the fonts that packages bundle', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'iiii',
                style: TextStyle(fontFamily: 'packages/some_kit/Bundled'),
              ),
              Text(
                'MMMM',
                style: TextStyle(fontFamily: 'packages/some_kit/Bundled'),
              ),
            ],
          ),
        ),
      ),
    );

    expect(
      tester.getSize(find.text('iiii')).width,
      lessThan(tester.getSize(find.text('MMMM')).width),
    );
  });
}
