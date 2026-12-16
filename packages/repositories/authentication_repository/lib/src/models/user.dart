import 'package:equatable/equatable.dart';

/// A signed-in account. Only [id] identifies it across profile changes.
final class User extends Equatable {
  const User({
    required this.id,
    this.isAnonymous = false,
    this.email,
    this.name,
    this.photoUrl,
  }) : assert(id != '');

  final String id;

  /// A guest still has a provider identity, even without profile details.
  final bool isAnonymous;
  final String? email;
  final String? name;
  final String? photoUrl;

  @override
  List<Object?> get props => [id, isAnonymous, email, name, photoUrl];

  // Keep account details out of diagnostics, including debug builds.
  @override
  bool get stringify => false;
}
