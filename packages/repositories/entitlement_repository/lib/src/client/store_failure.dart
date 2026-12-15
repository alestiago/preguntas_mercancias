/// Why a transaction or a call to the store failed.
enum StoreFailure {
  /// The store could not be reached.
  storeUnavailable,

  /// This device or account may not pay, such as parental controls.
  paymentNotAllowed,

  /// The store doesn't sell the product.
  productUnavailable,

  /// The account already owns the product, or a purchase of it is unfinished.
  alreadyOwned,

  /// The purchase failed the check on the device: it may be forged.
  unverified,

  /// Anything else.
  unknown,
}
