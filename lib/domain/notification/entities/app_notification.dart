import 'package:equatable/equatable.dart';

class AppNotificationEntity extends Equatable {
  final String id;
  final String userId; // người nhận
  final String title;
  final String body;
  final String? taskId;
  final String? projectId;
  final bool read;
  final DateTime? createdAt;

  const AppNotificationEntity({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    this.taskId,
    this.projectId,
    this.read = false,
    this.createdAt,
  });

  @override
  List<Object?> get props =>
      [id, userId, title, body, taskId, projectId, read, createdAt];
}
