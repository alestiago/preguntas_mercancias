import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:analytics_repository/analytics_repository.dart'
    show AnalyticsScreen;
import 'package:ui_kit/ui_kit.dart';

import '../navigation/analytics_screen_scope.dart';
import '../settings/bloc/settings_bloc.dart';
import 'onboarding_page.dart';

enum _GateDestination { loading, onboarding, home }

/// Shows onboarding on first launch and [home] otherwise.
///
/// Never blocks the app: if settings fail to load, the user goes home.
/// Completing onboarding updates [SettingsBloc], and this widget swaps to
/// [home] without a navigation call. Without navigation, the observer doesn't
/// see the swap, so each destination counts its own screen.
class OnboardingGate extends StatelessWidget {
  const OnboardingGate({super.key, required this.home});

  final Widget home;

  static _GateDestination _destinationFor(SettingsState state) {
    return switch (state) {
      SettingsLoading() => _GateDestination.loading,
      SettingsLoaded(onboardingCompleted: false) => _GateDestination.onboarding,
      SettingsLoaded() || SettingsLoadFailure() => _GateDestination.home,
    };
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      buildWhen: (previous, current) =>
          _destinationFor(previous) != _destinationFor(current),
      builder: (context, state) {
        return switch (_destinationFor(state)) {
          _GateDestination.loading => const Scaffold(
            body: AppLoadingIndicator(),
          ),
          _GateDestination.onboarding => AnalyticsScreenScope(
            key: const ValueKey(AnalyticsScreen.onboarding),
            screen: AnalyticsScreen.onboarding,
            child: OnboardingPage(
              onFinished: () =>
                  context.read<SettingsBloc>().add(const OnboardingCompleted()),
            ),
          ),
          _GateDestination.home => AnalyticsScreenScope(
            key: const ValueKey(AnalyticsScreen.home),
            screen: AnalyticsScreen.home,
            child: home,
          ),
        };
      },
    );
  }
}
