import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:team_task/domain/notification/entities/app_notification.dart';

class AppNotificationModel {
  final String id;
  final String userId;
  final String title;
  final String body;
  final String? taskId;
  final String? projectId;
  final bool read;
  final DateTime? createdAt;

  const AppNotificationModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    this.taskId,
    this.projectId,
    this.read = false,
    this.createdAt,
  });

  factory AppNotificationModel.fromDoc(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const {};
    return AppNotificationModel(
      id: doc.id,
      userId: (data['userId'] ?? '') as String,
      title: (data['title'] ?? '') as String,
      body: (data['body'] ?? '') as String,
      taskId: data['taskId'] as String?,
      projectId: data['projectId'] as String?,
      read: (data['read'] ?? false) as bool,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  static Map<String, dynamic> createMap({
    required String userId,
    required String title,
    required String body,
    String? taskId,
    String? projectId,
  }) =>
      {
        'userId': userId,
        'title': title,
        'body': body,
        'taskId': taskId,
        'projectId': projectId,
        'read': false,
        'createdAt': FieldValue.serverTimestamp(),
      };

  AppNotificationEntity toEntity() => AppNotificationEntity(
        id: id,
        userId: userId,
        title: title,
        body: body,
        taskId: taskId,
        projectId: projectId,
        read: read,
        createdAt: createdAt,
      );
}
