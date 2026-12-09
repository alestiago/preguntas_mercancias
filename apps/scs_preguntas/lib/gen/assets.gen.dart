// dart format width=80

/// GENERATED CODE - DO NOT MODIFY BY HAND
/// *****************************************************
///  FlutterGen
/// *****************************************************

// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: deprecated_member_use,directives_ordering,implicit_dynamic_list_literal,unnecessary_import

import 'package:flutter/widgets.dart';

class $AssetsIllustrationsGen {
  const $AssetsIllustrationsGen();

  /// File path: assets/illustrations/answer_shuffle.png
  AssetGenImage get answerShuffle =>
      const AssetGenImage('assets/illustrations/answer_shuffle.png');

  /// File path: assets/illustrations/clipboard.png
  AssetGenImage get clipboard =>
      const AssetGenImage('assets/illustrations/clipboard.png');

  /// File path: assets/illustrations/clipboard_tilted.png
  AssetGenImage get clipboardTilted =>
      const AssetGenImage('assets/illustrations/clipboard_tilted.png');

  /// File path: assets/illustrations/exam_paper.png
  AssetGenImage get examPaper =>
      const AssetGenImage('assets/illustrations/exam_paper.png');

  /// File path: assets/illustrations/file_box.png
  AssetGenImage get fileBox =>
      const AssetGenImage('assets/illustrations/file_box.png');

  /// File path: assets/illustrations/magnifier.png
  AssetGenImage get magnifier =>
      const AssetGenImage('assets/illustrations/magnifier.png');

  /// File path: assets/illustrations/mug.png
  AssetGenImage get mug => const AssetGenImage('assets/illustrations/mug.png');

  /// File path: assets/illustrations/pen.png
  AssetGenImage get pen => const AssetGenImage('assets/illustrations/pen.png');

  /// File path: assets/illustrations/plaster.png
  AssetGenImage get plaster =>
      const AssetGenImage('assets/illustrations/plaster.png');

  /// File path: assets/illustrations/stethoscope.png
  AssetGenImage get stethoscope =>
      const AssetGenImage('assets/illustrations/stethoscope.png');

  /// File path: assets/illustrations/television_no_ads.png
  AssetGenImage get televisionNoAds =>
      const AssetGenImage('assets/illustrations/television_no_ads.png');

  /// List of all assets
  List<AssetGenImage> get values => [
    answerShuffle,
    clipboard,
    clipboardTilted,
    examPaper,
    fileBox,
    magnifier,
    mug,
    pen,
    plaster,
    stethoscope,
    televisionNoAds,
  ];
}

abstract final class Assets {
  static const $AssetsIllustrationsGen illustrations =
      $AssetsIllustrationsGen();
}

class AssetGenImage {
  const AssetGenImage(
    this._assetName, {
    this.size,
    this.flavors = const {},
    this.animation,
  });

  final String _assetName;

  final Size? size;
  final Set<String> flavors;
  final AssetGenImageAnimation? animation;

  Image image({
    Key? key,
    AssetBundle? bundle,
    ImageFrameBuilder? frameBuilder,
    ImageErrorWidgetBuilder? errorBuilder,
    String? semanticLabel,
    bool excludeFromSemantics = false,
    double? scale,
    double? width,
    double? height,
    Color? color,
    Animation<double>? opacity,
    BlendMode? colorBlendMode,
    BoxFit? fit,
    AlignmentGeometry alignment = Alignment.center,
    ImageRepeat repeat = ImageRepeat.noRepeat,
    Rect? centerSlice,
    bool matchTextDirection = false,
    bool gaplessPlayback = true,
    bool isAntiAlias = false,
    String? package,
    FilterQuality filterQuality = FilterQuality.medium,
    int? cacheWidth,
    int? cacheHeight,
  }) {
    return Image.asset(
      _assetName,
      key: key,
      bundle: bundle,
      frameBuilder: frameBuilder,
      errorBuilder: errorBuilder,
      semanticLabel: semanticLabel,
      excludeFromSemantics: excludeFromSemantics,
      scale: scale,
      width: width,
      height: height,
      color: color,
      opacity: opacity,
      colorBlendMode: colorBlendMode,
      fit: fit,
      alignment: alignment,
      repeat: repeat,
      centerSlice: centerSlice,
      matchTextDirection: matchTextDirection,
      gaplessPlayback: gaplessPlayback,
      isAntiAlias: isAntiAlias,
      package: package,
      filterQuality: filterQuality,
      cacheWidth: cacheWidth,
      cacheHeight: cacheHeight,
    );
  }

  ImageProvider provider({AssetBundle? bundle, String? package}) {
    return AssetImage(_assetName, bundle: bundle, package: package);
  }

  String get path => _assetName;

  String get keyName => _assetName;
}

class AssetGenImageAnimation {
  const AssetGenImageAnimation({
    required this.isAnimation,
    required this.duration,
    required this.frames,
  });

  final bool isAnimation;
  final Duration duration;
  final int frames;
}
