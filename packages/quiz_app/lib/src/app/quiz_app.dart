import 'dart:math';

import 'package:entitlement_repository/entitlement_repository.dart';
import 'package:exam_preset_repository/exam_preset_repository.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:question_bank_repository/question_bank_repository.dart';
import 'package:analytics_repository/analytics_repository.dart';
import 'package:authentication_repository/authentication_repository.dart';
import 'package:account_session_repository/account_session_repository.dart';
import 'package:exam_repository/exam_repository.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:settings_repository/settings_repository.dart';
import 'package:study_progress_repository/study_progress_repository.dart';
import 'package:search_repository/search_repository.dart';

import '../../l10n/app_localizations.dart';
import '../navigation/analytics_navigator_observer.dart';
import 'app_dependencies.dart';
import 'quiz_app_configuration.dart';
import '../home/home_page.dart';
import '../onboarding/onboarding_gate.dart';
import '../exam_attempts/cubit/pending_exam_attempt_cubit.dart';
import '../glossary/cubit/glossary_terms_cubit.dart';
import '../settings/bloc/settings_bloc.dart';
import '../settings/cubit/account_status_cubit.dart';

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
        RepositoryProvider<AnalyticsRepository>.value(
          value: dependencies.analyticsRepository,
        ),
        if (dependencies.authenticationRepository case final authentication?)
          RepositoryProvider<AuthenticationRepository>.value(
            value: authentication,
          ),
        if (dependencies.accountSessionRepository case final sessions?)
          RepositoryProvider<AccountSessionRepository>.value(value: sessions),
        RepositoryProvider<AnalyticsNavigatorObserver>.value(
          value: dependencies.analyticsNavigatorObserver,
        ),
        RepositoryProvider<QuestionBankRepository>.value(
          value: dependencies.questionBank,
        ),
        RepositoryProvider<StudyProgressRepository>.value(
          value: dependencies.studyProgressRepository,
        ),
        RepositoryProvider<ExamRepository>.value(
          value: dependencies.examRepository,
        ),
        RepositoryProvider<ExamPresetRepository>.value(
          value: dependencies.examPresetRepository,
        ),
        RepositoryProvider<SettingsRepository>.value(
          value: dependencies.settingsRepository,
        ),
        RepositoryProvider<SearchRepository>.value(
          value: dependencies.searchRepository,
        ),
        RepositoryProvider<EntitlementRepository>.value(
          value: dependencies.entitlementRepository,
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          if (dependencies.authenticationRepository case final authentication?)
            BlocProvider(
              lazy: false,
              create: (_) =>
                  AccountStatusCubit(authenticationRepository: authentication),
            ),
          BlocProvider<SettingsBloc>(
            lazy: false,
            create: (context) => SettingsBloc(
              settingsRepository: context.read<SettingsRepository>(),
            ),
          ),
          // Several screens show, replace or discard the simulacro in
          // progress, so the app holds the one watch of it.
          BlocProvider<GlossaryTermsCubit>(
            create: (context) => GlossaryTermsCubit(
              questionBank: context.read<QuestionBankRepository>(),
            ),
          ),
          BlocProvider<PendingExamAttemptCubit>(
            create: (context) => PendingExamAttemptCubit(
              examRepository: context.read<ExamRepository>(),
            ),
          ),
        ],
        child: UiKitApp(
          onGenerateTitle: configuration.title,
          theme: configuration.theme,
          localizationsDelegates: [
            ...AppLocalizations.localizationsDelegates,
            ...configuration.localizationsDelegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          navigatorObservers: [dependencies.analyticsNavigatorObserver],
          home: OnboardingGate(home: const HomePage()),
        ),
      ),
    );
  }
}
