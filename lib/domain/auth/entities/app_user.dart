import 'package:equatable/equatable.dart';

/// Người dùng đã đăng nhập. Map từ Firebase Auth + doc `users/{uid}`.
class AppUserEntity extends Equatable {
  final String id;
  final String name;
  final String email;
  final String role; // "member" | "admin"

  const AppUserEntity({
    required this.id,
    required this.name,
    required this.email,
    this.role = 'member',
  });

  AppUserEntity copyWith({String? name, String? email, String? role}) {
    return AppUserEntity(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
    );
  }

  @override
  List<Object?> get props => [id, name, email, role];
}
