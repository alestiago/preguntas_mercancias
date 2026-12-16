import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../button/app_button.dart';
import '../theme/ui_kit_theme.dart';

/// An outlined Google button with the original multicolor mark.
/// The caller supplies the localized label and handles authentication.
class AppContinueWithGoogleButton extends StatelessWidget {
  const AppContinueWithGoogleButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.style,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final AppContinueWithGoogleButtonStyle? style;

  @override
  Widget build(BuildContext context) {
    final style = AppContinueWithGoogleButtonStyle.of(context)
        .merge(this.style);
    return AppButton(
      kind: AppButtonKind.secondary,
      onPressed: onPressed,
      style: style.buttonStyle,
      leading: Builder(
        builder: (context) {
          final icon = IconTheme.of(context);
          return SvgPicture.asset(
            'assets/icons/google.svg',
            package: 'ui_kit',
            width: icon.size,
            height: icon.size,
            excludeFromSemantics: true,
          );
        },
      ),
      child: child,
    );
  }
}

@immutable
class AppContinueWithGoogleButtonStyle {
  const AppContinueWithGoogleButtonStyle({this.buttonStyle});

  final AppButtonStyle? buttonStyle;

  static AppContinueWithGoogleButtonStyle of(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return const AppContinueWithGoogleButtonStyle(
      buttonStyle: AppButtonStyle(
        iconSize: 18,
        iconSpacing: 10,
        textStyle: TextStyle(fontSize: 15.5),
      ),
    ).merge(theme.continueWithGoogleButtonStyle);
  }

  AppContinueWithGoogleButtonStyle merge(
    AppContinueWithGoogleButtonStyle? other,
  ) {
    return AppContinueWithGoogleButtonStyle(
      buttonStyle: buttonStyle?.merge(other?.buttonStyle) ?? other?.buttonStyle,
    );
  }
}
