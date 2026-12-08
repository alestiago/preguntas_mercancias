import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:scs_preguntas/gen/assets.gen.dart';

void main() {
  test('every illustration exists', () {
    for (final asset in Assets.illustrations.values) {
      expect(File(asset.path).existsSync(), isTrue, reason: asset.path);
    }
  });
}
