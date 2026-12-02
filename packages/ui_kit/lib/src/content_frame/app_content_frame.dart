import 'package:flutter/widgets.dart';

import '../theme/ui_kit_theme.dart';
import '../theme/ui_kit_tokens.dart';

/// Centers [child] and limits its width, so content stays readable on wide
/// screens.
class AppContentFrame extends StatelessWidget {
  const AppContentFrame({
    super.key,
    required this.child,
    this.heightFactor,
    this.style,
  });

  final Widget child;

  /// See [Center.heightFactor]. Use 1 to be only as tall as [child].
  final double? heightFactor;
  final AppContentFrameStyle? style;

  @override
  Widget build(BuildContext context) {
    final style = AppContentFrameStyle.of(context).merge(this.style);

    return Center(
      heightFactor: heightFactor,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: style.maxWidth!),
        child: Padding(padding: style.padding!, child: child),
      ),
    );
  }
}

@immutable
class AppContentFrameStyle {
  const AppContentFrameStyle({this.maxWidth, this.padding});

  /// The style that the theme gives to every [AppContentFrame].
  static AppContentFrameStyle of(BuildContext context) {
    return _defaultsOf(context).merge(UiKitTheme.of(context).contentFrameStyle);
  }

  static AppContentFrameStyle _defaultsOf(BuildContext context) {
    return const AppContentFrameStyle(
      maxWidth: AppLayout.maxContentWidth,
      padding: EdgeInsets.zero,
    );
  }

  final double? maxWidth;
  final EdgeInsetsGeometry? padding;

  AppContentFrameStyle merge(AppContentFrameStyle? other) {
    return AppContentFrameStyle(
      maxWidth: other?.maxWidth ?? maxWidth,
      padding: other?.padding ?? padding,
    );
  }
}
