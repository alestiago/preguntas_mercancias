import 'package:quiz_entitlements/quiz_entitlements.dart';

import '../../../l10n/app_localizations.dart';

/// What Premium gives of [feature], as the Premium sheet and the welcome
/// screen list it. The texts say "unlimited": a grant that is still limited
/// needs texts of its own.
String premiumBenefitText(AppLocalizations l10n, Feature feature) {
  return switch (feature) {
    Feature.officialExam => l10n.premiumBenefitOfficialExam,
    Feature.simulacro => l10n.premiumBenefitSimulacro,
    Feature.customPreset => l10n.premiumBenefitCustomPreset,
    Feature.fullSearch => l10n.premiumBenefitFullSearch,
  };
}
