import 'package:flutter/widgets.dart';

import '../theme/ui_kit_theme.dart';
import '../theme/ui_kit_tokens.dart';

/// A visual selection mark. Its parent owns focus, semantics and taps.
class AppRadioMark extends StatelessWidget {
  const AppRadioMark({super.key, required this.selected, this.style});

  final bool selected;
  final AppRadioMarkStyle? style;

  @override
  Widget build(BuildContext context) {
    final style = AppRadioMarkStyle.of(context).merge(this.style);
    return Container(
      width: style.size,
      height: style.size,
      padding: const EdgeInsets.all(AppSpacing.space4),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? style.selectedColor! : style.color!,
          width: 1.5,
        ),
      ),
      child: selected
          ? DecoratedBox(
              decoration: BoxDecoration(
                color: style.selectedColor,
                shape: BoxShape.circle,
              ),
            )
          : null,
    );
  }
}

@immutable
class AppRadioMarkStyle {
  const AppRadioMarkStyle({this.size, this.color, this.selectedColor});

  static AppRadioMarkStyle of(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return AppRadioMarkStyle(
      size: 22,
      color: theme.colors.outlineStrong,
      selectedColor: theme.colors.accent,
    ).merge(theme.radioMarkStyle);
  }

  final double? size;
  final Color? color;
  final Color? selectedColor;

  AppRadioMarkStyle merge(AppRadioMarkStyle? other) {
    return AppRadioMarkStyle(
      size: other?.size ?? size,
      color: other?.color ?? color,
      selectedColor: other?.selectedColor ?? selectedColor,
    );
  }
}
