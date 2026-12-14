import 'package:quiz_entitlements/quiz_entitlements.dart';

/// What Preguntas Mercancías gives for free, and what Premium adds
/// (ADR 0012): three official exams in a lifetime, then unlimited with
/// Premium; and saving simulacro presets, new or changed, only with
/// Premium. Premium lasts a year from the purchase.
/// Everything else is free.
const pmFeaturePolicy = FeaturePolicy(
  free: {
    Feature.officialExam: UsageLimitFeatureRule(3),
    Feature.customPreset: LockedFeatureRule(),
  },
  grants: {
    Entitlement.premium: {
      Feature.officialExam: UnlimitedFeatureRule(),
      Feature.customPreset: UnlimitedFeatureRule(),
    },
  },
  durations: {Entitlement.premium: Duration(days: 365)},
);
