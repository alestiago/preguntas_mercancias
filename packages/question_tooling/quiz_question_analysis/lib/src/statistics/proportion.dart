import 'dart:math' as math;

/// How often something happened: [hits] out of [total], compared with the
/// rate [chance] that guessing would give.
final class Proportion {
  const Proportion({
    required this.hits,
    required this.total,
    required this.chance,
  }) : assert(hits >= 0 && hits <= total),
       assert(chance >= 0 && chance <= 1);

  final int hits;
  final int total;

  /// The rate expected if the pattern meant nothing, such as 0.25 for "the
  /// longest of four answers is the key".
  final double chance;

  /// Fewer observations than this make any rate anecdotal.
  static const minimumTotal = 20;

  double get rate => total == 0 ? 0 : hits / total;

  /// How many times more often than [chance] it happened.
  double get lift => chance == 0 ? 0 : rate / chance;

  /// The 95% Wilson score interval of [rate], which stays inside 0–1 and
  /// behaves with small samples and rates near the ends.
  ({double lower, double upper}) get interval {
    if (total == 0) {
      return (lower: 0, upper: 1);
    }
    const z = 1.959963984540054;
    final n = total.toDouble();
    final p = rate;
    final denominator = 1 + z * z / n;
    final centre = (p + z * z / (2 * n)) / denominator;
    final margin =
        z * math.sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / denominator;
    return (
      lower: math.max(0, centre - margin),
      upper: math.min(1, centre + margin),
    );
  }

  /// What the data supports.
  Verdict get verdict {
    if (total < minimumTotal) {
      return Verdict.tooFew;
    }
    final (:lower, :upper) = interval;
    if (lower > chance) {
      return Verdict.moreOften;
    }
    if (upper < chance) {
      return Verdict.lessOften;
    }
    return Verdict.noDifference;
  }
}

/// Whether a [Proportion] differs from chance, at 95% confidence.
enum Verdict {
  moreOften('▲ above chance'),
  lessOften('▼ below chance'),
  noDifference('= like chance'),
  tooFew('… too few');

  const Verdict(this.label);

  final String label;
}
