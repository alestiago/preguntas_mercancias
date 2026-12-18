import 'package:entitlement_repository/entitlement_repository.dart';
import 'package:exam_preset_repository/exam_preset_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:analytics_repository/analytics_repository.dart';
import 'package:authentication_repository/authentication_repository.dart';
import 'package:account_session_repository/account_session_repository.dart';
import 'package:quiz_app/quiz_app.dart';
import 'package:quiz_app/component_library.dart' show AppLocalizations;
import 'package:quiz_app/testing.dart';
import 'package:exam_repository/exam_repository.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:quiz_search/quiz_search.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:settings_repository/settings_repository.dart';
import 'package:study_progress_repository/study_progress_repository.dart';

import 'fakes/fake_exam_repository.dart';
import 'fakes/fake_study_progress_repository.dart';
import 'fixtures/quiz_app_fixtures.dart';
import 'test_app_dependencies.dart';
import 'test_question_bank.dart';

typedef TestQuestionLoader = Future<List<Question>> Function(String? section);

extension PumpApp on WidgetTester {
  Future<void> pumpApp({
    required TestQuestionLoader loadQuestions,
    required ExamRepository examRepository,
    StudyProgressRepository? studyProgressRepository,
    ExamPresetRepository? examPresetRepository,
    SettingsRepository? settingsRepository,
    EntitlementRepository? entitlementRepository,
    QuestionSearch? questionSearch,
    GlossarySearch? glossarySearch,
    QuizAppConfiguration? configuration,
    Future<Glossary> Function()? loadGlossary,
    AnalyticsRepository? analyticsRepository,
    AuthenticationRepository? authenticationRepository,
    AccountSessionRepository? accountSessionRepository,
  }) async {
    // Settings default to an onboarded user so feature journeys start on
    // home. Tests for onboarding pass their own store.
    await pumpWidget(
      QuizApp(
        configuration: configuration ?? QuizAppFixtures.configuration,
        dependencies: testAppDependencies(
          examRepository: examRepository,
          studyProgressRepository: studyProgressRepository,
          examPresetRepository: examPresetRepository,
          settingsRepository: settingsRepository,
          entitlementRepository: entitlementRepository,
          questionSearch: questionSearch,
          glossarySearch: glossarySearch,
          loadQuestionCatalog: () async =>
              QuestionCatalog(await loadQuestions(null)),
          loadGlossary: loadGlossary,
          analyticsRepository: analyticsRepository,
          authenticationRepository: authenticationRepository,
          accountSessionRepository: accountSessionRepository,
        ),
      ),
    );
    await pumpAndSettle();
  }

  /// [page] alone, with the theme and localizations of the app and
  /// [configuration] above it, plus [providers] for what else it reads.
  Future<void> pumpLocalizedPage(
    Widget page, {
    QuizAppConfiguration? configuration,
    List<RepositoryProvider<Object?>> providers = const [],
  }) async {
    await pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<QuizAppConfiguration>.value(
            value: configuration ?? QuizAppFixtures.configuration,
          ),
          ...providers,
        ],
        child: UiKitApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: QuizAppFixtures.theme,
          home: page,
        ),
      ),
    );
    await pumpAndSettle();
  }

  /// A practice session of [session] on its own page, without the rest of
  /// the app. Its questions come from [loadQuestions] (none by default), and
  /// its answers go to [studyProgress] and its simulacro to [progressStore]
  /// (fakes closed after the test by default).
  Future<void> pumpPracticePage(
    PracticeSessionConfiguration session, {
    TestQuestionLoader? loadQuestions,
    ExamRepository? progressStore,
    StudyProgressRepository? studyProgress,
    QuizAppConfiguration? configuration,
    PracticeSessionClock? sessionClock,
    Glossary glossary = Glossary.empty,
    Key? key,
  }) {
    final store = progressStore ?? FakeExamRepository.closedAfterTest();
    return pumpLocalizedPage(
      BlocProvider(
        create: (_) => GlossaryTermsCubit(
          questionBank: testQuestionBank(glossary: glossary),
        ),
        child: PracticePage(
          key: key,
          launch: PracticeLaunch(
            configuration: session,
            source: _LoaderQuestionSource(
              session.mode,
              loadQuestions ?? (_) async => const [],
            ),
          ),
          sessionClock: sessionClock,
        ),
      ),
      configuration: configuration,
      providers: [
        RepositoryProvider<ExamRepository>.value(value: store),
        RepositoryProvider<StudyProgressRepository>.value(
          value: studyProgress ?? FakeStudyProgressRepository.closedAfterTest(),
        ),
      ],
    );
  }

  /// Reads [value] of [configuration] under the localizations the app has,
  /// such as `configuration.onboarding`, to test an app's text.
  Future<T> readLocalized<T>(
    QuizAppConfiguration configuration,
    T Function(BuildContext context) value,
  ) async {
    late T result;
    await pumpWidget(
      Localizations(
        locale: AppLocalizations.supportedLocales.first,
        delegates: [
          ...AppLocalizations.localizationsDelegates,
          ...configuration.localizationsDelegates,
        ],
        child: Builder(
          builder: (context) {
            result = value(context);
            return const SizedBox();
          },
        ),
      ),
    );
    await pump();
    return result;
  }
}

/// Questions for a session from a loader, in one batch.
final class _LoaderQuestionSource implements SessionQuestionSource {
  const _LoaderQuestionSource(this.mode, this.loadQuestions);

  @override
  final PracticeMode mode;

  final TestQuestionLoader loadQuestions;

  @override
  Future<SessionQuestionBatch> load(SessionQuestionRequest request) async {
    return SessionQuestionBatch(
      questions: await loadQuestions(request.section),
      hasMore: false,
    );
  }
}
