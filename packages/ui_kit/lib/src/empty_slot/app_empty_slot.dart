import 'package:flutter/material.dart' as material;
import 'package:flutter/widgets.dart';

import '../list_row/app_list_row.dart';
import '../theme/ui_kit_theme.dart';
import '../theme/ui_kit_tokens.dart';

/// A dashed placeholder. Supplying [onTap] makes the row actionable.
class AppEmptySlot extends StatelessWidget {
  const AppEmptySlot({
    super.key,
    required this.title,
    this.icon,
    this.subtitle,
    this.onTap,
    this.style,
  });

  final Widget title;
  final Widget? icon;
  final Widget? subtitle;
  final VoidCallback? onTap;
  final AppEmptySlotStyle? style;

  @override
  Widget build(BuildContext context) {
    final style = AppEmptySlotStyle.of(context).merge(this.style);
    final color = onTap == null ? style.color : style.actionColor;
    return CustomPaint(
      foregroundPainter: _DashedOutline(
        style.borderColor!,
        style.dash!,
        style.gap!,
      ),
      child: material.Material(
        color: style.backgroundColor,
        borderRadius: BorderRadius.circular(AppLayout.cardRadius),
        clipBehavior: Clip.antiAlias,
        child: AppListRow(
          leading: icon == null
              ? null
              : IconTheme.merge(
                  data: IconThemeData(size: 22, color: color),
                  child: icon!,
                ),
          title: title,
          subtitle: subtitle,
          onTap: onTap,
          style: AppListRowStyle(
            padding: const EdgeInsets.all(AppSpacing.space12),
            leadingSpacing: AppSpacing.space12,
            titleTextStyle: TextStyle(color: color),
            chevronColor: color,
          ),
        ),
      ),
    );
  }
}

@immutable
class AppEmptySlotStyle {
  const AppEmptySlotStyle({
    this.borderColor,
    this.backgroundColor,
    this.color,
    this.actionColor,
    this.dash,
    this.gap,
  }) : assert(dash == null || dash > 0),
       assert(gap == null || gap >= 0);

  static AppEmptySlotStyle of(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return AppEmptySlotStyle(
      borderColor: theme.colors.outlineStrong,
      backgroundColor: theme.colors.surface,
      color: theme.colors.onSurfaceMuted,
      actionColor: theme.colors.accent,
      dash: 4,
      gap: 3,
    ).merge(theme.emptySlotStyle);
  }

  final Color? borderColor;
  final Color? backgroundColor;
  final Color? color;
  final Color? actionColor;
  final double? dash;
  final double? gap;

  AppEmptySlotStyle merge(AppEmptySlotStyle? other) {
    return AppEmptySlotStyle(
      borderColor: other?.borderColor ?? borderColor,
      backgroundColor: other?.backgroundColor ?? backgroundColor,
      color: other?.color ?? color,
      actionColor: other?.actionColor ?? actionColor,
      dash: other?.dash ?? dash,
      gap: other?.gap ?? gap,
    );
  }
}

class _DashedOutline extends CustomPainter {
  const _DashedOutline(this.color, this.dash, this.gap);
  final Color color;
  final double dash;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || dash <= 0 || gap < 0) return;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final outline = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(paint.strokeWidth / 2),
          const Radius.circular(AppLayout.cardRadius),
        ),
      );
    for (final metric in outline.computeMetrics()) {
      for (double offset = 0; offset < metric.length; offset += dash + gap) {
        canvas.drawPath(metric.extractPath(offset, offset + dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedOutline oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.dash != dash ||
      oldDelegate.gap != gap;
}
