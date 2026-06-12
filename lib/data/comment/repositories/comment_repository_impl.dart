import 'package:dartz/dartz.dart';
import 'package:team_task/core/error/failures.dart';
import 'package:team_task/core/error/firebase_failure_mapper.dart';
import 'package:team_task/data/comment/sources/comment_firebase_source.dart';
import 'package:team_task/domain/comment/entities/comment.dart';
import 'package:team_task/domain/comment/repositories/i_comment_repository.dart';
import 'package:team_task/service_locator.dart';

class CommentRepositoryImpl implements ICommentRepository {
  CommentFirebaseSource get _source => sl<CommentFirebaseSource>();

  @override
  Stream<List<CommentEntity>> watchComments(String taskId) {
    return _source
        .watchComments(taskId)
        .map((list) => list.map((m) => m.toEntity()).toList());
  }

  @override
  Future<Either<Failure, Unit>> addComment({
    required String taskId,
    required String userId,
    required String content,
    String? imagePath,
  }) async {
    try {
      await _source.addComment(
        taskId: taskId,
        userId: userId,
        content: content,
        imagePath: imagePath,
      );
      return const Right(unit);
    } catch (e) {
      return Left(mapFirebaseError(e));
    }
  }
}
