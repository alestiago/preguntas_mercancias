import 'package:equatable/equatable.dart';

import '../models/store_price.dart';

/// A product as the store sells it.
final class StoreProduct extends Equatable {
  const StoreProduct({required this.id, required this.price});

  /// The store's product ID, such as "premium".
  final String id;

  final StorePrice price;

  @override
  List<Object?> get props => [id, price];
}
