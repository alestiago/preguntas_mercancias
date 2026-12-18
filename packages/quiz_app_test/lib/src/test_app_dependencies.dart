import 'dart:math';

import 'package:entitlement_repository/entitlement_repository.dart';
import 'package:exam_preset_repository/exam_preset_repository.dart';
import 'package:question_bank_repository/question_bank_repository.dart';
import 'package:analytics_repository/analytics_repository.dart';
import 'package:authentication_repository/authentication_repository.dart';
import 'package:account_session_repository/account_session_repository.dart';
import 'package:quiz_app/quiz_app.dart';
import 'package:exam_repository/exam_repository.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:quiz_search/quiz_search.dart';
import 'package:settings_repository/settings_repository.dart';
import 'package:study_progress_repository/study_progress_repository.dart';

import 'fakes/fake_entitlement_repository.dart';
import 'fakes/fake_exam_preset_repository.dart';
import 'fakes/fake_exam_repository.dart';
import 'fakes/fake_study_progress_repository.dart';
import 'test_search_repository.dart';
import 'fakes/fake_settings_repository.dart';

/// [AppDependencies] for a test, with a fake for every store not passed.
///
/// Default fakes are closed after the test, the default settings belong to
/// an onboarded user, so the app opens on home, and every feature is
/// unlimited. Without
/// [loadQuestionCatalog], the catalog is empty, and without [loadGlossary],
/// so is the glossary, and without [analyticsRepository], nothing is counted. Pass the dependencies a test
/// checks; let the rest default, so adding a dependency changes one place.
AppDependencies testAppDependencies({
  ExamRepository? examRepository,
  StudyProgressRepository? studyProgressRepository,
  ExamPresetRepository? examPresetRepository,
  SettingsRepository? settingsRepository,
  EntitlementRepository? entitlementRepository,
  QuestionSearch? questionSearch,
  GlossarySearch? glossarySearch,
  Future<QuestionCatalog> Function()? loadQuestionCatalog,
  Future<Glossary> Function()? loadGlossary,
  AnalyticsRepository? analyticsRepository,
  AuthenticationRepository? authenticationRepository,
  AccountSessionRepository? accountSessionRepository,
  Random? random,
}) {
  return AppDependencies(
    examRepository: examRepository ?? FakeExamRepository.closedAfterTest(),
    studyProgressRepository:
        studyProgressRepository ??
        FakeStudyProgressRepository.closedAfterTest(),
    examPresetRepository:
        examPresetRepository ?? FakeExamPresetRepository.closedAfterTest(),
    settingsRepository:
        settingsRepository ??
        FakeSettingsRepository.closedAfterTest(onboardingCompleted: true),
    entitlementRepository:
        entitlementRepository ?? FakeEntitlementRepository.closedAfterTest(),
    // The real repository over fake indexes: it has no fake of its own (ADR
    // 0011). AppDependencies closes it, and it closes them.
    searchRepository: testSearchRepository(
      questions: questionSearch,
      glossary: glossarySearch,
    ),
    // The real repository over fake loads: it has no fake of its own (ADR
    // 0011). AppDependencies closes it.
    questionBank: QuestionBankRepository(
      loadCatalog: loadQuestionCatalog ?? () async => QuestionCatalog(const []),
      loadGlossary: loadGlossary ?? () async => Glossary.empty,
    ),
    analyticsRepository: analyticsRepository,
    authenticationRepository: authenticationRepository,
    accountSessionRepository: accountSessionRepository,
    random: random,
  );
}
