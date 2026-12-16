/// A sync in flight: its place among the syncs, and how many purchases had
/// been delivered when it asked the store.
typedef SyncTicket = ({int sequence, int deliveriesBefore});

/// Keeps the store's answers in order, so that a sync's answer, which takes
/// time to arrive:
///
/// - never replaces the answer of a sync that started after it, and
/// - never undoes a purchase the store delivered while it waited.
///
/// Call [startSync] before asking the store, then [acceptSync] when the
/// answer's turn to be applied comes, and [recordDelivery] at each
/// delivery's turn.
final class DeliveryLedger {
  int _startedSyncs = 0;
  int _appliedSync = 0;
  int _deliveries = 0;

  /// The delivery count at which each product was last delivered.
  final Map<String, int> _lastDelivery = {};

  /// Takes the next place for a sync about to ask the store.
  SyncTicket startSync() =>
      (sequence: ++_startedSyncs, deliveriesBefore: _deliveries);

  /// Notes that the store delivered [productId].
  void recordDelivery(String productId) {
    _lastDelivery[productId] = ++_deliveries;
  }

  /// Whether the answer of the sync with [ticket] may be applied, and what it
  /// must leave as it is.
  ///
  /// Null when a sync that started later was applied already: this answer is
  /// stale. Otherwise marks it applied and returns the products delivered
  /// since it started.
  Set<String>? acceptSync(SyncTicket ticket) {
    if (ticket.sequence <= _appliedSync) return null;
    _appliedSync = ticket.sequence;
    return {
      for (final MapEntry(key: productId, value: delivery)
          in _lastDelivery.entries)
        if (delivery > ticket.deliveriesBefore) productId,
    };
  }
}
