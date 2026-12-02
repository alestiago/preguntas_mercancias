import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_app/quiz_app.dart';
import 'package:quiz_app/component_library.dart' show AppLocalizations;
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:ui_kit/ui_kit.dart';

import 'fixtures/test_configuration.dart';
import 'fakes/fake_settings_store.dart';

typedef TestQuestionLoader = Future<List<Question>> Function(String? section);

extension PumpApp on WidgetTester {
  Future<void> pumpApp({
    required TestQuestionLoader loadQuestions,
    required QuestionProgressStore questionProgressStore,
    SettingsStore? settingsStore,
    QuizAppConfiguration? configuration,
  }) async {
    // Default to an onboarded user so feature journeys start on home. Tests
    // for onboarding pass their own store.
    final resolvedSettingsStore =
        settingsStore ?? FakeSettingsStore(onboardingCompleted: true);
    if (settingsStore == null) {
      addTearDown(resolvedSettingsStore.close);
    }

    await pumpWidget(
      QuizApp(
        configuration: configuration ?? testConfiguration,
        dependencies: AppDependencies(
          questionProgressStore: questionProgressStore,
          settingsStore: resolvedSettingsStore,
          loadQuestionCatalog: () async =>
              QuestionCatalog(await loadQuestions(null)),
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
