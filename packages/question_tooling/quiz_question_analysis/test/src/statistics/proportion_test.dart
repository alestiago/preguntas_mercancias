import 'package:quiz_question_analysis/quiz_question_analysis.dart';
import 'package:test/test.dart';

void main() {
  group('Proportion', () {
    test('has a rate and a lift over chance', () {
      const proportion = Proportion(hits: 50, total: 100, chance: 0.25);
      expect(proportion.rate, 0.5);
      expect(proportion.lift, 2);
    });

    test('has the Wilson interval', () {
      // Reference values for 50 of 100 at 95%.
      final (:lower, :upper) = const Proportion(
        hits: 50,
        total: 100,
        chance: 0.25,
      ).interval;
      expect(lower, closeTo(0.4038, 1e-4));
      expect(upper, closeTo(0.5962, 1e-4));
    });

    test('keeps the interval inside 0–1 at the ends', () {
      final (:lower, :upper) = const Proportion(
        hits: 0,
        total: 10,
        chance: 0.25,
      ).interval;
      expect(lower, 0);
      expect(upper, inInclusiveRange(0, 1));
    });

    test('says whether the interval excludes chance', () {
      expect(
        const Proportion(hits: 50, total: 100, chance: 0.25).verdict,
        Verdict.moreOften,
      );
      expect(
        const Proportion(hits: 5, total: 100, chance: 0.25).verdict,
        Verdict.lessOften,
      );
      expect(
        const Proportion(hits: 26, total: 100, chance: 0.25).verdict,
        Verdict.noDifference,
      );
    });

    test('calls too few cases too few, however extreme', () {
      expect(
        const Proportion(hits: 10, total: 10, chance: 0.25).verdict,
        Verdict.tooFew,
      );
    });

    test('has no rate and the widest interval without cases', () {
      const proportion = Proportion(hits: 0, total: 0, chance: 0.25);
      expect(proportion.rate, 0);
      expect(proportion.interval, (lower: 0.0, upper: 1.0));
    });
  });
}
