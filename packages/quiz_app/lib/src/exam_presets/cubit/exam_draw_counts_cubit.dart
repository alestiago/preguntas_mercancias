import 'package:bloc/bloc.dart';
import 'package:dart_kit/dart_kit.dart';
import 'package:question_bank_repository/question_bank_repository.dart';
import 'package:study_progress_repository/study_progress_repository.dart';

/// How many of the bank's questions each draw of a preset favors, shown under
/// the choices of «Qué preguntas salen».
///
/// Combines the bank and the progress, which is a BLoC's job: a repository
/// may not use another (ADR 0011). Read once when the editor opens; the
/// progress doesn't change while a preset is edited.
final class ExamDrawCountsCubit extends Cubit<AsyncState<ExamDrawCounts>> {
  ExamDrawCountsCubit({
    required this.questionBank,
    required this.studyProgressRepository,
  }) : super(const AsyncState.loading());

  final QuestionBankRepository questionBank;
  final StudyProgressRepository studyProgressRepository;

  Future<void> load() async {
    try {
      final (catalog, progress) = await (
        questionBank.loadCatalog(),
        studyProgressRepository.loadSnapshot(),
      ).wait;
      if (!isClosed) emit(AsyncState.data(progress.drawCountsIn(catalog)));
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      if (!isClosed) emit(AsyncState.failure(error));
    }
  }
}
