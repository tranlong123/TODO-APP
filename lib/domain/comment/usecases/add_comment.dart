import 'package:dartz/dartz.dart';
import 'package:team_task/core/error/failures.dart';
import 'package:team_task/core/usecase/usecase.dart';
import 'package:team_task/domain/comment/repositories/i_comment_repository.dart';
import 'package:team_task/service_locator.dart';

class AddCommentParams {
  final String taskId;
  final String userId;
  final String content;
  final String? imagePath;
  const AddCommentParams({
    required this.taskId,
    required this.userId,
    required this.content,
    this.imagePath,
  });
}

class AddCommentUseCase extends UseCase<Unit, AddCommentParams> {
  @override
  Future<Either<Failure, Unit>> call({AddCommentParams? params}) {
    return sl<ICommentRepository>().addComment(
      taskId: params!.taskId,
      userId: params.userId,
      content: params.content,
      imagePath: params.imagePath,
    );
  }
}
