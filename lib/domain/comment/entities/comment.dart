import 'package:equatable/equatable.dart';

class CommentEntity extends Equatable {
  final String id;
  final String taskId;
  final String userId;
  final String content;
  final String? attachmentUrl;
  final DateTime? createdAt;

  const CommentEntity({
    required this.id,
    required this.taskId,
    required this.userId,
    required this.content,
    this.attachmentUrl,
    this.createdAt,
  });

  @override
  List<Object?> get props =>
      [id, taskId, userId, content, attachmentUrl, createdAt];
}
