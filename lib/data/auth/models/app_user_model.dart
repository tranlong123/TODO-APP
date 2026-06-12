import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:team_task/domain/auth/entities/app_user.dart';

class AppUserModel {
  final String id;
  final String name;
  final String email;
  final String role;

  const AppUserModel({
    required this.id,
    required this.name,
    required this.email,
    this.role = 'member',
  });

  factory AppUserModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const {};
    return AppUserModel(
      id: doc.id,
      name: (data['name'] ?? '') as String,
      email: (data['email'] ?? '') as String,
      role: (data['role'] ?? 'member') as String,
    );
  }

  /// Map ghi vào `users/{uid}` lúc đăng ký (không gồm fcmTokens — FCM tự ghi).
  Map<String, dynamic> toCreateMap() => {
        'name': name,
        'email': email,
        'role': role,
        'fcmTokens': <String>[],
      };

  AppUserEntity toEntity() =>
      AppUserEntity(id: id, name: name, email: email, role: role);
}
