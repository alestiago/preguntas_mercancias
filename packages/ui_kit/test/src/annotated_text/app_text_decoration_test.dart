import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

/// Paints [decoration] around [lines] in a box of its own.
class _DecorationPainter extends CustomPainter {
  _DecorationPainter(this.decoration, this.lines);

  final AppTextDecoration decoration;
  final List<AppTextLine> lines;

  @override
  void paint(Canvas canvas, Size size) {
    const style = TextStyle(color: Colors.black);
    decoration.paintBehind(canvas, lines, style);
    decoration.paintInFront(canvas, lines, style);
  }

  @override
  bool shouldRepaint(_DecorationPainter oldDelegate) => true;
}

Future<RenderObject> _paint(
  WidgetTester tester,
  AppTextDecoration decoration,
  List<AppTextLine> lines,
) async {
  await tester.pumpWidget(
    CustomPaint(painter: _DecorationPainter(decoration, lines)),
  );
  return tester.renderObject(find.byType(CustomPaint));
}

void main() {
  group('AppDotSpacing', () {
    test('a gap puts as many dots as fit, from edge to edge', () {
      // Dots of 2 with a gap of 2 take 4 each: 20 / 4 + 1 = 6 dots.
      expect(const AppDotSpacing.gap(2).centersBetween(0, 20, dotDiameter: 2), [
        0,
        4,
        8,
        12,
        16,
        20,
      ]);
    });

    test('a gap that does not divide the width grows a little', () {
      final centers = const AppDotSpacing.gap(2)
          .centersBetween(0, 10, dotDiameter: 2);

      expect(centers, [0, 5, 10]);
    });

    test('a count spreads exactly that many dots', () {
      expect(
        const AppDotSpacing.count(3).centersBetween(10, 30, dotDiameter: 2),
        [10, 20, 30],
      );
    });

    test('a single dot, or a word narrower than one, is centered', () {
      expect(
        const AppDotSpacing.count(1).centersBetween(0, 10, dotDiameter: 2),
        [5],
      );
      expect(const AppDotSpacing.gap(2).centersBetween(4, 2, dotDiameter: 4), [
        3,
      ]);
    });

    test('compares by value', () {
      expect(const AppDotSpacing.gap(2), const AppDotSpacing.gap(2));
      expect(const AppDotSpacing.gap(2), isNot(const AppDotSpacing.count(2)));
    });
  });

  group('AppDottedUnderline', () {
    testWidgets('paints dots of its size below each line', (tester) async {
      final renderObject = await _paint(
        tester,
        const AppDottedUnderline(
          color: Colors.teal,
          dotDiameter: 4,
          spacing: AppDotSpacing.count(2),
          offset: 3,
        ),
        const [
          AppTextLine(rect: Rect.fromLTRB(10, 0, 30, 24), baseline: 20),
          AppTextLine(rect: Rect.fromLTRB(0, 30, 8, 54), baseline: 50),
        ],
      );

      // The dots start 3 below each baseline, their edges on the edges of the
      // words.
      expect(
        renderObject,
        paints
          ..circle(x: 12, y: 25, radius: 2, color: Colors.teal)
          ..circle(x: 28, y: 25, radius: 2, color: Colors.teal)
          ..circle(x: 2, y: 55, radius: 2, color: Colors.teal)
          ..circle(x: 6, y: 55, radius: 2, color: Colors.teal),
      );
    });

    testWidgets('takes the color of the text by default', (tester) async {
      final renderObject = await _paint(
        tester,
        const AppDottedUnderline(spacing: AppDotSpacing.count(1)),
        const [AppTextLine(rect: Rect.fromLTRB(0, 0, 20, 20), baseline: 16)],
      );

      expect(renderObject, paints..circle(color: Colors.black));
    });

    test('compares by value', () {
      expect(
        const AppDottedUnderline(dotDiameter: 3),
        const AppDottedUnderline(dotDiameter: 3),
      );
      expect(
        const AppDottedUnderline(dotDiameter: 3),
        isNot(const AppDottedUnderline(dotDiameter: 2)),
      );
    });
  });

  group('AppTextHighlight', () {
    testWidgets('paints a rounded background around each line', (tester) async {
      final renderObject = await _paint(
        tester,
        const AppTextHighlight(
          color: Colors.amber,
          radius: Radius.circular(4),
          padding: EdgeInsets.all(2),
        ),
        const [AppTextLine(rect: Rect.fromLTRB(10, 0, 30, 20), baseline: 16)],
      );

      expect(
        renderObject,
        paints..rrect(
          rrect: RRect.fromLTRBR(8, -2, 32, 22, const Radius.circular(4)),
          color: Colors.amber,
        ),
      );
    });
  });

  group('AppTextDecoration.combine', () {
    testWidgets('paints every background before any foreground', (
      tester,
    ) async {
      final renderObject = await _paint(
        tester,
        const AppTextDecoration.combine([
          AppDottedUnderline(color: Colors.teal),
          AppTextHighlight(color: Colors.amber),
        ]),
        const [AppTextLine(rect: Rect.fromLTRB(0, 0, 20, 20), baseline: 16)],
      );

      expect(
        renderObject,
        paints
          ..rrect(color: Colors.amber)
          ..circle(color: Colors.teal),
      );
    });

    test('compares by value', () {
      expect(
        const AppTextDecoration.combine([AppTextHighlight()]),
        const AppTextDecoration.combine([AppTextHighlight()]),
      );
    });
  });
}
