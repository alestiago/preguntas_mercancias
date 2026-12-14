import 'package:flutter/widgets.dart';

/// The colors of a brand, by role.
///
/// Mostly white and neutral: the brand shows through one [accent]. Text roles
/// meet WCAG AA (4.5:1) on [background], and mark roles, such as [review],
/// meet 3:1. [review] is for marks only (dots, bars, icons); text about it
/// uses [reviewText]. The premium roles mark what a purchase unlocks: a deep
/// green with gold, the same whatever the accent, so they never read as the
/// accent's selection or progress.
@immutable
class UiKitColors {
  const UiKitColors({
    required this.accent,
    required this.onAccent,
    required this.accentContainer,
    required this.onAccentContainer,
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.onSurface,
    required this.onSurfaceMuted,
    required this.outline,
    required this.outlineStrong,
    required this.track,
    required this.correct,
    required this.correctContainer,
    required this.onCorrectContainer,
    required this.incorrect,
    required this.incorrectContainer,
    required this.onIncorrectContainer,
    required this.review,
    required this.reviewText,
    required this.reviewContainer,
    required this.premium,
    required this.onPremium,
    required this.premiumAccent,
    required this.onPremiumAccent,
    required this.premiumContainer,
    required this.onPremiumContainer,
    required this.scrim,
  });

  /// Fixed neutrals and status colors around one brand [accent].
  ///
  /// The accent container is a light tint of [accent]. A correct answer uses
  /// the accent unless [correct] is given.
  factory UiKitColors.fromAccent(Color accent, {Color? correct}) {
    final accentContainer = _tint(accent, 0.10);
    final onAccentContainer = _shade(accent, 0.30);
    final correctColor = correct ?? accent;
    return UiKitColors(
      accent: accent,
      onAccent: accent.computeLuminance() > 0.4 ? _ink : _white,
      accentContainer: accentContainer,
      onAccentContainer: onAccentContainer,
      background: _white,
      surface: _white,
      surfaceMuted: const Color(0xFFF7F6F2),
      onSurface: _ink,
      onSurfaceMuted: const Color(0xFF656B71),
      outline: const Color(0xFFE6E4DF),
      outlineStrong: const Color(0xFF949088),
      track: const Color(0xFFECEAE5),
      correct: correctColor,
      correctContainer: correct == null
          ? accentContainer
          : _tint(correct, 0.10),
      onCorrectContainer: correct == null
          ? onAccentContainer
          : _shade(correct, 0.30),
      incorrect: const Color(0xFFB3473A),
      incorrectContainer: const Color(0xFFF9ECE9),
      onIncorrectContainer: const Color(0xFF8E3328),
      review: const Color(0xFFB0692A),
      reviewText: const Color(0xFF8F5420),
      reviewContainer: const Color(0xFFF7EEE4),
      premium: const Color(0xFF0E544B),
      onPremium: _white,
      premiumAccent: const Color(0xFFF0CF7A),
      onPremiumAccent: const Color(0xFF2A1F05),
      premiumContainer: const Color(0xFFFBF1DC),
      onPremiumContainer: const Color(0xFF8C5F08),
      scrim: const Color(0x661F2328),
    );
  }

  static const _white = Color(0xFFFFFFFF);
  static const _ink = Color(0xFF1F2328);

  static Color _tint(Color color, double amount) =>
      Color.lerp(_white, color, amount)!;

  static Color _shade(Color color, double amount) =>
      Color.lerp(color, const Color(0xFF000000), amount)!;

  /// The brand color: primary actions, selection, mastered questions.
  final Color accent;

  /// Text and icons on [accent].
  final Color onAccent;

  /// A light tint of [accent], behind selected or highlighted content.
  final Color accentContainer;

  /// Text and icons on [accentContainer].
  final Color onAccentContainer;

  /// Behind the whole page.
  final Color background;

  /// Behind grouped content, such as cards and sheets.
  final Color surface;

  /// A faint fill: icon badges, segmented controls, chips.
  final Color surfaceMuted;
  final Color onSurface;

  /// Secondary text: subtitles, labels, captions.
  final Color onSurfaceMuted;

  /// Hairlines between and around content.
  final Color outline;

  /// Boundaries that must stand out, such as an unselected radio button.
  final Color outlineStrong;

  /// The empty part of a progress bar.
  final Color track;
  final Color correct;
  final Color correctContainer;
  final Color onCorrectContainer;
  final Color incorrect;
  final Color incorrectContainer;
  final Color onIncorrectContainer;

  /// Marks for what needs another look, such as a dot or a bar. Not for text.
  final Color review;

  /// Text about what needs another look.
  final Color reviewText;
  final Color reviewContainer;

  /// What a purchase unlocks, such as a badge, the button that buys it or a
  /// use already spent: a deep green, apart from the accent.
  final Color premium;

  /// Text and icons on [premium].
  final Color onPremium;

  /// The gold on [premium], such as its medal or a pill on it, and what is
  /// still free.
  final Color premiumAccent;

  /// Text and icons on [premiumAccent].
  final Color onPremiumAccent;

  /// A light gold, such as the circle behind the Premium medal.
  final Color premiumContainer;

  /// Text and icons on [premiumContainer].
  final Color onPremiumContainer;

  /// Over the page, behind dialogs and sheets.
  final Color scrim;

  UiKitColors copyWith({
    Color? accent,
    Color? onAccent,
    Color? accentContainer,
    Color? onAccentContainer,
    Color? background,
    Color? surface,
    Color? surfaceMuted,
    Color? onSurface,
    Color? onSurfaceMuted,
    Color? outline,
    Color? outlineStrong,
    Color? track,
    Color? correct,
    Color? correctContainer,
    Color? onCorrectContainer,
    Color? incorrect,
    Color? incorrectContainer,
    Color? onIncorrectContainer,
    Color? review,
    Color? reviewText,
    Color? reviewContainer,
    Color? premium,
    Color? onPremium,
    Color? premiumAccent,
    Color? onPremiumAccent,
    Color? premiumContainer,
    Color? onPremiumContainer,
    Color? scrim,
  }) {
    return UiKitColors(
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      accentContainer: accentContainer ?? this.accentContainer,
      onAccentContainer: onAccentContainer ?? this.onAccentContainer,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      onSurface: onSurface ?? this.onSurface,
      onSurfaceMuted: onSurfaceMuted ?? this.onSurfaceMuted,
      outline: outline ?? this.outline,
      outlineStrong: outlineStrong ?? this.outlineStrong,
      track: track ?? this.track,
      correct: correct ?? this.correct,
      correctContainer: correctContainer ?? this.correctContainer,
      onCorrectContainer: onCorrectContainer ?? this.onCorrectContainer,
      incorrect: incorrect ?? this.incorrect,
      incorrectContainer: incorrectContainer ?? this.incorrectContainer,
      onIncorrectContainer: onIncorrectContainer ?? this.onIncorrectContainer,
      review: review ?? this.review,
      reviewText: reviewText ?? this.reviewText,
      reviewContainer: reviewContainer ?? this.reviewContainer,
      premium: premium ?? this.premium,
      onPremium: onPremium ?? this.onPremium,
      premiumAccent: premiumAccent ?? this.premiumAccent,
      onPremiumAccent: onPremiumAccent ?? this.onPremiumAccent,
      premiumContainer: premiumContainer ?? this.premiumContainer,
      onPremiumContainer: onPremiumContainer ?? this.onPremiumContainer,
      scrim: scrim ?? this.scrim,
    );
  }
}
