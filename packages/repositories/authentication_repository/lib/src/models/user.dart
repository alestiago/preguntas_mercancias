import 'package:equatable/equatable.dart';

/// A signed-in account. Only [id] identifies it across profile changes.
final class User extends Equatable {
  const User({required this.id, this.email, this.name, this.photoUrl})
    : assert(id != '');

  final String id;
  final String? email;
  final String? name;
  final String? photoUrl;

  @override
  List<Object?> get props => [id, email, name, photoUrl];

  // Keep account details out of diagnostics, including debug builds.
  @override
  bool get stringify => false;
}
