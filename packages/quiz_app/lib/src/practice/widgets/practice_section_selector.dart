import 'package:flutter/material.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';

class PracticeSectionSelector extends StatelessWidget {
  const PracticeSectionSelector({
    super.key,
    required this.sections,
    required this.selectedSection,
    required this.onSectionSelected,
  });

  final List<QuestionSection> sections;

  /// The code of the selected section, or null for all of them.
  final String? selectedSection;
  final ValueChanged<String?> onSectionSelected;

  @override
  Widget build(BuildContext context) {
    final colors = UiKitTheme.of(context).colors;
    final localizations = AppLocalizations.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.background,
        border: Border(bottom: BorderSide(color: colors.outline)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            ChoiceChip(
              label: Text(localizations.allSections),
              selected: selectedSection == null,
              onSelected: (_) => onSectionSelected(null),
            ),
            const SizedBox(width: 8),
            for (final section in sections) ...[
              ChoiceChip(
                label: Text(section.label),
                selected: selectedSection == section.code,
                onSelected: (_) => onSectionSelected(section.code),
              ),
              const SizedBox(width: 8),
            ],
          ],
        ),
      ),
    );
  }
}
