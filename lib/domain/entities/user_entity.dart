import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String id;
  final String email;
  final String name;
  final String? phone;
  final String? address;
  final String? photoUrl;
  final String role; // USER or ADMIN
  final String? token;
  final DateTime createdAt;

  const UserEntity({
    required this.id,
    required this.email,
    required this.name,
    this.phone,
    this.address,
    this.photoUrl,
    this.role = 'USER',
    this.token,
    required this.createdAt,
  });

  bool get isAdmin => role == 'ADMIN';

  @override
  List<Object?> get props => [
    id,
    email,
    name,
    phone,
    address,
    photoUrl,
    role,
    token,
    createdAt,
  ];
}
