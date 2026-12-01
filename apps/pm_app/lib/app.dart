import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_persistence/quiz_persistence.dart';

import 'l10n/app_localizations.dart';
import 'src/app/app_dependencies.dart';
import 'src/app/theme/pm_theme.dart';
import 'src/home/home_page.dart';
import 'src/onboarding/onboarding_gate.dart';
import 'src/settings/bloc/settings_bloc.dart';

export 'src/app/app_dependencies.dart' show AppDependencies;

final class PreguntasMercanciasApp extends StatelessWidget {
  const PreguntasMercanciasApp({required this.dependencies, super.key});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<QuestionProgressStore>.value(
          value: dependencies.questionProgressStore,
        ),
        RepositoryProvider<SettingsStore>.value(
          value: dependencies.settingsStore,
        ),
      ],
      child: BlocProvider<SettingsBloc>(
        lazy: false,
        create: (context) =>
            SettingsBloc(settingsStore: context.read<SettingsStore>()),
        child: MaterialApp(
          onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: PmTheme.light,
          home: OnboardingGate(
            home: QuestionHomePage(
              loadQuestionCatalog: dependencies.loadQuestionCatalog,
            ),
          ),
        ),
      ),
    );
  }
}
