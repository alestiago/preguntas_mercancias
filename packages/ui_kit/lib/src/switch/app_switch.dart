import 'package:flutter/material.dart' as material;
import 'package:flutter/widgets.dart';

import '../theme/ui_kit_theme.dart';

/// An on/off control, usually the trailing widget of an [AppListRow].
class AppSwitch extends StatelessWidget {
  const AppSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.style,
  });

  final bool value;

  /// Null disables the switch.
  final ValueChanged<bool>? onChanged;

  /// Read by screen readers. Leave null when a row's title already labels it.
  final String? semanticLabel;
  final AppSwitchStyle? style;

  @override
  Widget build(BuildContext context) {
    final style = AppSwitchStyle.of(context).merge(this.style);

    final control = material.Switch(
      value: value,
      onChanged: onChanged,
      thumbColor: material.WidgetStatePropertyAll(style.thumbColor),
      trackColor: material.WidgetStateProperty.resolveWith(
        (states) => states.contains(material.WidgetState.selected)
            ? style.activeTrackColor
            : style.inactiveTrackColor,
      ),
      trackOutlineColor: const material.WidgetStatePropertyAll(
        Color(0x00000000),
      ),
    );
    if (semanticLabel == null) {
      return control;
    }
    return Semantics(label: semanticLabel, child: control);
  }
}

@immutable
class AppSwitchStyle {
  const AppSwitchStyle({
    this.activeTrackColor,
    this.inactiveTrackColor,
    this.thumbColor,
  });

  /// The style that the theme gives to every [AppSwitch].
  static AppSwitchStyle of(BuildContext context) {
    return _defaultsOf(context).merge(UiKitTheme.of(context).switchStyle);
  }

  static AppSwitchStyle _defaultsOf(BuildContext context) {
    final colors = UiKitTheme.of(context).colors;
    return AppSwitchStyle(
      activeTrackColor: colors.accent,
      inactiveTrackColor: colors.track,
      thumbColor: colors.surface,
    );
  }

  final Color? activeTrackColor;
  final Color? inactiveTrackColor;
  final Color? thumbColor;

  AppSwitchStyle merge(AppSwitchStyle? other) {
    return AppSwitchStyle(
      activeTrackColor: other?.activeTrackColor ?? activeTrackColor,
      inactiveTrackColor: other?.inactiveTrackColor ?? inactiveTrackColor,
      thumbColor: other?.thumbColor ?? thumbColor,
    );
  }
}
