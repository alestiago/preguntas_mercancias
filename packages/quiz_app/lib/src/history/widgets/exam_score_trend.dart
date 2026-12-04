import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';

/// The score of the latest simulacros, oldest first, as a small line chart.
///
/// One series, so the title names it and there is no legend. Only the latest
/// score is labeled; screen readers hear every score instead of the drawing.
class ExamScoreTrend extends StatelessWidget {
  const ExamScoreTrend({super.key, required this.scoreRatios})
    : assert(scoreRatios.length >= 2, 'A trend needs two scores.');

  /// Fractions from 0 to 1, oldest first.
  final List<double> scoreRatios;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;
    final textScaler = MediaQuery.textScalerOf(context);
    final percentages = [
      for (final ratio in scoreRatios) (ratio * 100).round(),
    ];

    return Semantics(
      container: true,
      label: localizations.examScoreTrendSemantics(
        percentages.length,
        percentages.map((percentage) => '$percentage %').join(', '),
      ),
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              localizations.examScoreTrendTitle,
              style: theme.typography.body.copyWith(
                fontSize: 15.5,
                fontWeight: FontWeight.w600,
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              key: const ValueKey('exam-score-trend-chart'),
              // Grows with the text, so axis labels never overlap the line.
              height: math.max(140, textScaler.scale(12) * 10),
              width: double.infinity,
              child: CustomPaint(
                painter: _ScoreTrendPainter(
                  percentages: percentages,
                  lineColor: colors.accent,
                  surfaceColor: colors.background,
                  gridColor: colors.outline,
                  axisLabelStyle: theme.typography.label.copyWith(
                    fontSize: 11.5,
                    color: colors.onSurfaceMuted,
                  ),
                  valueLabelStyle: theme.typography.label.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.onSurface,
                  ),
                  textScaler: textScaler,
                  textDirection: Directionality.of(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScoreTrendPainter extends CustomPainter {
  _ScoreTrendPainter({
    required this.percentages,
    required this.lineColor,
    required this.surfaceColor,
    required this.gridColor,
    required this.axisLabelStyle,
    required this.valueLabelStyle,
    required this.textScaler,
    required this.textDirection,
  });

  final List<int> percentages;
  final Color lineColor;
  final Color surfaceColor;
  final Color gridColor;
  final TextStyle axisLabelStyle;
  final TextStyle valueLabelStyle;
  final TextScaler textScaler;
  final TextDirection textDirection;

  static const _markerRadius = 4.0;
  static const _ringWidth = 2.0;

  TextPainter _text(String text, TextStyle style) {
    return TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: textDirection,
      textScaler: textScaler,
    )..layout();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final axisLabels = [
      for (final value in [100, 50, 0]) _text('$value%', axisLabelStyle),
    ];
    final axisWidth =
        axisLabels.map((label) => label.width).reduce(math.max) + 8;
    final valueLabel = _text('${percentages.last}%', valueLabelStyle);
    // Room above the top line for the latest score's label, and below the
    // baseline for the lowest axis label.
    final top = valueLabel.height + 6;
    final bottom = size.height - axisLabels.last.height / 2;
    final left = axisWidth + _markerRadius + _ringWidth;
    final right = size.width - _markerRadius - _ringWidth;
    double yFor(int percentage) => bottom - (bottom - top) * percentage / 100;

    // Recessive, solid hairlines at 0, 50 and 100 %.
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (final (index, value) in [100, 50, 0].indexed) {
      final y = yFor(value);
      canvas.drawLine(Offset(axisWidth, y), Offset(size.width, y), gridPaint);
      final label = axisLabels[index];
      label.paint(canvas, Offset(0, y - label.height / 2));
    }

    final step = (right - left) / (percentages.length - 1);
    final points = [
      for (final (index, percentage) in percentages.indexed)
        Offset(left + step * index, yFor(percentage)),
    ];

    canvas.drawPath(
      Path()..addPolygon(points, false),
      Paint()
        ..color = lineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // Each marker wears a ring of the surface, so it stays legible on the line.
    final ringPaint = Paint()..color = surfaceColor;
    final markerPaint = Paint()..color = lineColor;
    for (final point in points) {
      canvas
        ..drawCircle(point, _markerRadius + _ringWidth, ringPaint)
        ..drawCircle(point, _markerRadius, markerPaint);
    }

    // Only the latest score gets a label, kept inside the chart.
    final last = points.last;
    final labelX = math.min(
      last.dx - valueLabel.width / 2,
      size.width - valueLabel.width,
    );
    valueLabel.paint(
      canvas,
      Offset(labelX, last.dy - _markerRadius - _ringWidth - valueLabel.height),
    );
  }

  @override
  bool shouldRepaint(_ScoreTrendPainter oldDelegate) {
    return oldDelegate.percentages.toString() != percentages.toString() ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.surfaceColor != surfaceColor ||
        oldDelegate.gridColor != gridColor ||
        oldDelegate.axisLabelStyle != axisLabelStyle ||
        oldDelegate.valueLabelStyle != valueLabelStyle ||
        oldDelegate.textScaler != textScaler ||
        oldDelegate.textDirection != textDirection;
  }
}
