import 'package:dartz/dartz.dart';
import 'package:team_task/core/error/failures.dart';
import 'package:team_task/domain/comment/entities/comment.dart';

abstract class ICommentRepository {
  /// Stream comment của một task (cũ → mới).
  Stream<List<CommentEntity>> watchComments(String taskId);

  /// Thêm comment, có thể kèm ảnh ([imagePath] = đường dẫn file local).
  Future<Either<Failure, Unit>> addComment({
    required String taskId,
    required String userId,
    required String content,
    String? imagePath,
  });
}
