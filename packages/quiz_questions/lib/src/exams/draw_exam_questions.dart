import 'dart:math';

import '../models/question.dart';
import '../models/question_catalog.dart';
import 'exam_specification.dart';

/// Chooses the questions of one attempt at [exam], in random order.
///
/// Draws that favor some questions read them from the user's history:
/// [answeredCodes] are the codes of the questions the user has answered, and
/// [mistakeCodes] those of the questions the user got wrong and should
/// review. Other draws ignore them.
List<Question> drawExamQuestions(
  ExamSpecification exam,
  QuestionCatalog catalog, {
  Random? random,
  Set<String> answeredCodes = const {},
  Set<String> mistakeCodes = const {},
}) {
  final rng = random ?? Random();
  return switch (exam.draw) {
    BalancedBySectionExamDraw() => _drawBalancedBySection(
      catalog,
      questionCount: exam.questionCount,
      random: rng,
    ),
    UnansweredFirstExamDraw() => _drawFavoring(
      catalog,
      (question) => !answeredCodes.contains(question.code),
      questionCount: exam.questionCount,
      random: rng,
    ),
    MistakesFirstExamDraw() => _drawFavoring(
      catalog,
      (question) => mistakeCodes.contains(question.code),
      questionCount: exam.questionCount,
      random: rng,
    ),
  };
}

/// Draws the questions that are [favored] first, then fills the rest from
/// the others, each balanced by section.
List<Question> _drawFavoring(
  QuestionCatalog catalog,
  bool Function(Question question) favored, {
  required int questionCount,
  required Random random,
}) {
  final favoredQuestions = <Question>[];
  final otherQuestions = <Question>[];
  for (final question in catalog.questions) {
    (favored(question) ? favoredQuestions : otherQuestions).add(question);
  }
  final first = _drawBalancedBySection(
    QuestionCatalog(favoredQuestions),
    questionCount: questionCount,
    random: random,
  );
  final rest = _drawBalancedBySection(
    QuestionCatalog(otherQuestions),
    questionCount: questionCount - first.length,
    random: random,
  );
  return List<Question>.unmodifiable([...first, ...rest]..shuffle(random));
}

List<Question> _drawBalancedBySection(
  QuestionCatalog catalog, {
  required int questionCount,
  required Random random,
}) {
  final questionPoolsBySection = {
    for (final MapEntry(key: section, value: questions)
        in catalog.bySection.entries)
      section: List<Question>.of(questions)..shuffle(random),
  };
  if (questionPoolsBySection.isEmpty) {
    return const <Question>[];
  }

  final totalAvailableQuestions = questionPoolsBySection.values.fold<int>(
    0,
    (total, questions) => total + questions.length,
  );
  final targetQuestionCount = min(questionCount, totalAvailableQuestions);
  final sectionOrder = questionPoolsBySection.keys.toList()..shuffle(random);
  final questionsPerSection = targetQuestionCount ~/ sectionOrder.length;
  var extraQuestionCount = targetQuestionCount % sectionOrder.length;
  var remainingQuestionCount = targetQuestionCount;
  final selectedQuestions = <Question>[];

  for (final section in sectionOrder) {
    final questionPool = questionPoolsBySection[section]!;
    final sectionQuestionCount =
        questionsPerSection + (extraQuestionCount > 0 ? 1 : 0);
    if (extraQuestionCount > 0) {
      extraQuestionCount -= 1;
    }

    final takeCount = min(sectionQuestionCount, questionPool.length);
    selectedQuestions.addAll(questionPool.take(takeCount));
    questionPoolsBySection[section] = questionPool.skip(takeCount).toList();
    remainingQuestionCount -= takeCount;
  }

  while (remainingQuestionCount > 0) {
    final sectionsWithQuestions =
        sectionOrder
            .where((section) => questionPoolsBySection[section]!.isNotEmpty)
            .toList()
          ..shuffle(random);
    if (sectionsWithQuestions.isEmpty) {
      break;
    }

    for (final section in sectionsWithQuestions) {
      if (remainingQuestionCount == 0) {
        break;
      }

      selectedQuestions.add(questionPoolsBySection[section]!.removeLast());
      remainingQuestionCount -= 1;
    }
  }

  selectedQuestions.shuffle(random);
  return List<Question>.unmodifiable(selectedQuestions);
}
