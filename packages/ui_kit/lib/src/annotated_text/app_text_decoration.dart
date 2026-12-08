import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// What an annotation of an `AppAnnotatedText` draws around its words, such as
/// an underline or a highlight.
///
/// A decoration paints behind the text, in front of it, or both, so that a
/// highlight and an underline combine without hiding the text. Combine several
/// with [AppTextDecoration.combine].
///
/// Subclasses may paint anything. Give them value equality, so the text only
/// repaints when a decoration really changes.
@immutable
abstract class AppTextDecoration {
  const AppTextDecoration();

  /// Paints [decorations] in order: first what each one paints behind the
  /// text, then what each one paints in front of it.
  const factory AppTextDecoration.combine(List<AppTextDecoration> decorations) =
      _CombinedTextDecoration;

  /// Paints before the text.
  ///
  /// [lines] holds one entry per line that the annotation covers, in the
  /// coordinates of [canvas]. [textStyle] is the resolved style of the
  /// annotated words.
  void paintBehind(
    Canvas canvas,
    List<AppTextLine> lines,
    TextStyle textStyle,
  ) {}

  /// Paints after the text. See [paintBehind] for the arguments.
  void paintInFront(
    Canvas canvas,
    List<AppTextLine> lines,
    TextStyle textStyle,
  ) {}
}

/// Where the annotated words sit on one line of text.
@immutable
class AppTextLine {
  const AppTextLine({required this.rect, required this.baseline});

  /// Around the glyphs: from the left of the first to the right of the last,
  /// and from the top of the tallest letters to the bottom of descenders.
  final Rect rect;

  /// The vertical position of the alphabetic baseline.
  final double baseline;

  AppTextLine shift(Offset offset) =>
      AppTextLine(rect: rect.shift(offset), baseline: baseline + offset.dy);

  @override
  bool operator ==(Object other) =>
      other is AppTextLine && other.rect == rect && other.baseline == baseline;

  @override
  int get hashCode => Object.hash(rect, baseline);

  @override
  String toString() => 'AppTextLine($rect, baseline: $baseline)';
}

final class _CombinedTextDecoration extends AppTextDecoration {
  const _CombinedTextDecoration(this.decorations);

  final List<AppTextDecoration> decorations;

  @override
  void paintBehind(
    Canvas canvas,
    List<AppTextLine> lines,
    TextStyle textStyle,
  ) {
    for (final decoration in decorations) {
      decoration.paintBehind(canvas, lines, textStyle);
    }
  }

  @override
  void paintInFront(
    Canvas canvas,
    List<AppTextLine> lines,
    TextStyle textStyle,
  ) {
    for (final decoration in decorations) {
      decoration.paintInFront(canvas, lines, textStyle);
    }
  }

  @override
  bool operator ==(Object other) =>
      other is _CombinedTextDecoration &&
      listEquals(other.decorations, decorations);

  @override
  int get hashCode => Object.hashAll(decorations);
}

/// A row of round dots under the text.
final class AppDottedUnderline extends AppTextDecoration {
  const AppDottedUnderline({
    this.color,
    this.dotDiameter = 2,
    this.spacing = const AppDotSpacing.gap(2),
    this.offset = 3,
  }) : assert(dotDiameter > 0);

  /// The color of the dots. Null uses the color of the text.
  final Color? color;
  final double dotDiameter;

  /// How the dots spread over each line.
  final AppDotSpacing spacing;

  /// The distance from the baseline to the top of the dots.
  final double offset;

  @override
  void paintInFront(
    Canvas canvas,
    List<AppTextLine> lines,
    TextStyle textStyle,
  ) {
    final paint = Paint()
      ..color = color ?? textStyle.color ?? const Color(0xFF000000);
    final radius = dotDiameter / 2;
    for (final line in lines) {
      final y = line.baseline + offset + radius;
      final centers = spacing.centersBetween(
        line.rect.left + radius,
        line.rect.right - radius,
        dotDiameter: dotDiameter,
      );
      for (final x in centers) {
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  @override
  bool operator ==(Object other) =>
      other is AppDottedUnderline &&
      other.color == color &&
      other.dotDiameter == dotDiameter &&
      other.spacing == spacing &&
      other.offset == offset;

  @override
  int get hashCode => Object.hash(color, dotDiameter, spacing, offset);
}

/// How the dots of an [AppDottedUnderline] spread over a line. Either way,
/// the first and the last dot sit on the edges of the words.
@immutable
sealed class AppDotSpacing {
  const AppDotSpacing();

  /// At least [gap] between dots, so longer words get more dots.
  const factory AppDotSpacing.gap(double gap) = _GapDotSpacing;

  /// Exactly [count] dots on each line, whatever its width.
  const factory AppDotSpacing.count(int count) = _CountDotSpacing;

  /// The horizontal centers of the dots, from the center of the first dot,
  /// [start], to the center of the last one, [end].
  List<double> centersBetween(
    double start,
    double end, {
    required double dotDiameter,
  });

  static List<double> _spread(double start, double end, int count) {
    if (count == 1 || end <= start) {
      return [(start + end) / 2];
    }
    final step = (end - start) / (count - 1);
    return [for (var index = 0; index < count; index++) start + index * step];
  }
}

final class _GapDotSpacing extends AppDotSpacing {
  const _GapDotSpacing(this.gap) : assert(gap >= 0);

  final double gap;

  @override
  List<double> centersBetween(
    double start,
    double end, {
    required double dotDiameter,
  }) {
    final width = end - start;
    final count = width <= 0 ? 1 : (width / (dotDiameter + gap)).floor() + 1;
    return AppDotSpacing._spread(start, end, count);
  }

  @override
  bool operator ==(Object other) => other is _GapDotSpacing && other.gap == gap;

  @override
  int get hashCode => gap.hashCode;
}

final class _CountDotSpacing extends AppDotSpacing {
  const _CountDotSpacing(this.count) : assert(count > 0);

  final int count;

  @override
  List<double> centersBetween(
    double start,
    double end, {
    required double dotDiameter,
  }) {
    return AppDotSpacing._spread(start, end, count);
  }

  @override
  bool operator ==(Object other) =>
      other is _CountDotSpacing && other.count == count;

  @override
  int get hashCode => count.hashCode;
}

/// A rounded background behind the text.
final class AppTextHighlight extends AppTextDecoration {
  const AppTextHighlight({
    this.color,
    this.radius = Radius.zero,
    this.padding = EdgeInsets.zero,
  });

  /// The color of the background. Null uses the color of the text, faint.
  final Color? color;
  final Radius radius;

  /// How far the background reaches beyond the glyphs.
  final EdgeInsets padding;

  @override
  void paintBehind(
    Canvas canvas,
    List<AppTextLine> lines,
    TextStyle textStyle,
  ) {
    final paint = Paint()
      ..color =
          color ??
          (textStyle.color ?? const Color(0xFF000000)).withValues(alpha: 0.12);
    for (final line in lines) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(padding.inflateRect(line.rect), radius),
        paint,
      );
    }
  }

  @override
  bool operator ==(Object other) =>
      other is AppTextHighlight &&
      other.color == color &&
      other.radius == radius &&
      other.padding == padding;

  @override
  int get hashCode => Object.hash(color, radius, padding);
}
