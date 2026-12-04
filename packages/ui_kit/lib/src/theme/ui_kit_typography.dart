import 'package:flutter/widgets.dart';

/// The text styles of the design system, without colors.
///
/// Components color them from `UiKitColors`. Every style uses Inter, which
/// this package bundles.
@immutable
class UiKitTypography {
  const UiKitTypography({
    required this.display,
    required this.title,
    required this.heading,
    required this.bodyLarge,
    required this.body,
    required this.label,
    required this.code,
  });

  /// The scale of plans/DESIGN_REFRESH_PLAN.md, §2.
  const UiKitTypography.standard()
    : display = const TextStyle(
        fontFamily: _family,
        package: _package,
        fontSize: 52,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: -1.04,
      ),
      title = const TextStyle(
        fontFamily: _family,
        package: _package,
        fontSize: 27,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: -0.54,
      ),
      heading = const TextStyle(
        fontFamily: _family,
        package: _package,
        fontSize: 21,
        fontWeight: FontWeight.w600,
        height: 1.3,
        letterSpacing: -0.42,
      ),
      bodyLarge = const TextStyle(
        fontFamily: _family,
        package: _package,
        fontSize: 15.5,
        fontWeight: FontWeight.w400,
        height: 1.45,
      ),
      body = const TextStyle(
        fontFamily: _family,
        package: _package,
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.4,
      ),
      label = const TextStyle(
        fontFamily: _family,
        package: _package,
        fontSize: 13,
        fontWeight: FontWeight.w500,
        height: 1.3,
      ),
      code = const TextStyle(
        fontFamily: _family,
        package: _package,
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
        height: 1.3,
        letterSpacing: 0.6,
      );

  static const _family = 'Inter';
  static const _package = 'ui_kit';

  /// Big figures: a percentage, a score.
  final TextStyle display;

  /// Page titles and the main message of a screen.
  final TextStyle title;

  /// Question text, dialog titles, empty states.
  final TextStyle heading;

  /// Paragraphs that explain something.
  final TextStyle bodyLarge;

  /// Most text: answers, rows, buttons.
  final TextStyle body;

  /// Section labels, legends and subtitles.
  final TextStyle label;

  /// Identifiers, such as a question code.
  final TextStyle code;

  UiKitTypography copyWith({
    TextStyle? display,
    TextStyle? title,
    TextStyle? heading,
    TextStyle? bodyLarge,
    TextStyle? body,
    TextStyle? label,
    TextStyle? code,
  }) {
    return UiKitTypography(
      display: display ?? this.display,
      title: title ?? this.title,
      heading: heading ?? this.heading,
      bodyLarge: bodyLarge ?? this.bodyLarge,
      body: body ?? this.body,
      label: label ?? this.label,
      code: code ?? this.code,
    );
  }
}
