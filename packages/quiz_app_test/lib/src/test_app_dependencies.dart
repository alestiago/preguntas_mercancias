import 'dart:math';

import 'package:quiz_analytics/quiz_analytics.dart';
import 'package:quiz_app/quiz_app.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:quiz_search/quiz_search.dart';

import 'fakes/fake_exam_preset_store.dart';
import 'fakes/fake_glossary_search.dart';
import 'fakes/fake_question_progress_store.dart';
import 'fakes/fake_question_search.dart';
import 'fakes/fake_settings_store.dart';

/// [AppDependencies] for a test, with a fake for every store not passed.
///
/// Default fakes are closed after the test, and the default settings belong to
/// an onboarded user, so the app opens on home. Without
/// [loadQuestionCatalog], the catalog is empty, and without [loadGlossary],
/// so is the glossary, and without [analytics], nothing is counted. Pass the dependencies a test
/// checks; let the rest default, so adding a dependency changes one place.
AppDependencies testAppDependencies({
  QuestionProgressStore? questionProgressStore,
  ExamPresetStore? examPresetStore,
  SettingsStore? settingsStore,
  QuestionSearch? questionSearch,
  GlossarySearch? glossarySearch,
  LoadQuestionCatalog? loadQuestionCatalog,
  LoadGlossary? loadGlossary,
  Analytics? analytics,
  Random? random,
}) {
  return AppDependencies(
    questionProgressStore:
        questionProgressStore ?? FakeQuestionProgressStore.closedAfterTest(),
    examPresetStore: examPresetStore ?? FakeExamPresetStore.closedAfterTest(),
    settingsStore:
        settingsStore ??
        FakeSettingsStore.closedAfterTest(onboardingCompleted: true),
    questionSearch: questionSearch ?? FakeQuestionSearch.closedAfterTest(),
    glossarySearch: glossarySearch ?? FakeGlossarySearch.closedAfterTest(),
    loadQuestionCatalog:
        loadQuestionCatalog ?? () async => QuestionCatalog(const []),
    loadGlossary: loadGlossary ?? () async => Glossary.empty,
    analytics: analytics ?? const NoopAnalytics(),
    random: random,
  );
}
