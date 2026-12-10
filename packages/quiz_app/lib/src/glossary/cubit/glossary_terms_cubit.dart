import 'package:bloc/bloc.dart';
import 'package:question_bank_repository/question_bank_repository.dart';
import 'package:quiz_questions/quiz_questions.dart';

import '../../shared/state/stream_watching.dart';

/// The glossary of the bank, which prompts link to (ADR 0010): empty until
/// home loads the bank, and for a bank without one. The app provides one for
/// every screen that shows terms (ADR 0011: screens ask BLoCs, not
/// repositories).
final class GlossaryTermsCubit extends Cubit<Glossary> with StreamWatching {
  GlossaryTermsCubit({required QuestionBankRepository questionBank})
    : super(questionBank.glossary) {
    listenTo(
      questionBank.watchGlossary(),
      onData: emit,
      // The glossary never fails to load; a broken watch keeps the terms.
      onError: (_) {},
    );
  }
}
