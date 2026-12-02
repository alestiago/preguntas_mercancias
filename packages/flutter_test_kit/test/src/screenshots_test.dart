import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_test_kit/flutter_test_kit.dart';

void main() {
  test('screenshot tests only run in a screenshot run', () {
    // verify.sh never sets the variable, so the gate never takes screenshots.
    expect(screenshotDirectory, isNull);
  });
}
