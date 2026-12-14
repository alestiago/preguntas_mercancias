import 'package:flutter/material.dart';
import 'package:flutter_kit/flutter_kit.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import '../../shared/feature_availability.dart';

/// How many free simulacros of the chosen option are left, above the start
/// button: "Te quedan 2 de 3 simulacros gratis de Examen oficial", with a
/// tick for each one done and an empty circle for each one left.
///
/// [availability] is the chosen option's; [name] is its title. It shows
/// nothing when the option's uses aren't counted.
class ExamFreeUsesLine extends StatelessWidget {
  const ExamFreeUsesLine({
    super.key,
    required this.availability,
    required this.name,
  });

  final FeatureAvailability availability;
  final String name;

  /// More marks than this would crowd the text: the line then shows only
  /// the text.
  static const maxMarks = 10;

  /// Whether [availability] has uses to count, so the line shows something.
  static bool counts(FeatureAvailability availability) =>
      switch (availability) {
        FeatureAvailable(:final limit) => limit != null,
        FeatureLocked(:final spentLimit) => spentLimit != null,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;
    final escapedName = _escapeMarkdown(name);
    final (text, done, limit) = switch (availability) {
      FeatureAvailable(:final remaining?, :final limit?) => (
        l10n.simulacroSetupFreeUsesLeft(remaining, limit, escapedName),
        limit - remaining,
        limit,
      ),
      FeatureLocked(:final spentLimit?) => (
        l10n.simulacroSetupFreeUsesSpent(spentLimit, escapedName),
        spentLimit,
        spentLimit,
      ),
      _ => (null, 0, 0),
    };
    if (text == null) return const SizedBox.shrink();
    final textStyle = theme.typography.label.copyWith(
      fontWeight: FontWeight.w400,
      color: colors.onSurfaceMuted,
    );

    return Row(
      children: [
        Expanded(
          child: MarkdownBody(
            data: text,
            styleSheet: MarkdownStyleSheet(
              p: textStyle,
              pPadding: EdgeInsets.zero,
              // Merged onto `p`, so it only sets what changes.
              strong: TextStyle(
                fontWeight: FontWeight.w600,
                color: colors.onSurface,
              ),
            ),
          ),
        ),
        if (limit <= maxMarks) ...[
          const SizedBox(width: AppSpacing.space12),
          // The text already says it: screen readers skip the marks.
          ExcludeSemantics(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.space4,
              children: [
                for (var index = 0; index < limit; index++)
                  _UseMark(done: index < done),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// One free use: a tick once done, an empty grey circle while left, quiet
/// next to the ticks.
class _UseMark extends StatelessWidget {
  const _UseMark({required this.done});

  final bool done;

  static const _size = 14.0;

  @override
  Widget build(BuildContext context) {
    final colors = UiKitTheme.of(context).colors;

    return Container(
      width: _size,
      height: _size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? colors.premium : null,
        border: done
            ? null
            : Border.all(color: colors.outlineStrong, width: 1.5),
      ),
      child: done
          ? Icon(Icons.check, size: 10, color: colors.premiumAccent)
          : null,
    );
  }
}

/// [text] with every character markdown gives a meaning escaped, so a
/// preset's name shows as typed.
String _escapeMarkdown(String text) =>
    text.replaceAllMapped(RegExp(r'[\\`*_{}\[\]()#+\-.!|<>~]'), (match) {
      return '\\${match[0]}';
    });
