import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:team_task/domain/comment/entities/comment.dart';

class CommentModel {
  final String id;
  final String taskId;
  final String userId;
  final String content;
  final String? attachmentUrl;
  final DateTime? createdAt;

  const CommentModel({
    required this.id,
    required this.taskId,
    required this.userId,
    required this.content,
    this.attachmentUrl,
    this.createdAt,
  });

  factory CommentModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const {};
    return CommentModel(
      id: doc.id,
      taskId: (data['taskId'] ?? '') as String,
      userId: (data['userId'] ?? '') as String,
      content: (data['content'] ?? '') as String,
      attachmentUrl: data['attachmentUrl'] as String?,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  static Map<String, dynamic> createMap({
    required String taskId,
    required String userId,
    required String content,
    String? attachmentUrl,
  }) =>
      {
        'taskId': taskId,
        'userId': userId,
        'content': content,
        'attachmentUrl': attachmentUrl,
        'createdAt': FieldValue.serverTimestamp(),
      };

  CommentEntity toEntity() => CommentEntity(
        id: id,
        taskId: taskId,
        userId: userId,
        content: content,
        attachmentUrl: attachmentUrl,
        createdAt: createdAt,
      );
}
