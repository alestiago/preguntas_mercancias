/// Sizes that every screen shares.
abstract final class AppLayout {
  static const maxContentWidth = 860.0;

  /// Below this shortest side, a screen is a phone's, held in one hand.
  static const compactWidth = 600.0;
  static const pageHorizontalInset = 20.0;

  /// Cards, surfaces and grouped content.
  static const cardRadius = 10.0;

  /// Buttons, fields and choice tiles.
  static const controlRadius = 10.0;
  static const dialogRadius = 14.0;

  /// The top corners of a bottom sheet.
  static const sheetRadius = 16.0;
  static const pillRadius = 999.0;

  /// The width of a line between or around content.
  static const hairline = 1.0;

  /// The height of a full-size button or field.
  static const controlHeight = 50.0;

  /// The smallest side of anything a finger has to hit.
  static const minTouchTarget = 44.0;
}

/// The spacing scale. Gaps and paddings use these steps.
abstract final class AppSpacing {
  static const space2 = 2.0;
  static const space4 = 4.0;
  static const space8 = 8.0;
  static const space12 = 12.0;
  static const space16 = 16.0;
  static const space20 = 20.0;
  static const space24 = 24.0;
  static const space28 = 28.0;
  static const space32 = 32.0;
}
