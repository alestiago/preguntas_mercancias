import 'package:flutter/material.dart' as material;
import 'package:flutter/widgets.dart';

/// The colors of a brand, by role.
@immutable
class UiKitColors {
  const UiKitColors({
    required this.seed,
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.secondaryContainer,
    required this.onSecondaryContainer,
    required this.background,
    required this.surface,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.outline,
    required this.outlineVariant,
    required this.correct,
    required this.correctContainer,
    required this.onCorrectContainer,
    required this.incorrect,
    required this.incorrectContainer,
    required this.onIncorrectContainer,
  });

  /// Derives every role from one brand color. Result colors (correct and
  /// incorrect) don't follow the brand.
  factory UiKitColors.fromSeed(Color seed) {
    final scheme = material.ColorScheme.fromSeed(seedColor: seed);
    return UiKitColors(
      seed: seed,
      primary: scheme.primary,
      onPrimary: scheme.onPrimary,
      primaryContainer: scheme.primaryContainer,
      onPrimaryContainer: scheme.onPrimaryContainer,
      secondaryContainer: scheme.secondaryContainer,
      onSecondaryContainer: scheme.onSecondaryContainer,
      background: const Color(0xFFF6F7F9),
      surface: scheme.surface,
      onSurface: scheme.onSurface,
      onSurfaceVariant: scheme.onSurfaceVariant,
      outline: scheme.outline,
      outlineVariant: scheme.outlineVariant,
      correct: const Color(0xFF2E7D32),
      correctContainer: const Color(0xFFE8F5E9),
      onCorrectContainer: const Color(0xFF1B5E20),
      incorrect: const Color(0xFFC62828),
      incorrectContainer: const Color(0xFFFFEBEE),
      onIncorrectContainer: const Color(0xFFB71C1C),
    );
  }

  /// The brand color that roles not listed here derive from.
  final Color seed;
  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color secondaryContainer;
  final Color onSecondaryContainer;

  /// Behind the whole page.
  final Color background;

  /// Behind grouped content.
  final Color surface;
  final Color onSurface;
  final Color onSurfaceVariant;
  final Color outline;
  final Color outlineVariant;
  final Color correct;
  final Color correctContainer;
  final Color onCorrectContainer;
  final Color incorrect;
  final Color incorrectContainer;
  final Color onIncorrectContainer;

  UiKitColors copyWith({
    Color? seed,
    Color? primary,
    Color? onPrimary,
    Color? primaryContainer,
    Color? onPrimaryContainer,
    Color? secondaryContainer,
    Color? onSecondaryContainer,
    Color? background,
    Color? surface,
    Color? onSurface,
    Color? onSurfaceVariant,
    Color? outline,
    Color? outlineVariant,
    Color? correct,
    Color? correctContainer,
    Color? onCorrectContainer,
    Color? incorrect,
    Color? incorrectContainer,
    Color? onIncorrectContainer,
  }) {
    return UiKitColors(
      seed: seed ?? this.seed,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      primaryContainer: primaryContainer ?? this.primaryContainer,
      onPrimaryContainer: onPrimaryContainer ?? this.onPrimaryContainer,
      secondaryContainer: secondaryContainer ?? this.secondaryContainer,
      onSecondaryContainer: onSecondaryContainer ?? this.onSecondaryContainer,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      onSurface: onSurface ?? this.onSurface,
      onSurfaceVariant: onSurfaceVariant ?? this.onSurfaceVariant,
      outline: outline ?? this.outline,
      outlineVariant: outlineVariant ?? this.outlineVariant,
      correct: correct ?? this.correct,
      correctContainer: correctContainer ?? this.correctContainer,
      onCorrectContainer: onCorrectContainer ?? this.onCorrectContainer,
      incorrect: incorrect ?? this.incorrect,
      incorrectContainer: incorrectContainer ?? this.incorrectContainer,
      onIncorrectContainer: onIncorrectContainer ?? this.onIncorrectContainer,
    );
  }
}
