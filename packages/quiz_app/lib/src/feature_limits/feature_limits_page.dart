import 'package:analytics_repository/analytics_repository.dart'
    show AnalyticsScreen;
import 'package:entitlement_repository/entitlement_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../navigation/app_page.dart';
import 'cubit/feature_limits_cubit.dart';
import 'view/feature_limits_view.dart';

/// What each feature allows the user, how much they used of it, and when
/// that renews.
///
/// For now only the developer options of the settings link here.
class FeatureLimitsPage extends StatelessWidget implements AppPage {
  const FeatureLimitsPage({super.key});

  @override
  AnalyticsScreen get screen => AnalyticsScreen.featureLimits;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => FeatureLimitsCubit(
        entitlementRepository: context.read<EntitlementRepository>(),
      )..watch(),
      child: const FeatureLimitsView(),
    );
  }
}
