import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_analytics/quiz_analytics.dart';
import 'package:quiz_app/quiz_app.dart';
import 'package:quiz_app/component_library.dart' show AppLocalizations;
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:quiz_search/quiz_search.dart';
import 'package:ui_kit/ui_kit.dart';

import 'fixtures/quiz_app_fixtures.dart';
import 'test_app_dependencies.dart';

typedef TestQuestionLoader = Future<List<Question>> Function(String? section);

extension PumpApp on WidgetTester {
  Future<void> pumpApp({
    required TestQuestionLoader loadQuestions,
    required QuestionProgressStore questionProgressStore,
    ExamPresetStore? examPresetStore,
    SettingsStore? settingsStore,
    QuestionSearch? questionSearch,
    GlossarySearch? glossarySearch,
    QuizAppConfiguration? configuration,
    LoadGlossary? loadGlossary,
    Analytics? analytics,
  }) async {
    // Settings default to an onboarded user so feature journeys start on
    // home. Tests for onboarding pass their own store.
    await pumpWidget(
      QuizApp(
        configuration: configuration ?? QuizAppFixtures.configuration,
        dependencies: testAppDependencies(
          questionProgressStore: questionProgressStore,
          examPresetStore: examPresetStore,
          settingsStore: settingsStore,
          questionSearch: questionSearch,
          glossarySearch: glossarySearch,
          loadQuestionCatalog: () async =>
              QuestionCatalog(await loadQuestions(null)),
          loadGlossary: loadGlossary,
          analytics: analytics,
        ),
      ),
    );
    await pumpAndSettle();
  }

  Future<void> pumpLocalizedPage(Widget page) async {
    await pumpWidget(
      RepositoryProvider<QuizAppConfiguration>.value(
        value: QuizAppFixtures.configuration,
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
