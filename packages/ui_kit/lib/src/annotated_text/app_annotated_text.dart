import 'dart:ui' show BoxHeightStyle;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../theme/ui_kit_theme.dart';
import 'app_text_decoration.dart';

/// Text in which some words or phrases carry an annotation: a decoration, a
/// dotted underline by default, and a callback when they are tapped, for
/// example to show what they mean.
///
/// It takes its [text] as a string, unlike other components, because the
/// annotations are ranges of that text (ADR 0006). It inherits the surrounding
/// text style.
///
/// Screen readers present each annotation as a link. Keyboard focus does not
/// reach annotations, so what an annotation opens must not be the only way to
/// get to it.
class AppAnnotatedText extends StatefulWidget {
  const AppAnnotatedText({
    super.key,
    required this.text,
    this.annotations = const [],
    this.style,
  });

  final String text;

  /// In the order they appear in [text], without overlapping.
  final List<AppTextAnnotation> annotations;
  final AppAnnotatedTextStyle? style;

  @override
  State<AppAnnotatedText> createState() => _AppAnnotatedTextState();
}

class _AppAnnotatedTextState extends State<AppAnnotatedText> {
  final _recognizers = <TapGestureRecognizer>[];

  @override
  void initState() {
    super.initState();
    _syncRecognizers();
  }

  @override
  void didUpdateWidget(AppAnnotatedText oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncRecognizers();
  }

  @override
  void dispose() {
    for (final recognizer in _recognizers) {
      recognizer.dispose();
    }
    super.dispose();
  }

  void _syncRecognizers() {
    assert(_annotationsAreValid());
    final annotations = widget.annotations;
    while (_recognizers.length > annotations.length) {
      _recognizers.removeLast().dispose();
    }
    while (_recognizers.length < annotations.length) {
      _recognizers.add(TapGestureRecognizer());
    }
    for (var index = 0; index < annotations.length; index++) {
      _recognizers[index].onTap = annotations[index].onTap;
    }
  }

  bool _annotationsAreValid() {
    var previousEnd = 0;
    for (final annotation in widget.annotations) {
      final range = annotation.range;
      if (!range.isValid || range.isCollapsed) {
        throw ArgumentError.value(range, 'annotations', 'Must not be empty.');
      }
      if (range.start < previousEnd || range.end > widget.text.length) {
        throw ArgumentError.value(
          range,
          'annotations',
          'Must be inside the text, in order and without overlapping.',
        );
      }
      previousEnd = range.end;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final style = AppAnnotatedTextStyle.of(context).merge(widget.style);
    final textStyle = DefaultTextStyle.of(context).style.merge(style.textStyle);
    final text = widget.text;
    final annotations = widget.annotations;

    final spans = <InlineSpan>[];
    final decorations = <_PaintedDecoration>[];
    var cursor = 0;
    for (var index = 0; index < annotations.length; index++) {
      final annotation = annotations[index];
      if (annotation.range.start > cursor) {
        spans.add(
          TextSpan(text: text.substring(cursor, annotation.range.start)),
        );
      }
      final annotationStyle = annotation.selected
          ? style.annotationTextStyle?.merge(
                  style.selectedAnnotationTextStyle,
                ) ??
                style.selectedAnnotationTextStyle
          : style.annotationTextStyle;
      spans.add(
        TextSpan(
          text: annotation.range.textInside(text),
          style: annotationStyle,
          recognizer: _recognizers[index],
          mouseCursor: SystemMouseCursors.click,
          semanticsLabel: annotation.semanticLabel,
        ),
      );
      final decoration = annotation.selected
          ? style.selectedAnnotationDecoration
          : style.annotationDecoration;
      if (decoration != null) {
        decorations.add(
          _PaintedDecoration(
            range: annotation.range,
            decoration: decoration,
            textStyle: textStyle.merge(annotationStyle),
          ),
        );
      }
      cursor = annotation.range.end;
    }
    if (cursor < text.length) {
      spans.add(TextSpan(text: text.substring(cursor)));
    }

    return DefaultTextStyle.merge(
      style: style.textStyle,
      child: _TextDecorations(
        decorations: decorations,
        child: Text.rich(TextSpan(children: spans)),
      ),
    );
  }
}

/// A decoration to paint over a range of the text.
@immutable
class _PaintedDecoration {
  const _PaintedDecoration({
    required this.range,
    required this.decoration,
    required this.textStyle,
  });

  final TextRange range;
  final AppTextDecoration decoration;
  final TextStyle textStyle;

  @override
  bool operator ==(Object other) =>
      other is _PaintedDecoration &&
      other.range == range &&
      other.decoration == decoration &&
      other.textStyle == textStyle;

  @override
  int get hashCode => Object.hash(range, decoration, textStyle);
}

/// Paints decorations behind and in front of the paragraph below it.
class _TextDecorations extends SingleChildRenderObjectWidget {
  const _TextDecorations({required this.decorations, required super.child});

  final List<_PaintedDecoration> decorations;

  @override
  _RenderTextDecorations createRenderObject(BuildContext context) {
    return _RenderTextDecorations(decorations);
  }

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderTextDecorations renderObject,
  ) {
    renderObject.decorations = decorations;
  }
}

class _RenderTextDecorations extends RenderProxyBox {
  _RenderTextDecorations(this._decorations);

  List<_PaintedDecoration> _decorations;
  set decorations(List<_PaintedDecoration> value) {
    if (listEquals(value, _decorations)) {
      return;
    }
    _decorations = value;
    markNeedsPaint();
  }

  /// The distance from the baseline to the bottom of the glyph boxes, by
  /// text style, for the text scaler in [_descentsScaler].
  final _descents = <TextStyle, double>{};
  TextScaler? _descentsScaler;

