import 'package:flutter/material.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';

/// A row of chips that picks one section, or all of them, to search in. It
/// scrolls sideways and draws no background or border: it sits in the search
/// field's bar.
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
    final l10n = AppLocalizations.of(context);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      // Lined up with the field next to it, while the chips scroll to the
      // edges.
      padding: const EdgeInsets.symmetric(
        horizontal: AppLayout.pageHorizontalInset,
      ),
      child: Row(
        children: [
          ChoiceChip(
            label: Text(l10n.allSections),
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
    );
  }
}
