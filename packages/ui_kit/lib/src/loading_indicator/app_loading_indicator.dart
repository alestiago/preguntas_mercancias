import 'package:flutter/material.dart';

/// A centered, indeterminate progress indicator.
class AppLoadingIndicator extends StatelessWidget {
  const AppLoadingIndicator({super.key, this.style});

  final AppLoadingIndicatorStyle? style;

  @override
  Widget build(BuildContext context) {
    final style = AppLoadingIndicatorStyle.defaultsOf(
      context,
    ).merge(this.style);

    return Center(
      child: SizedBox.square(
        dimension: style.dimension,
        child: CircularProgressIndicator(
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

  static AppLoadingIndicatorStyle defaultsOf(BuildContext context) {
    return AppLoadingIndicatorStyle(
      dimension: 36,
      color: Theme.of(context).colorScheme.primary,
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
