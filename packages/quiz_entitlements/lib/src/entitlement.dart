/// Something a user owns that gives them more of some features.
///
/// [id] is stored user data (purchases are cached under it). Never change it
/// after a release. The order of the values is the order in which
/// [FeatureDecision.unlocks] offers them.
enum Entitlement {
  /// The one-time purchase.
  premium('premium');

  const Entitlement(this.id);

  /// The entitlement whose [id] is [id], or null when this version doesn't
  /// know it, such as one saved by a newer build.
  static Entitlement? tryParse(String id) =>
      values.where((entitlement) => entitlement.id == id).firstOrNull;

  final String id;
}
