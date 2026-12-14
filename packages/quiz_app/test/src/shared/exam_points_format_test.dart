import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/l10n/app_localizations.dart';
import 'package:quiz_app/src/shared/exam_points_format.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('es'));

  group('total', () {
    test('writes up to two decimals with a comma', () {
      expect(ExamPointsFormat.total(l10n, 28.25), '28,25');
      expect(ExamPointsFormat.total(l10n, 40), '40');
      expect(ExamPointsFormat.total(l10n, 1 / 3), '0,33');
    });

    test('writes a minus sign, not a hyphen', () {
      expect(ExamPointsFormat.total(l10n, -1.75), '−1,75');
    });
  });

  group('signed', () {
    test('marks what adds and what takes away', () {
      expect(ExamPointsFormat.signed(l10n, 1), '+1');
      expect(ExamPointsFormat.signed(l10n, -0.25), '−0,25');
    });

    test('writes zero without a sign', () {
      expect(ExamPointsFormat.signed(l10n, 0), '0');
      expect(ExamPointsFormat.signed(l10n, -0.0), '0');
    });
  });

  group('alwaysSigned', () {
    test('marks what adds and what takes away', () {
      expect(ExamPointsFormat.alwaysSigned(l10n, 1.5), '+1,5');
      expect(ExamPointsFormat.alwaysSigned(l10n, -0.25), '−0,25');
    });

    test('writes zero with a plus sign', () {
      expect(ExamPointsFormat.alwaysSigned(l10n, 0), '+0');
      expect(ExamPointsFormat.alwaysSigned(l10n, -0.0), '+0');
    });
  });
}
