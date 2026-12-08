import 'dart:ui' show BoxHeightStyle;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../helpers/pump_ui_kit.dart';

const _text = 'Durante las maniobras de RCP, según la ERC.';

TextRange _rangeOf(String words) {
  final start = _text.indexOf(words);
  return TextRange(start: start, end: start + words.length);
}

/// The span that shows [words], among the spans of the only paragraph.
TextSpan _spanOf(WidgetTester tester, String words) {
  final paragraph = tester.renderObject<RenderParagraph>(find.byType(RichText));
  TextSpan? found;
  paragraph.text.visitChildren((span) {
    if (span is TextSpan && span.text == words) {
      found = span;
      return false;
    }
    return true;
  });
  return found!;
}

void main() {
  testWidgets('shows the whole text', (tester) async {
    await tester.pumpUiKit(
      AppAnnotatedText(
        text: _text,
        annotations: [AppTextAnnotation(range: _rangeOf('RCP'), onTap: () {})],
      ),
    );

    expect(find.text(_text, findRichText: true), findsOneWidget);
  });

  testWidgets('calls the callback of the tapped annotation only', (
    tester,
  ) async {
    final tapped = <String>[];
    await tester.pumpUiKit(
      AppAnnotatedText(
        text: _text,
        annotations: [
          AppTextAnnotation(
            range: _rangeOf('RCP'),
            onTap: () => tapped.add('RCP'),
          ),
          AppTextAnnotation(
            range: _rangeOf('ERC'),
            onTap: () => tapped.add('ERC'),
          ),
        ],
      ),
    );

    await tester.tapOnText(find.textRange.ofSubstring('ERC'));
    await tester.tapOnText(find.textRange.ofSubstring('maniobras'));

    expect(tapped, ['ERC']);
  });

  testWidgets('calls the latest callback after a rebuild', (tester) async {
    final tapped = <String>[];
    Widget build(String name) => AppAnnotatedText(
      text: _text,
      annotations: [
        AppTextAnnotation(
          range: _rangeOf('RCP'),
          onTap: () => tapped.add(name),
        ),
      ],
    );

    await tester.pumpUiKit(build('first'));
    await tester.pumpUiKit(build('second'));
    await tester.tapOnText(find.textRange.ofSubstring('RCP'));

    expect(tapped, ['second']);
  });

  testWidgets('can lose its annotations', (tester) async {
    await tester.pumpUiKit(
      AppAnnotatedText(
        text: _text,
        annotations: [AppTextAnnotation(range: _rangeOf('RCP'), onTap: () {})],
      ),
    );
    await tester.pumpUiKit(const AppAnnotatedText(text: _text));

    expect(_spanOf(tester, _text).recognizer, isNull);
  });

  testWidgets('underlines annotations with dots in the accent color', (
    tester,
  ) async {
    await tester.pumpUiKit(
      AppAnnotatedText(
        text: _text,
        annotations: [AppTextAnnotation(range: _rangeOf('RCP'), onTap: () {})],
      ),
    );

    expect(
      tester.renderObject(find.byType(AppAnnotatedText)),
      paints
        ..paragraph()
        ..circle(color: testTheme.colors.accent),
    );
    expect(
      _spanOf(tester, 'RCP').style,
      isNull,
      reason: 'keeps the color and weight of the text',
    );
  });

  testWidgets('highlights a selected annotation behind its text', (
    tester,
  ) async {
    await tester.pumpUiKit(
      AppAnnotatedText(
        text: _text,
        annotations: [
          AppTextAnnotation(
            range: _rangeOf('RCP'),
            onTap: () {},
            selected: true,
          ),
        ],
      ),
    );

    expect(
      tester.renderObject(find.byType(AppAnnotatedText)),
      paints
        ..rrect(color: testTheme.colors.accentContainer)
        ..paragraph()
        ..circle(color: testTheme.colors.accent),
    );
  });

  testWidgets('decorates each line that an annotation covers', (tester) async {
    final decoration = _RecordingDecoration();
    await tester.pumpUiKit(
      Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 160,
          child: AppAnnotatedText(
            text: _text,
            annotations: [
              AppTextAnnotation(
                range: _rangeOf('las maniobras de RCP'),
                onTap: () {},
              ),
            ],
            style: AppAnnotatedTextStyle(annotationDecoration: decoration),
          ),
        ),
      ),
    );

    final paragraph = tester.renderObject<RenderParagraph>(
      find.byType(RichText),
    );
    final range = _rangeOf('las maniobras de RCP');
    final boxes = paragraph.getBoxesForSelection(
      TextSelection(baseOffset: range.start, extentOffset: range.end),
      boxHeightStyle: BoxHeightStyle.tight,
    );
    final origin = tester.getTopLeft(find.byType(AppAnnotatedText));

    expect(boxes, hasLength(greaterThan(1)), reason: 'the words wrap');
    expect(decoration.behind.map((line) => line.rect), [
      for (final box in boxes) box.toRect().shift(origin),
    ]);
    for (final line in decoration.behind) {
      expect(line.baseline, inExclusiveRange(line.rect.top, line.rect.bottom));
    }
    expect(decoration.inFront, decoration.behind);
  });

  testWidgets('tells decorations where the baseline is', (tester) async {
    final decoration = _RecordingDecoration();
    await tester.pumpUiKit(
      Align(
        alignment: Alignment.topLeft,
        child: AppAnnotatedText(
          text: _text,
          annotations: [
            AppTextAnnotation(range: _rangeOf('Durante'), onTap: () {}),
          ],
          style: AppAnnotatedTextStyle(annotationDecoration: decoration),
        ),
      ),
    );

    final paragraph = tester.renderObject<RenderParagraph>(
      find.byType(RichText),
    );
    final painter = TextPainter(
      text: paragraph.text,
      textDirection: paragraph.textDirection,
      textScaler: paragraph.textScaler,
    )..layout(maxWidth: paragraph.size.width);
    addTearDown(painter.dispose);
    final baseline = painter.computeDistanceToActualBaseline(
      TextBaseline.alphabetic,
    );

    expect(
      decoration.behind.single.baseline,
      moreOrLessEquals(
        tester.getTopLeft(find.byType(AppAnnotatedText)).dy + baseline,
      ),
    );
  });

  testWidgets('paints nothing around annotations without a decoration', (
    tester,
  ) async {
    await tester.pumpUiKit(
      AppAnnotatedText(
        text: _text,
        annotations: [AppTextAnnotation(range: _rangeOf('RCP'), onTap: () {})],
        style: const AppAnnotatedTextStyle(
          annotationDecoration: AppTextDecoration.combine([]),
        ),
      ),
    );

    expect(
      tester.renderObject(find.byType(AppAnnotatedText)),
      isNot(paints..circle()),
    );
  });

  testWidgets('presents annotations to screen readers as links', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpUiKit(
      AppAnnotatedText(
        text: _text,
        annotations: [
          AppTextAnnotation(
            range: _rangeOf('RCP'),
            onTap: () {},
            semanticLabel: 'RCP, ver definición',
          ),
        ],
      ),
    );

    expect(
      find.semantics.byLabel('RCP, ver definición').evaluate().single,
      isSemantics(isLink: true, hasTapAction: true),
    );
    semantics.dispose();
  });

  testWidgets('merges its style over the defaults', (tester) async {
    await tester.pumpUiKit(
      AppAnnotatedText(
        text: _text,
        annotations: [AppTextAnnotation(range: _rangeOf('RCP'), onTap: () {})],
        style: const AppAnnotatedTextStyle(
          textStyle: TextStyle(fontSize: 22),
          annotationDecoration: AppDottedUnderline(color: Colors.purple),
        ),
      ),
    );

    expect(
      tester.renderObject(find.byType(AppAnnotatedText)),
      paints
        ..paragraph()
        ..circle(color: Colors.purple),
    );
    final paragraph = tester.renderObject<RenderParagraph>(
      find.byType(RichText),
    );
    expect(paragraph.text.style!.fontSize, 22);
  });

  testWidgets('rejects annotations that overlap', (tester) async {
    await tester.pumpUiKit(
      AppAnnotatedText(
        text: _text,
        annotations: [
          AppTextAnnotation(range: _rangeOf('RCP, según'), onTap: () {}),
          AppTextAnnotation(range: _rangeOf('según'), onTap: () {}),
        ],
      ),
    );

    expect(tester.takeException(), isArgumentError);
  });

  testWidgets('rejects annotations outside the text', (tester) async {
    await tester.pumpUiKit(
      AppAnnotatedText(
        text: _text,
        annotations: [
          AppTextAnnotation(
            range: TextRange(start: 40, end: _text.length + 1),
            onTap: () {},
          ),
        ],
      ),
    );

    expect(tester.takeException(), isArgumentError);
  });
}

/// Records where it was asked to paint.
class _RecordingDecoration extends AppTextDecoration {
  final behind = <AppTextLine>[];
  final inFront = <AppTextLine>[];

  @override
  void paintBehind(
    Canvas canvas,
    List<AppTextLine> lines,
    TextStyle textStyle,
  ) {
    behind
      ..clear()
      ..addAll(lines);
  }

  @override
  void paintInFront(
    Canvas canvas,
    List<AppTextLine> lines,
    TextStyle textStyle,
  ) {
    inFront
      ..clear()
      ..addAll(lines);
  }
}
