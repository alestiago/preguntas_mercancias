import 'package:flutter/widgets.dart';
import 'package:flutter/rendering.dart';

import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_kit/flutter_test_kit.dart';

void main() {
  test('screenshot tests only run in a screenshot run', () {
    // verify.sh never sets the variable, so the gate never takes screenshots.
    expect(screenshotDirectory, isNull);
  });

  testWidgets('decodes the images on screen', (tester) async {
    final png = Uint8List.fromList(const [
      137,
      80,
      78,
      71,
      13,
      10,
      26,
      10,
      0,
      0,
      0,
      13,
      73,
      72,
      68,
      82,
      0,
      0,
      0,
      2,
      0,
      0,
      0,
      2,
      8,
      2,
      0,
      0,
      0,
      253,
      212,
      154,
      115,
      0,
      0,
      0,
      16,
      73,
      68,
      65,
      84,
      120,
      156,
      99,
      252,
      207,
      0,
      2,
      76,
      96,
      146,
      1,
      0,
      13,
      29,
      1,
      3,
      130,
      201,
      113,
      255,
      0,
      0,
      0,
      0,
      73,
      69,
      78,
      68,
      174,
      66,
      96,
      130,
    ]);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: Image.memory(png)),
      ),
    );
    expect(
      tester.renderObject<RenderImage>(find.byType(RawImage)).image,
      isNull,
    );

    await decodeImages(tester);

    expect(
      tester.renderObject<RenderImage>(find.byType(RawImage)).image,
      isNotNull,
    );
  });
}
