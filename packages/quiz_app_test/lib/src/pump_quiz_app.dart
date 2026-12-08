import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_app/quiz_app.dart';
import 'package:quiz_app/component_library.dart' show AppLocalizations;
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:quiz_search/quiz_search.dart';
import 'package:ui_kit/ui_kit.dart';

import 'fixtures/test_configuration.dart';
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
  }) async {
    // Settings default to an onboarded user so feature journeys start on
    // home. Tests for onboarding pass their own store.
    await pumpWidget(
      QuizApp(
        configuration: configuration ?? testConfiguration,
        dependencies: testAppDependencies(
          questionProgressStore: questionProgressStore,
          examPresetStore: examPresetStore,
          settingsStore: settingsStore,
          questionSearch: questionSearch,
          glossarySearch: glossarySearch,
          loadQuestionCatalog: () async =>
              QuestionCatalog(await loadQuestions(null)),
          loadGlossary: loadGlossary,
        ),
      ),
    );
    await pumpAndSettle();
  }

  Future<void> pumpLocalizedPage(Widget page) async {
    await pumpWidget(
      RepositoryProvider<QuizAppConfiguration>.value(
        value: testConfiguration,
        child: UiKitApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: testTheme,
          home: page,
        ),
      ),
    );
    await pumpAndSettle();
  }
}
