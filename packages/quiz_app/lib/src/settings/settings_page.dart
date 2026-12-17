import 'package:authentication_repository/authentication_repository.dart';
import 'package:dart_kit/dart_kit.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' as intl;
import 'package:entitlement_repository/entitlement_repository.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';
import 'package:exam_repository/exam_repository.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:analytics_repository/analytics_repository.dart'
    show AnalyticsScreen;
import 'package:study_progress_repository/study_progress_repository.dart';

import '../../l10n/app_localizations.dart';
import '../app/quiz_app_configuration.dart';
import '../exam_presets/exam_presets_page.dart';
import '../feature_limits/feature_limits_page.dart';
import '../glossary/cubit/glossary_terms_cubit.dart';
import '../glossary/glossary_page.dart';
import '../navigation/app_navigator.dart';
import '../onboarding/onboarding_page.dart';
import '../premium/widgets/premium_badge.dart';
import '../shared/state/action_cubit.dart';
import 'bloc/settings_bloc.dart';
import 'cubit/account_status_cubit.dart';
import 'cubit/entitlement_override_cubit.dart';
import 'cubit/premium_status_cubit.dart';
import 'cubit/progress_reset_cubit.dart';
import 'cubit/sign_out_cubit.dart';
import 'question_credits_page.dart';
import '../navigation/app_page.dart';

const appVersion = '1.0.0+1';

class SettingsPage extends StatelessWidget implements AppPage {
  /// Finds what Ajustes says about the user's Premium in tests.
  @visibleForTesting
  static const premiumStatusKey = ValueKey('premium-status');

  /// Finds the answer-shuffle switch in tests.
  @visibleForTesting
  static const shuffleAnswersSwitchKey = ValueKey('shuffle-answers-switch');

  /// Finds the tile that resets the progress in tests.
  static const resetProgressTileKey = ValueKey('reset-progress-tile');

  /// Finds the glossary section in tests.
  @visibleForTesting
  static const glossarySectionKey = ValueKey('glossary-section');

  /// Finds the tile that opens the glossary in tests.
  static const glossaryTileKey = ValueKey('glossary-tile');

  /// Finds the tile that opens the simulacro presets in tests.
  static const examPresetsTileKey = ValueKey('exam-presets-tile');

  /// Finds the tile that shows the onboarding again in tests.
  static const replayOnboardingTileKey = ValueKey('replay-onboarding-tile');

  /// Finds the developer option that changes the entitlements in tests.
  static const entitlementOverrideKey = ValueKey('entitlement-override');

  /// Finds the developer option that opens the feature limits in tests.
  @visibleForTesting
  static const featureLimitsTileKey = ValueKey('feature-limits-tile');

  /// Finds the tile that opens the question credits in tests.
  static const questionCreditsTileKey = ValueKey('question-credits-tile');

  /// Finds the button that confirms resetting the progress in tests.
  static const confirmResetProgressButtonKey = ValueKey(
    'confirm-reset-progress-button',
  );

  const SettingsPage({super.key, this.showDeveloperOptions = kDebugMode});

  /// Shows tools for developers, such as replaying onboarding. Defaults to
  /// debug builds only; tests pass it explicitly.
  final bool showDeveloperOptions;

  @override
  AnalyticsScreen get screen => AnalyticsScreen.settings;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => PremiumStatusCubit(
            entitlementRepository: context.read<EntitlementRepository>(),
          ),
        ),
        BlocProvider(
          create: (context) => ProgressResetCubit(
            studyProgressRepository: context.read<StudyProgressRepository>(),
            examRepository: context.read<ExamRepository>(),
          ),
        ),
        if (showDeveloperOptions)
          BlocProvider(
            create: (context) => EntitlementOverrideCubit(
              entitlementRepository: context.read<EntitlementRepository>(),
            ),
          ),
      ],
      child: _ConnectedSettingsView(showDeveloperOptions: showDeveloperOptions),
    );
  }
}

