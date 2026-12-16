/// The store could not be reached, for example offline: what features see
/// when `EntitlementRepository.offerFor` or `restore` can't ask the store.
final class StoreUnavailableException implements Exception {
  const StoreUnavailableException([this.cause]);

  /// What the store reported, for logs.
  final Object? cause;

  @override
  String toString() => 'StoreUnavailableException: $cause';
}
