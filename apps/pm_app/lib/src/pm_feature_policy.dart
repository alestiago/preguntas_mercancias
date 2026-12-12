import 'package:quiz_entitlements/quiz_entitlements.dart';

/// What Preguntas Mercancías gives for free, and what Premium adds
/// (ADR 0012): three official exams in a lifetime, then unlimited with
/// Premium. Everything else is free.
const pmFeaturePolicy = FeaturePolicy(
  free: {Feature.officialExam: UsageLimitFeatureRule(3)},
  grants: {
    Entitlement.premium: {Feature.officialExam: UnlimitedFeatureRule()},
  },
);
