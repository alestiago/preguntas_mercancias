import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  test('defines shared layout tokens', () {
    expect(AppLayout.maxContentWidth, 860);
    expect(
      AppLayout.controlHeight,
      greaterThanOrEqualTo(AppLayout.minTouchTarget),
    );
  });

  test('the spacing scale grows', () {
    const scale = [
      AppSpacing.space2,
      AppSpacing.space4,
      AppSpacing.space8,
      AppSpacing.space12,
      AppSpacing.space16,
      AppSpacing.space20,
      AppSpacing.space24,
      AppSpacing.space28,
      AppSpacing.space32,
    ];
    for (var i = 1; i < scale.length; i++) {
      expect(scale[i], greaterThan(scale[i - 1]));
    }
  });
}