class _ConnectedSettingsView extends StatelessWidget {
  const _ConnectedSettingsView({required this.showDeveloperOptions});

  final bool showDeveloperOptions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final settings = context.watch<SettingsBloc>().state;
    final resetting = context.select(
      (ProgressResetCubit cubit) => cubit.state == ActionStatus.inProgress,
    );
    final termCount = context.select(
      (GlossaryTermsCubit cubit) => cubit.state.terms.length,
    );
    final credits = context.read<QuizAppConfiguration>().questionCredits?.call(
      context,
    );

    void showMessage(BuildContext context, String message) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }

    return MultiBlocListener(
      listeners: [
        _ProgressResetSucceededListener(
          onSucceeded: (context) => showMessage(context, l10n.progressReset),
        ),
        _ProgressResetFailedListener(
          onFailed: (context) =>
              showMessage(context, l10n.progressResetFailure),
        ),
      ],
      child: SettingsView(
        accountRows: _accountRows(context),
        premiumSection: const _PremiumSection(),
        developerOptions: showDeveloperOptions
            ? const _DeveloperOptionsSection()
            : null,
        answerShuffleEnabled: settings.answerShuffleEnabled,
        onAnswerShuffleChanged: settings is SettingsLoaded
            ? (enabled) => context.read<SettingsBloc>().add(
                AnswerShuffleToggled(enabled),
              )
            : null,
        onResetProgress: resetting
            ? null
            : () => context.read<ProgressResetCubit>().reset(),
        glossaryTermCount: termCount,
        onOpenGlossary: () =>
            AppNavigator.push<void>(context, const GlossaryPage()),
        onOpenExamPresets: () =>
            AppNavigator.push<void>(context, const ExamPresetsPage()),
        onOpenQuestionCredits: credits == null
            ? null
            : () => AppNavigator.push<void>(
                context,
                QuestionCreditsPage(credits: credits),
              ),
      ),
    );
  }

  List<Widget> _accountRows(BuildContext context) {
    final cubit = context.watch<AccountStatusCubit?>();
    if (cubit == null || cubit.state is AsyncLoading) return const [];
    final l10n = AppLocalizations.of(context);
    final user = cubit.state.valueOrNull;
    return [
      if (user == null)
        AppListRow(
          title: Text(l10n.accountLoadFailure),
          subtitle: Text(l10n.retry),
          leading: const AppStatusBadge(child: Icon(Icons.refresh)),
          showsChevron: false,
          onTap: cubit.retry,
        )
      else if (user.isAnonymous)
        AppListRow(
          leading: const AppStatusBadge(child: Icon(Icons.person_outline)),
          title: Text(l10n.guestAccount),
          subtitle: Text(l10n.anonymousSession),
        )
      else ...[
        _ProfileRow(user: user),
        BlocProvider(
          create: (context) => SignOutCubit(
            authenticationRepository: context.read<AuthenticationRepository>(),
          ),
          child: _SignOutRow(user: user),
        ),
      ],
    ];
  }
}

/// Settings presentation shared by the connected page and the catalog.
/// Navigation, persistence and account state belong to the caller.
class SettingsView extends StatelessWidget {
  const SettingsView({
    super.key,
    required this.accountRows,
    this.premiumSection,
    this.developerOptions,
    required this.answerShuffleEnabled,
    required this.onAnswerShuffleChanged,
    required this.onResetProgress,
    required this.glossaryTermCount,
    required this.onOpenGlossary,
    required this.onOpenExamPresets,
    this.onOpenQuestionCredits,
    this.onBack,
  });

  final List<Widget> accountRows;
  final Widget? premiumSection;
  final Widget? developerOptions;
  final bool answerShuffleEnabled;
  final ValueChanged<bool>? onAnswerShuffleChanged;

