import 'package:snabit_task/domain/entities/user.dart';

final class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.email,
    required super.name,
    required super.token,
  });

  factory UserModel.fromJson(Map<String, Object?> json) {
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String,
      name: json['name'] as String? ?? '',
      token: json['token'] as String? ?? '',
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'email': email,
    'name': name,
    'token': token,
  };
}
