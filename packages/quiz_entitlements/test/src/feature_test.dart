import 'package:quiz_entitlements/quiz_entitlements.dart';
import 'package:test/test.dart';

void main() {
  // The ids are stored user data: a failure here means a rename lost data.
  test('feature ids stay the same', () {
    expect(
      {for (final feature in Feature.values) feature: feature.id},
      {
        Feature.officialExam: 'official_exam',
        Feature.simulacro: 'simulacro',
        Feature.customPreset: 'custom_preset',
        Feature.fullSearch: 'full_search',
      },
    );
  });

  test('entitlement ids stay the same', () {
    expect(
      {
        for (final entitlement in Entitlement.values)
          entitlement: entitlement.id,
      },
      {Entitlement.premium: 'premium'},
    );
  });

  test('tryParse finds a known id, and nothing for an unknown one', () {
    expect(Feature.tryParse('official_exam'), Feature.officialExam);
    expect(Feature.tryParse('from_a_newer_build'), isNull);
    expect(Entitlement.tryParse('premium'), Entitlement.premium);
    expect(Entitlement.tryParse('gold'), isNull);
  });
}
