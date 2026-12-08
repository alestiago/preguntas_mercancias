import 'package:flutter/widgets.dart';

import '../../gen/assets.gen.dart';

/// How the app shows its hand-drawn illustrations (`Assets.illustrations`).
abstract final class ScsIllustrations {
  /// [asset] scaled to fit, as decoration: screen readers skip it.
  static Widget image(AssetGenImage asset) {
    return asset.image(fit: BoxFit.contain, excludeFromSemantics: true);
  }
}
