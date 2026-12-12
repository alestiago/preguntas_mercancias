import 'package:dart_kit/dart_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' as intl;
import 'package:quiz_entitlements/quiz_entitlements.dart';
import 'package:ui_kit/ui_kit.dart';

import '../../../l10n/app_localizations.dart';
import '../../shared/widgets/load_failure_panel.dart';
import '../cubit/feature_limits_cubit.dart';

/// One row per feature: its name, what the rule allows, how much the user
/// used, and when that changes.
class FeatureLimitsView extends StatelessWidget {
  const FeatureLimitsView({super.key});

  /// Finds the row of [feature] in tests.
  @visibleForTesting
  static Key rowKey(Feature feature) => ValueKey('feature-limit-${feature.id}');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppTopBar(title: Text(l10n.featureLimits)),
      body: SafeArea(
        child: BlocBuilder<FeatureLimitsCubit, AsyncState<FeatureLimits>>(
          builder: (context, state) => switch (state) {
            AsyncLoading() => const AppLoadingIndicator(),
            AsyncFailure() => LoadFailurePanel(
              message: Text(l10n.featureLimitsLoadFailure),
              onRetry: () => context.read<FeatureLimitsCubit>().watch(),
            ),
            AsyncData(value: final limits) => AppContentFrame(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 24),
                children: [
                  for (final MapEntry(key: feature, value: usage)
                      in limits.usages.entries)
                    AppListRow(
                      key: rowKey(feature),
                      title: Text(_featureName(l10n, feature)),
                      subtitle: Text(_describe(l10n, usage, at: limits.at)),
                    ),
                ],
              ),
            ),
          },
        ),
      ),
    );
  }
}

String _featureName(AppLocalizations l10n, Feature feature) =>
    switch (feature) {
      Feature.officialExam => l10n.featureLimitOfficialExam,
      Feature.simulacro => l10n.featureLimitSimulacro,
      Feature.customPreset => l10n.featureLimitCustomPreset,
      Feature.fullSearch => l10n.featureLimitFullSearch,
    };

/// What [usage]'s rule allows, how much of it was used, and when that
/// changes, such as "Usados: 2 de 3 · Recuperas un uso el 14 dic 2026 9:00".
String _describe(
  AppLocalizations l10n,
  FeatureUsage usage, {
  required DateTime at,
}) {
  String date(DateTime value) =>
      intl.DateFormat.yMMMd(l10n.localeName).add_Hm().format(value.toLocal());

  final parts = switch (usage) {
    FeatureUsage(rule: UnlimitedFeatureRule()) => [l10n.featureLimitUnlimited],
    FeatureUsage(rule: LockedFeatureRule()) => [l10n.featureLimitLocked],
    FeatureUsage(rule: PreviewFeatureRule(:final visibleCount)) => [
      l10n.featureLimitPreview(visibleCount),
    ],
    FeatureUsage(
      rule: UsageLimitFeatureRule(:final maxUses, :final window),
      :final used,
      :final renewsAt,
    ) =>
      [
        l10n.featureLimitUses(used, maxUses),
        switch ((window, renewsAt)) {
          (null, _) => l10n.featureLimitForLife,
          (_, final renewsAt?) => l10n.featureLimitRenewsAt(date(renewsAt)),
          (final window?, null) => l10n.featureLimitWindow(
            _duration(l10n, window),
          ),
        },
      ],
    FeatureUsage(
      rule: TrialPeriodFeatureRule(:final duration),
      :final endsAt,
    ) =>
      [
        l10n.featureLimitTrial(_duration(l10n, duration)),
        switch (endsAt) {
          null => l10n.featureLimitTrialNotStarted,
          final endsAt when endsAt.isAfter(at) => l10n.featureLimitTrialEndsAt(
            date(endsAt),
          ),
          final endsAt => l10n.featureLimitTrialEnded(date(endsAt)),
        },
      ],
  };
  return parts.join(' · ');
}

/// [duration] in whole days, or in hours when it isn't.
String _duration(AppLocalizations l10n, Duration duration) =>
    duration.inHours % Duration.hoursPerDay == 0
    ? l10n.featureLimitDays(duration.inDays)
    : l10n.featureLimitHours(duration.inHours);
