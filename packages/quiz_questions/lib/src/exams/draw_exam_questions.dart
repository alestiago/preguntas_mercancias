import 'dart:math';

import '../models/question.dart';
import '../models/question_catalog.dart';
import 'exam_specification.dart';

/// Chooses the questions of one attempt at [exam], in random order.
List<Question> drawExamQuestions(
  ExamSpecification exam,
  QuestionCatalog catalog, {
  Random? random,
}) {
  return switch (exam.draw) {
    BalancedBySectionExamDraw() => _drawBalancedBySection(
      catalog,
      questionCount: exam.questionCount,
      random: random ?? Random(),
    ),
  };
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
