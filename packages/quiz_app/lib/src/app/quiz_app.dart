import 'dart:math';

import 'package:dart_kit/dart_kit.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_analytics/quiz_analytics.dart';
import 'package:quiz_persistence/quiz_persistence.dart';
import 'package:quiz_questions/quiz_questions.dart';
import 'package:quiz_search/quiz_search.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../l10n/app_localizations.dart';
import '../navigation/analytics_navigator_observer.dart';
import 'app_dependencies.dart';
import 'quiz_app_configuration.dart';
import '../home/home_page.dart';
import '../onboarding/onboarding_gate.dart';
import '../settings/bloc/settings_bloc.dart';

/// A study app for one question bank, described by [configuration].
final class QuizApp extends StatelessWidget {
  const QuizApp({
    required this.configuration,
    required this.dependencies,
    super.key,
  });

  final QuizAppConfiguration configuration;
  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<QuizAppConfiguration>.value(value: configuration),
        RepositoryProvider<Random>.value(value: dependencies.random),
        RepositoryProvider<Analytics>.value(value: dependencies.analytics),
        RepositoryProvider<AnalyticsNavigatorObserver>.value(
          value: dependencies.analyticsNavigatorObserver,
        ),
        RepositoryProvider<QuestionProgressStore>.value(
          value: dependencies.questionProgressStore,
        ),
        RepositoryProvider<ExamPresetStore>.value(
          value: dependencies.examPresetStore,
        ),
        RepositoryProvider<SettingsStore>.value(
          value: dependencies.settingsStore,
        ),
        RepositoryProvider<QuestionSearch>.value(
          value: dependencies.questionSearch,
        ),
        RepositoryProvider<WatchedValue<Glossary>>.value(
          value: dependencies.glossary,
        ),
        RepositoryProvider<GlossarySearch>.value(
          value: dependencies.glossarySearch,
        ),
      ],
      child: BlocProvider<SettingsBloc>(
        lazy: false,
        create: (context) =>
            SettingsBloc(settingsStore: context.read<SettingsStore>()),
        child: UiKitApp(
          onGenerateTitle: configuration.title,
          theme: configuration.theme,
          localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            ...configuration.localizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          navigatorObservers: [dependencies.analyticsNavigatorObserver],
          home: OnboardingGate(
            home: HomePage(
              loadQuestionCatalog: dependencies.loadQuestionCatalog,
            ),
          ),
        ),
      ),
    );
  }
}