  /// Null while a reset is in progress. Invoked only after confirmation.
  final VoidCallback? onResetProgress;
  final int glossaryTermCount;
  final VoidCallback onOpenGlossary;
  final VoidCallback onOpenExamPresets;
  final VoidCallback? onOpenQuestionCredits;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppTopBar(
        leading: onBack == null ? null : BackButton(onPressed: onBack),
        title: Text(l10n.settingsTitle),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: AppSpacing.space24),
          children: [
            if (accountRows.isNotEmpty)
              _SettingsSection(
                title: Text(l10n.accountSectionTitle),
                children: accountRows,
              ),
            ?premiumSection,
            _SettingsSection(
              key: const ValueKey('study-section'),
              title: Text(l10n.studySectionTitle),
              children: [
                _AnswerShuffleRow(
                  enabled: answerShuffleEnabled,
                  onChanged: onAnswerShuffleChanged,
                ),
                _ResetProgressRow(onReset: onResetProgress),
              ],
            ),
            if (glossaryTermCount > 0)
              _GlossarySection(
                termCount: glossaryTermCount,
                onTap: onOpenGlossary,
              ),
            _SimulacroSection(onTap: onOpenExamPresets),
            ?developerOptions,
            _InformationSection(onOpenQuestionCredits: onOpenQuestionCredits),
          ],
        ),
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    final name = user.name?.trim() ?? '';
    final email = user.email?.trim() ?? '';
    return AppListRow(
      leading: const AppStatusBadge(child: Icon(Icons.person)),
      title: Text(
        name.isEmpty ? AppLocalizations.of(context).signedInAccount : name,
      ),
      subtitle: email.isEmpty ? null : Text(email),
    );
  }
}

class _SignOutRow extends StatelessWidget {
  const _SignOutRow({required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.watch<SignOutCubit>();
    return _SignOutFailedListener(
      onFailed: () =>
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(l10n.signOutFailure))),
      child: AppListRow(
        title: Text(cubit.isBusy ? l10n.signingOut : l10n.signOut),
        trailing: const Icon(Icons.logout, size: 20),
        showsChevron: false,
        onTap: cubit.isBusy ? null : () => cubit.signOut(user),
      ),
    );
  }
}

class _SignOutFailedListener extends BlocListener<SignOutCubit, ActionStatus> {
  _SignOutFailedListener({required VoidCallback onFailed, required super.child})
    : super(
        listenWhen: (_, status) => status == ActionStatus.failure,
        listener: (_, _) => onFailed(),
      );
}

/// Calls [onSucceeded] each time the progress is reset.
class _ProgressResetSucceededListener
    extends BlocListener<ProgressResetCubit, ActionStatus> {
  _ProgressResetSucceededListener({
    required void Function(BuildContext context) onSucceeded,
  }) : super(
         listenWhen: (_, status) => status == ActionStatus.success,
         listener: (context, _) => onSucceeded(context),
       );
}

/// Calls [onFailed] each time resetting the progress fails.
class _ProgressResetFailedListener
    extends BlocListener<ProgressResetCubit, ActionStatus> {
  _ProgressResetFailedListener({
    required void Function(BuildContext context) onFailed,
  }) : super(
         listenWhen: (_, status) => status == ActionStatus.failure,
         listener: (context, _) => onFailed(context),
       );
}

/// How long is left of the user's Premium, or when it ended. Only for users
/// who bought it.
class _PremiumSection extends StatelessWidget {
  const _PremiumSection();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final status = context.watch<PremiumStatusCubit>().state;
    String format(DateTime date) =>
        intl.DateFormat.yMMMd(l10n.localeName).format(date.toLocal());

