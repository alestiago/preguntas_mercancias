import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pm_app/app.dart';
import 'package:pm_app/l10n/app_localizations.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:pm_app/src/app/theme/pm_theme.dart';

import 'fake_settings_store.dart';

typedef TestQuestionLoader = Future<List<Question>> Function(String? section);

extension PumpApp on WidgetTester {
  Future<void> pumpApp({
    required TestQuestionLoader loadQuestions,
    required QuestionProgressStore questionProgressStore,
    SettingsStore? settingsStore,
  }) async {
    // Default to an onboarded user so feature journeys start on home. Tests
    // for onboarding pass their own store.
    final resolvedSettingsStore =
        settingsStore ?? FakeSettingsStore(onboardingCompleted: true);
    if (settingsStore == null) {
      addTearDown(resolvedSettingsStore.close);
    }

    await pumpWidget(
      PreguntasMercanciasApp(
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
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: PmTheme.light,
        home: page,
      ),
    );
    await pumpAndSettle();
  }
}
