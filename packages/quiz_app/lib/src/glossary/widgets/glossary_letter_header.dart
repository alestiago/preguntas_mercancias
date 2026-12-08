import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

/// The letter above the glossary terms that start with it.
class GlossaryLetterHeader extends StatelessWidget {
  const GlossaryLetterHeader({super.key, required this.letter});

  final String letter;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final colors = theme.colors;

    return DecoratedBox(
      key: ValueKey('glossary-letter-$letter'),
      decoration: BoxDecoration(color: colors.background),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppLayout.pageHorizontalInset,
          AppSpacing.space16,
          AppLayout.pageHorizontalInset,
          AppSpacing.space4,
        ),
        child: Text(
          letter,
          style: theme.typography.label.copyWith(color: colors.onSurfaceMuted),
        ),
      ),
    );
  }
}