    final (title, subtitle) = switch (status) {
      NoPremium() => (null, null),
      ActivePremium(:final endsAt?, :final daysLeft?) => (
        l10n.premiumStatusDaysLeft(daysLeft),
        l10n.premiumStatusEndsOn(format(endsAt)),
      ),
      ActivePremium() => (l10n.premiumStatusActive, l10n.premiumStatusNoEnd),
      EndedPremium(:final endedAt) => (
        l10n.premiumStatusEnded,
        l10n.premiumStatusEndedOn(format(endedAt)),
      ),
    };
    if (title == null || subtitle == null) {
      return const SizedBox.shrink();
    }

    return _SettingsSection(
      key: const ValueKey('premium-section'),
      title: Text(l10n.entitlementPremium),
      children: [
        AppListRow(
          key: SettingsPage.premiumStatusKey,
          leading: const PremiumBadge(size: 28),
          title: Text(title),
          subtitle: Text(subtitle),
          showsChevron: false,
        ),
      ],
    );
  }
}

class _AnswerShuffleRow extends StatelessWidget {
  const _AnswerShuffleRow({required this.enabled, required this.onChanged});

  final bool enabled;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final onChanged = this.onChanged;
    return AppListRow(
      key: SettingsPage.shuffleAnswersSwitchKey,
      title: Text(l10n.shuffleAnswersTitle),
      subtitle: Text(l10n.shuffleAnswersSubtitle),
      trailing: AppSwitch(value: enabled, onChanged: onChanged),
      onTap: onChanged == null ? null : () => onChanged(!enabled),
      showsChevron: false,
    );
  }
}

class _ResetProgressRow extends StatelessWidget {
  const _ResetProgressRow({required this.onReset});

  final VoidCallback? onReset;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = UiKitTheme.of(context).colors;
    final inProgress = onReset == null;

    return AppListRow(
      key: SettingsPage.resetProgressTileKey,
      title: Text(
        l10n.resetProgress,
        style: TextStyle(color: colors.incorrect),
      ),
      subtitle: Text(l10n.resetProgressSubtitle),
      trailing: inProgress
          ? const SizedBox.square(
              dimension: 24,
              child: AppLoadingIndicator(
                style: AppLoadingIndicatorStyle(dimension: 20, strokeWidth: 2),
              ),
            )
          : null,
      onTap: inProgress ? null : () => _confirmResetProgress(context),
      showsChevron: false,
    );
  }

  Future<void> _confirmResetProgress(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await AppConfirmDialog.show(
      context,
      title: Text(l10n.resetProgressConfirmationTitle),
      content: Text(l10n.resetProgressConfirmationMessage),
      cancelLabel: Text(l10n.cancel),
      confirmLabel: Text(
        l10n.resetProgress,
        key: SettingsPage.confirmResetProgressButtonKey,
      ),
    );

    if (!confirmed || !context.mounted) {
      return;
    }

    onReset?.call();
  }
}

/// Only for banks with a glossary (ADR 0010), loaded with the catalog before
/// settings can open. Shows nothing otherwise.
class _GlossarySection extends StatelessWidget {
  const _GlossarySection({required this.termCount, required this.onTap});

  final int termCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _SettingsSection(
      key: SettingsPage.glossarySectionKey,
      title: Text(l10n.glossarySectionTitle),
      children: [
        AppListRow(
          key: SettingsPage.glossaryTileKey,
          title: Text(l10n.glossaryTermsTitle),
          subtitle: Text(l10n.glossaryTermsSubtitle(termCount)),
          onTap: onTap,
        ),
      ],
    );
  }
}

