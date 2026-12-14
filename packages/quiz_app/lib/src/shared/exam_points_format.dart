import 'package:intl/intl.dart' as intl;

import '../../l10n/app_localizations.dart';

/// Points as the simulacro screens write them: up to two decimals with the
/// locale's separators, and a true minus sign (−) rather than a hyphen.
abstract final class ExamPointsFormat {
  /// A total, such as "28,25", "−1,75" or "40".
  static String total(AppLocalizations l10n, double points) {
    final digits = _digits(l10n, points);
    return points < 0 ? '−$digits' : digits;
  }

  /// What an answer adds or takes away, such as "+1", "−0,25" or "0".
  static String signed(AppLocalizations l10n, double points) {
    final digits = _digits(l10n, points);
    if (points < 0) return '−$digits';
    return points > 0 ? '+$digits' : digits;
  }

  /// Like [signed], but zero has a sign too, "+0", so that a list of points
  /// reads alike, as the preset editor writes them.
  static String alwaysSigned(AppLocalizations l10n, double points) {
    final digits = _digits(l10n, points);
    return points < 0 ? '−$digits' : '+$digits';
  }

  static String _digits(AppLocalizations l10n, double points) {
    return intl.NumberFormat('#,##0.##', l10n.localeName).format(points.abs());
  }
}
