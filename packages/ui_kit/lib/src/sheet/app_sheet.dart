import 'package:flutter/material.dart' as material;
import 'package:flutter/widgets.dart';

import '../theme/ui_kit_theme.dart';
import '../theme/ui_kit_tokens.dart';

/// The content of a bottom sheet: a handle, then [child], on a surface with
/// rounded top corners.
class AppSheet extends StatelessWidget {
  const AppSheet({super.key, required this.child, this.style});

  final Widget child;
  final AppSheetStyle? style;

  /// Shows [child] in a modal bottom sheet. Completes with the value the sheet
  /// pops with.
  static Future<T?> show<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    AppSheetStyle? style,
  }) {
    return material.showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      showDragHandle: false,
      backgroundColor: const Color(0x00000000),
      barrierColor: UiKitTheme.of(context).colors.scrim,
      elevation: 0,
      builder: (context) => AppSheet(style: style, child: builder(context)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final style = AppSheetStyle.of(context).merge(this.style);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: style.backgroundColor,
        border: switch (style.side) {
          final side? => Border.fromBorderSide(side),
          null => null,
        },
        borderRadius: BorderRadius.vertical(top: style.radius!),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: style.padding!,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: style.handleColor,
                    borderRadius: BorderRadius.circular(AppLayout.pillRadius),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.space16),
              Flexible(child: child),
            ],
          ),
        ),
      ),
    );
  }
}

@immutable
class AppSheetStyle {
  const AppSheetStyle({
    this.backgroundColor,
    this.handleColor,
    this.side,
    this.radius,
    this.padding,
  });

  /// The style that the theme gives to every [AppSheet].
  static AppSheetStyle of(BuildContext context) {
    return _defaultsOf(context).merge(UiKitTheme.of(context).sheetStyle);
  }

  static AppSheetStyle _defaultsOf(BuildContext context) {
    final colors = UiKitTheme.of(context).colors;
    return AppSheetStyle(
      backgroundColor: colors.surface,
      handleColor: colors.track,
      radius: const Radius.circular(AppLayout.sheetRadius),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.space20,
        AppSpacing.space8,
        AppSpacing.space20,
        AppSpacing.space24,
      ),
    );
  }

  final Color? backgroundColor;
  final Color? handleColor;

  /// The outline, which follows the rounded top. Null for none.
  final BorderSide? side;

  /// The radius of the top corners.
  final Radius? radius;
  final EdgeInsetsGeometry? padding;

  AppSheetStyle merge(AppSheetStyle? other) {
    return AppSheetStyle(
      backgroundColor: other?.backgroundColor ?? backgroundColor,
      handleColor: other?.handleColor ?? handleColor,
      side: other?.side ?? side,
      radius: other?.radius ?? radius,
      padding: other?.padding ?? padding,
    );
  }
}
