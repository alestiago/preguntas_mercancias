/// Something a user owns that gives them more of some features.
///
/// [id] is stored user data (purchases are cached under it). Never change it
/// after a release. The order of the values is the order in which
/// [FeatureDecision.unlocks] offers them.
enum Entitlement {
  /// The one-time purchase.
  premium('premium');

  const Entitlement(this.id);

  final String id;
}
