import 'package:flutter/material.dart' as material;
import 'package:flutter/widgets.dart';

import '../banner/app_banner.dart';
import '../confirm_dialog/app_confirm_dialog.dart';
import '../content_frame/app_content_frame.dart';
import '../internal/material_theme.dart';
import '../loading_indicator/app_loading_indicator.dart';
import '../message_panel/app_message_panel.dart';
import '../pill/app_pill.dart';
import '../status_badge/app_status_badge.dart';
import '../surface/app_surface.dart';
import 'ui_kit_colors.dart';

/// Provides a brand's look to every component below it.
class UiKitTheme extends StatelessWidget {
  const UiKitTheme({super.key, required this.data, required this.child});

  final UiKitThemeData data;
  final Widget child;

  static UiKitThemeData of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_UiKitScope>();
    if (scope == null) {
      throw FlutterError(
        'No UiKitTheme found. Wrap the widget in a UiKitTheme or a UiKitApp.',
      );
    }
    return scope.data;
  }

  @override
  Widget build(BuildContext context) {
    return _UiKitScope(
      data: data,
      child: material.Theme(data: materialThemeFor(data), child: child),
    );
  }
}

class _UiKitScope extends InheritedWidget {
  const _UiKitScope({required this.data, required super.child});

  final UiKitThemeData data;

  @override
  bool updateShouldNotify(_UiKitScope oldWidget) => data != oldWidget.data;
}

/// A brand's colors, and the component styles that differ from the defaults.
///
/// A component's own `style` wins over these styles, and these win over the
/// defaults derived from [colors].
@immutable
class UiKitThemeData {
  const UiKitThemeData({
    required this.colors,
    this.bannerStyle,
    this.confirmDialogStyle,
    this.contentFrameStyle,
    this.loadingIndicatorStyle,
    this.messagePanelStyle,
    this.pillStyle,
    this.statusBadgeStyle,
    this.surfaceStyle,
  });

  final UiKitColors colors;
  final AppBannerStyle? bannerStyle;
  final AppConfirmDialogStyle? confirmDialogStyle;
  final AppContentFrameStyle? contentFrameStyle;
  final AppLoadingIndicatorStyle? loadingIndicatorStyle;
  final AppMessagePanelStyle? messagePanelStyle;
  final AppPillStyle? pillStyle;
  final AppStatusBadgeStyle? statusBadgeStyle;
  final AppSurfaceStyle? surfaceStyle;
}
