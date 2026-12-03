import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  const UserEntity({
    required this.id,
    required this.email,
    required this.name,
    required this.token,
  });

  final String id;
  final String email;
  final String name;
  final String token;

  @override
  List<Object?> get props => [id, email, name, token];
}
