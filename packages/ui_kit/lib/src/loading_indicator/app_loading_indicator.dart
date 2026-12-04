import 'package:flutter/material.dart' as material;
import 'package:flutter/widgets.dart';

import '../theme/ui_kit_theme.dart';

/// A centered, indeterminate progress indicator.
class AppLoadingIndicator extends StatelessWidget {
  const AppLoadingIndicator({super.key, this.style});

  final AppLoadingIndicatorStyle? style;

  @override
  Widget build(BuildContext context) {
    final style = AppLoadingIndicatorStyle.of(context).merge(this.style);

    return Center(
      child: SizedBox.square(
        dimension: style.dimension,
        child: material.CircularProgressIndicator(
          color: style.color,
          strokeWidth: style.strokeWidth,
        ),
      ),
    );
  }
}

@immutable
class AppLoadingIndicatorStyle {
  const AppLoadingIndicatorStyle({
    this.dimension,
    this.color,
    this.strokeWidth,
  });

  /// The style that the theme gives to every [AppLoadingIndicator].
  static AppLoadingIndicatorStyle of(BuildContext context) {
    return _defaultsOf(context)
        .merge(UiKitTheme.of(context).loadingIndicatorStyle);
  }

  static AppLoadingIndicatorStyle _defaultsOf(BuildContext context) {
    return AppLoadingIndicatorStyle(
      dimension: 32,
      color: UiKitTheme.of(context).colors.accent,
      strokeWidth: 3,
    );
  }

  final double? dimension;
  final Color? color;

  /// When null, the indicator's own default.
  final double? strokeWidth;

  AppLoadingIndicatorStyle merge(AppLoadingIndicatorStyle? other) {
    return AppLoadingIndicatorStyle(
      dimension: other?.dimension ?? dimension,
      color: other?.color ?? color,
      strokeWidth: other?.strokeWidth ?? strokeWidth,
    );
  }
}
