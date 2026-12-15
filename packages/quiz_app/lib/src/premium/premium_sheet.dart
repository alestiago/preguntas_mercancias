import 'package:entitlement_repository/entitlement_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quiz_entitlements/quiz_entitlements.dart';
import 'package:ui_kit/ui_kit.dart';

import 'cubit/premium_cubit.dart';
import 'view/premium_sheet_view.dart';

/// The sheet shown when the user tries a feature the app limits and they
/// have none of it left: it sells the entitlement that unlocks it (ADR 0012).
///
/// Open it with [show] from where the user tried, with the feature and the
/// entitlement that `FeatureLocked.entitlement` names.
class PremiumSheet extends StatelessWidget {
  const PremiumSheet({
    super.key,
    required this.entitlementRepository,
    required this.feature,
    required this.entitlement,
  });

  final EntitlementRepository entitlementRepository;
  final Feature feature;
  final Entitlement entitlement;

  /// Shows the sheet for [feature]. Completes with true when the user may
  /// now use it, such as after buying [entitlement], and false when they closed
  /// the sheet without it, by swiping it down or tapping outside.
  static Future<bool> show(
    BuildContext context, {
    required Feature feature,
    required Entitlement entitlement,
  }) async {
    final entitlementRepository = context.read<EntitlementRepository>();
    final unlocked = await AppSheet.show<bool>(
      context,
      style: PremiumSheetView.sheetStyle(context),
      builder: (_) => PremiumSheet(
        entitlementRepository: entitlementRepository,
        feature: feature,
        entitlement: entitlement,
      ),
    );
    return unlocked ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PremiumCubit(
        entitlementRepository: entitlementRepository,
        feature: feature,
        entitlement: entitlement,
      )..watch(),
      child: _UnlockedListener(
        onUnlocked: () => Navigator.of(context).pop(true),
        child: BlocBuilder<PremiumCubit, PremiumState>(
          builder: (context, state) {
            final cubit = context.read<PremiumCubit>();
            return PremiumSheetView(
              state: state,
              onBuy: cubit.buy,
              onRetry: cubit.loadOffer,
            );
          },
        ),
      ),
    );
  }
}

/// Closes the sheet once the feature is unlocked.
class _UnlockedListener extends BlocListener<PremiumCubit, PremiumState> {
  _UnlockedListener({required VoidCallback onUnlocked, super.child})
    : super(
        listenWhen: (previous, current) =>
            !previous.isUnlocked && current.isUnlocked,
        listener: (_, _) => onUnlocked(),
      );
}