  double _descentOf(TextStyle style, TextScaler textScaler) {
    if (textScaler != _descentsScaler) {
      _descents.clear();
      _descentsScaler = textScaler;
    }
    return _descents.putIfAbsent(style, () {
      final painter = TextPainter(
        text: TextSpan(text: 'x', style: style),
        textDirection: TextDirection.ltr,
        textScaler: textScaler,
      )..layout();
      final box = painter
          .getBoxesForSelection(
            const TextSelection(baseOffset: 0, extentOffset: 1),
            boxHeightStyle: BoxHeightStyle.tight,
          )
          .single;
      final baseline = painter.computeDistanceToActualBaseline(
        TextBaseline.alphabetic,
      );
      painter.dispose();
      return box.bottom - baseline;
    });
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final paragraph = _paragraphBelow(child);
    if (_decorations.isEmpty || paragraph == null) {
      super.paint(context, offset);
      return;
    }

    // Text may sit below other boxes, such as a mouse region in a selection
    // area, so map its boxes rather than assume it fills this one.
    final transform = paragraph.getTransformTo(this);
    final lines = [
      for (final painted in _decorations)
        [
          for (final box in paragraph.getBoxesForSelection(
            TextSelection(
              baseOffset: painted.range.start,
              extentOffset: painted.range.end,
            ),
            boxHeightStyle: BoxHeightStyle.tight,
          ))
            AppTextLine(
              rect: MatrixUtils.transformRect(transform, box.toRect()),
              // The paragraph doesn't tell where each line's baseline is, but
              // runs of one style keep it at the same distance from the bottom
              // of their box.
              baseline:
                  MatrixUtils.transformPoint(
                    transform,
                    Offset(0, box.bottom),
                  ).dy -
                  _descentOf(painted.textStyle, paragraph.textScaler),
            ).shift(offset),
        ],
    ];

    for (final (index, painted) in _decorations.indexed) {
      painted.decoration.paintBehind(
        context.canvas,
        lines[index],
        painted.textStyle,
      );
    }
    super.paint(context, offset);
    // Read the canvas again: painting the text may have started a new layer.
    for (final (index, painted) in _decorations.indexed) {
      painted.decoration.paintInFront(
        context.canvas,
        lines[index],
        painted.textStyle,
      );
    }
  }

  static RenderParagraph? _paragraphBelow(RenderObject? node) {
    while (node != null) {
      if (node is RenderParagraph) {
        return node;
      }
      RenderObject? next;
      node.visitChildren((child) => next ??= child);
      node = next;
    }
    return null;
  }
}

/// A part of an [AppAnnotatedText] that the user can tap.
@immutable
class AppTextAnnotation {
  const AppTextAnnotation({
    required this.range,
    required this.onTap,
    this.selected = false,
    this.semanticLabel,
  });

  /// The annotated characters, as UTF-16 indices into the text, like
  /// [String.substring].
  final TextRange range;
  final VoidCallback onTap;

  /// Whether what the annotation opened is showing, such as its definition,
  /// so the user sees where it came from.
  final bool selected;

  /// What screen readers say instead of the annotated words.
  final String? semanticLabel;
}

@immutable
class AppAnnotatedTextStyle {
  const AppAnnotatedTextStyle({
    this.textStyle,
    this.annotationTextStyle,
    this.selectedAnnotationTextStyle,
    this.annotationDecoration,
    this.selectedAnnotationDecoration,
  });

  /// The style that the theme gives to every [AppAnnotatedText].
  static AppAnnotatedTextStyle of(BuildContext context) {
    return _defaultsOf(context)
        .merge(UiKitTheme.of(context).annotatedTextStyle);
  }

  static AppAnnotatedTextStyle _defaultsOf(BuildContext context) {
    final colors = UiKitTheme.of(context).colors;
    final underline = AppDottedUnderline(color: colors.accent);
    return AppAnnotatedTextStyle(
      annotationDecoration: underline,
      selectedAnnotationDecoration: AppTextDecoration.combine([
        AppTextHighlight(
          color: colors.accentContainer,
          radius: const Radius.circular(4),
          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
        ),
        underline,
      ]),
    );
  }

  /// The whole text, over the surrounding text style.
  final TextStyle? textStyle;

  /// The words of the annotations, over [textStyle]. Decorations go in
  /// [annotationDecoration]: a `decoration` here would add Flutter's own
  /// underline.
  final TextStyle? annotationTextStyle;

  /// The words of a selected annotation, over [annotationTextStyle].
  final TextStyle? selectedAnnotationTextStyle;

  /// What annotations draw around their words. The default keeps the color
  /// and weight of the text and only adds a dotted underline, so reading isn't
  /// interrupted.
  final AppTextDecoration? annotationDecoration;

  /// Replaces [annotationDecoration] while an annotation is selected. Use
  /// [AppTextDecoration.combine] to keep the underline.
  final AppTextDecoration? selectedAnnotationDecoration;

  AppAnnotatedTextStyle merge(AppAnnotatedTextStyle? other) {
    return AppAnnotatedTextStyle(
      textStyle: textStyle?.merge(other?.textStyle) ?? other?.textStyle,
      annotationTextStyle:
          annotationTextStyle?.merge(other?.annotationTextStyle) ??
          other?.annotationTextStyle,
      selectedAnnotationTextStyle:
          selectedAnnotationTextStyle?.merge(
            other?.selectedAnnotationTextStyle,
          ) ??
          other?.selectedAnnotationTextStyle,
      annotationDecoration: other?.annotationDecoration ?? annotationDecoration,
      selectedAnnotationDecoration:
          other?.selectedAnnotationDecoration ?? selectedAnnotationDecoration,
    );
  }
}
