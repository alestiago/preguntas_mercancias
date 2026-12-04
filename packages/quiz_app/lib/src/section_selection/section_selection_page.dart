import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';

import '../app/quiz_app_configuration.dart';
import '../practice/session/practice_session_configuration.dart';
import 'cubit/section_selection_cubit.dart';
import 'view/section_selection_view.dart';

/// Where the user chooses which section to practice, or all of them, before a
/// [mode] session starts.
class SectionSelectionPage extends StatelessWidget {
  const SectionSelectionPage({
    super.key,
    required this.catalog,
    required this.mode,
  }) : assert(
         mode == PracticeMode.pending || mode == PracticeMode.review,
         'Only pending and review practice start from a section choice.',
       );

  final QuestionCatalog catalog;

  /// [PracticeMode.pending] or [PracticeMode.review].
  final PracticeMode mode;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SectionSelectionCubit(
        catalog: catalog,
        sections: context.read<QuizAppConfiguration>().questionBank.sections,
        questionProgressStore: context.read<QuestionProgressStore>(),
      )..watch(),
      child: SectionSelectionView(catalog: catalog, mode: mode),
    );
  }
}
