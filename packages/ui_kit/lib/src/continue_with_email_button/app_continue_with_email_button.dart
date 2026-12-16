import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../button/app_button.dart';
import '../theme/ui_kit_theme.dart';

/// A quiet email button with an envelope that follows the label color.
/// The caller supplies the localized label and handles authentication.
class AppContinueWithEmailButton extends StatelessWidget {
  const AppContinueWithEmailButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.style,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final AppContinueWithEmailButtonStyle? style;

  @override
  Widget build(BuildContext context) {
    final style = AppContinueWithEmailButtonStyle.of(context).merge(this.style);
    return AppButton(
      kind: AppButtonKind.quiet,
      onPressed: onPressed,
      style: style.buttonStyle,
      leading: Builder(
        builder: (context) {
          final icon = IconTheme.of(context);
          return SvgPicture.asset(
            'assets/icons/email.svg',
            package: 'ui_kit',
            width: icon.size,
            height: icon.size,
            theme: SvgTheme(currentColor: icon.color!),
            excludeFromSemantics: true,
          );
        },
      ),
      child: child,
    );
  }
}

@immutable
class AppContinueWithEmailButtonStyle {
  const AppContinueWithEmailButtonStyle({this.buttonStyle});

  final AppButtonStyle? buttonStyle;

  static AppContinueWithEmailButtonStyle of(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return const AppContinueWithEmailButtonStyle(
      buttonStyle: AppButtonStyle(
        iconSize: 16,
        textStyle: TextStyle(fontSize: 14),
      ),
    ).merge(theme.continueWithEmailButtonStyle);
  }

  AppContinueWithEmailButtonStyle merge(
    AppContinueWithEmailButtonStyle? other,
  ) {
    return AppContinueWithEmailButtonStyle(
      buttonStyle: buttonStyle?.merge(other?.buttonStyle) ?? other?.buttonStyle,
    );
  }
}
