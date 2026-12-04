import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/ui_kit_theme.dart';
import '../theme/ui_kit_tokens.dart';

/// One part of an [AppProgressBar].
@immutable
class AppProgressSegment {
  const AppProgressSegment({required this.value, required this.color});

  /// Its share of the bar, in the same unit as the other segments.
  final num value;
  final Color color;
}

/// A rounded bar split into colored [segments], over a track.
///
/// The track shows what [total] has left after the segments. A segment with a
/// value above zero is never thinner than the style's minimum width, so one
/// answer out of thousands still shows.
class AppProgressBar extends StatelessWidget {
  const AppProgressBar({
    super.key,
    required this.segments,
    this.total,
    this.semanticLabel,
    this.style,
  });

  final List<AppProgressSegment> segments;

  /// The value of a full bar. Defaults to the sum of the segments.
  final num? total;

  /// Read by screen readers, such as "248 de 540 dominadas".
  final String? semanticLabel;
  final AppProgressBarStyle? style;

  @override
  Widget build(BuildContext context) {
    final style = AppProgressBarStyle.of(context).merge(this.style);
    final sum = segments.fold<num>(0, (sum, segment) => sum + segment.value);
    final total = math.max(this.total ?? sum, sum);

    final bar = LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final visible = [
          for (final segment in segments)
            if (segment.value > 0) segment,
        ];
        final hasTrack = sum < total && visible.isNotEmpty;
        final gapCount = math.max(0, visible.length - 1) + (hasTrack ? 1 : 0);
        final available = math.max(0.0, width - style.gap! * gapCount);
        final widths = [
          for (final segment in visible)
            math.max(style.minSegmentWidth!, available * segment.value / total),
        ];
        final used = widths.fold(0.0, (sum, width) => sum + width);
        // Minimum widths may overflow a nearly full bar: shrink to fit.
        final scale = used > available ? available / used : 1.0;

        return ClipRRect(
          borderRadius: style.borderRadius!,
          child: Container(
            height: style.height,
            color: style.trackColor,
            child: Row(
              children: [
                for (final (index, segment) in visible.indexed) ...[
                  if (index > 0) SizedBox(width: style.gap),
                  Container(width: widths[index] * scale, color: segment.color),
                ],
                // The gap between the last segment and the track.
                if (hasTrack) SizedBox(width: style.gap),
              ],
            ),
          ),
        );
      },
    );

    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(child: bar),
    );
  }
}

@immutable
class AppProgressBarStyle {
  const AppProgressBarStyle({
    this.height,
    this.trackColor,
    this.borderRadius,
    this.gap,
    this.minSegmentWidth,
  });

  /// The style that the theme gives to every [AppProgressBar].
  static AppProgressBarStyle of(BuildContext context) {
    return _defaultsOf(context).merge(UiKitTheme.of(context).progressBarStyle);
  }

  static AppProgressBarStyle _defaultsOf(BuildContext context) {
    return AppProgressBarStyle(
      height: 6,
      trackColor: UiKitTheme.of(context).colors.track,
      borderRadius: BorderRadius.circular(AppLayout.pillRadius),
      gap: AppSpacing.space2,
      minSegmentWidth: 4,
    );
  }

  final double? height;

  /// The color of what is left.
  final Color? trackColor;
  final BorderRadiusGeometry? borderRadius;

  /// Space between segments.
  final double? gap;

  /// The thinnest a segment above zero may be.
  final double? minSegmentWidth;

  AppProgressBarStyle merge(AppProgressBarStyle? other) {
    return AppProgressBarStyle(
      height: other?.height ?? height,
      trackColor: other?.trackColor ?? trackColor,
      borderRadius: other?.borderRadius ?? borderRadius,
      gap: other?.gap ?? gap,
      minSegmentWidth: other?.minSegmentWidth ?? minSegmentWidth,
    );
  }
}
