import 'package:flutter/material.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

/// A glossary term in the A–Z list: its name and the start of its definition.
class GlossaryTermTile extends StatelessWidget {
  const GlossaryTermTile({super.key, required this.term, required this.onTap});

  final GlossaryTerm term;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppLayout.pageHorizontalInset,
      ),
      child: AppListRow(
        key: ValueKey('glossary-term-${term.id}'),
        onTap: onTap,
        title: Text(term.term),
        subtitle: Text(
          term.definition,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
