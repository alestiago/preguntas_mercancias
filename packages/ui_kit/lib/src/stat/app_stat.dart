import 'package:flutter/widgets.dart';

import '../theme/ui_kit_theme.dart';
import '../theme/ui_kit_tokens.dart';

/// A labeled figure, such as "Dominadas 248", with an optional colored dot
/// that ties it to a segment of a progress bar.
///
/// It is plain by default. A style with a [AppStatStyle.side] draws it as a
/// small card.
class AppStat extends StatelessWidget {
  const AppStat({
    super.key,
    required this.label,
    required this.value,
    this.markerColor,
    this.style,
  });

  final Widget label;
  final Widget value;

  /// The color of the dot before the label. Null for no dot.
  final Color? markerColor;
  final AppStatStyle? style;

  @override
  Widget build(BuildContext context) {
    final style = AppStatStyle.of(context).merge(this.style);

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            if (markerColor case final markerColor?) ...[
              Container(
                width: style.markerSize,
                height: style.markerSize,
                decoration: BoxDecoration(
                  color: markerColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 7),
            ],
            Flexible(
              child: DefaultTextStyle.merge(
                style: style.labelTextStyle,
                child: label,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.space4),
        DefaultTextStyle.merge(style: style.valueTextStyle, child: value),
      ],
    );

    return MergeSemantics(
      child: Container(
        padding: style.padding,
        decoration: BoxDecoration(
          color: style.backgroundColor,
          border: style.side == null
              ? null
              : Border.fromBorderSide(style.side!),
          borderRadius: style.borderRadius,
        ),
        child: content,
      ),
    );
  }
}

@immutable
class AppStatStyle {
  const AppStatStyle({
    this.labelTextStyle,
    this.valueTextStyle,
    this.markerSize,
    this.padding,
    this.backgroundColor,
    this.side,
    this.borderRadius,
  });

  /// The style that the theme gives to every [AppStat].
  static AppStatStyle of(BuildContext context) {
    return _defaultsOf(context).merge(UiKitTheme.of(context).statStyle);
  }

  /// A small card with a hairline outline, for stats that stand alone.
  static AppStatStyle card(BuildContext context) {
    return AppStatStyle(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      side: BorderSide(color: UiKitTheme.of(context).colors.outline),
      borderRadius: BorderRadius.circular(AppLayout.cardRadius),
      valueTextStyle: UiKitTheme.of(context).typography.title
          .copyWith(fontSize: 24),
    );
  }

  static AppStatStyle _defaultsOf(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;
    return AppStatStyle(
      labelTextStyle: theme.typography.label.copyWith(
        fontWeight: FontWeight.w400,
        color: colors.onSurfaceMuted,
      ),
      valueTextStyle: theme.typography.body.copyWith(
        fontSize: 19,
        fontWeight: FontWeight.w600,
        height: 1.25,
        color: colors.onSurface,
      ),
      markerSize: 8,
      padding: EdgeInsets.zero,
      borderRadius: BorderRadius.circular(AppLayout.cardRadius),
    );
  }

  final TextStyle? labelTextStyle;
  final TextStyle? valueTextStyle;
  final double? markerSize;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;

  /// The outline. Null for none.
  final BorderSide? side;
  final BorderRadiusGeometry? borderRadius;

  AppStatStyle merge(AppStatStyle? other) {
    return AppStatStyle(
      labelTextStyle:
          labelTextStyle?.merge(other?.labelTextStyle) ?? other?.labelTextStyle,
      valueTextStyle:
          valueTextStyle?.merge(other?.valueTextStyle) ?? other?.valueTextStyle,
      markerSize: other?.markerSize ?? markerSize,
      padding: other?.padding ?? padding,
      backgroundColor: other?.backgroundColor ?? backgroundColor,
      side: other?.side ?? side,
      borderRadius: other?.borderRadius ?? borderRadius,
    );
  }
}