class _SimulacroSection extends StatelessWidget {
  const _SimulacroSection({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return _SettingsSection(
      key: const ValueKey('simulacro-section'),
      title: Text(l10n.simulacroSectionTitle),
      children: [
        AppListRow(
          key: SettingsPage.examPresetsTileKey,
          title: Text(l10n.examPresetsTitle),
          subtitle: Text(l10n.examPresetsSubtitle),
          onTap: onTap,
        ),
      ],
    );
  }
}

class _DeveloperOptionsSection extends StatelessWidget {
  const _DeveloperOptionsSection();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return _SettingsSection(
      key: const ValueKey('developer-options-section'),
      title: Text(l10n.developerOptionsTitle),
      children: [
        AppListRow(
          key: SettingsPage.replayOnboardingTileKey,
          title: Text(l10n.replayOnboarding),
          subtitle: Text(l10n.replayOnboardingSubtitle),
          // Settings' context pops the top route: onboarding.
          onTap: () => AppNavigator.push<void>(
            context,
            OnboardingPage(onFinished: () => AppNavigator.pop(context)),
          ),
        ),
        const _EntitlementOverrideRow(),
        AppListRow(
          key: SettingsPage.featureLimitsTileKey,
          title: Text(l10n.featureLimits),
          subtitle: Text(l10n.featureLimitsSubtitle),
          onTap: () =>
              AppNavigator.push<void>(context, const FeatureLimitsPage()),
        ),
      ],
    );
  }
}

/// Tests the app with what the user really bought, with nothing, or with
/// one entitlement. Up to three entitlements fit the segmented control.
class _EntitlementOverrideRow extends StatelessWidget {
  const _EntitlementOverrideRow();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final entitlementOverride = context.watch<EntitlementOverrideCubit>().state;
    // Null uses the real entitlements, then none, then each one alone.
    final choices = <Set<Entitlement>?>[
      null,
      const {},
      for (final entitlement in Entitlement.values) {entitlement},
    ];
    final selectedIndex = choices.indexWhere(
      (choice) => switch ((choice, entitlementOverride)) {
        (null, null) => true,
        (final choice?, final current?) =>
          choice.length == current.length && choice.containsAll(current),
        _ => false,
      },
    );

    return Column(
      key: SettingsPage.entitlementOverrideKey,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppListRow(
          title: Text(l10n.entitlementOverrideTitle),
          subtitle: Text(l10n.entitlementOverrideSubtitle),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.space12),
          child: AppSegmentedControl(
            segments: [
              Text(l10n.entitlementOverrideReal),
              Text(l10n.entitlementOverrideNone),
              for (final entitlement in Entitlement.values)
                Text(switch (entitlement) {
                  Entitlement.premium => l10n.entitlementPremium,
                }),
            ],
            selectedIndex: selectedIndex,
            onChanged: (index) => context
                .read<EntitlementOverrideCubit>()
                .setOverride(choices[index]),
          ),
        ),
      ],
    );
  }
}

class _InformationSection extends StatelessWidget {
  const _InformationSection({required this.onOpenQuestionCredits});

  final VoidCallback? onOpenQuestionCredits;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = UiKitTheme.of(context).colors;

    return _SettingsSection(
      key: const ValueKey('information-section'),
      title: Text(l10n.informationSectionTitle),
      children: [
        AppListRow(
          key: const ValueKey('app-version-tile'),
          title: Text(l10n.appVersion),
          trailing: Text(
            appVersion,
            style: TextStyle(
              fontWeight: FontWeight.w400,
              color: colors.onSurfaceMuted,
            ),
          ),
        ),
        if (onOpenQuestionCredits != null)
          AppListRow(
            key: SettingsPage.questionCreditsTileKey,
            title: Text(l10n.questionCredits),
            onTap: onOpenQuestionCredits,
          ),
      ],
    );
  }
}

/// A titled group of settings, with a hairline between its [children]. On
/// wide screens it keeps the width of the app's content.
class _SettingsSection extends StatelessWidget {
  const _SettingsSection({
    required this.title,
    required this.children,
    super.key,
  });

  final Widget title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AppContentFrame(
      heightFactor: 1,
      style: const AppContentFrameStyle(
        padding: EdgeInsets.fromLTRB(
          AppLayout.pageHorizontalInset,
          AppSpacing.space24,
          AppLayout.pageHorizontalInset,
          0,
        ),
      ),
      child: AppListSection(label: title, children: children),
    );
  }
}
