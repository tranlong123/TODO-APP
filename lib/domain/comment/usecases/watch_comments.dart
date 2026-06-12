import 'package:team_task/domain/comment/entities/comment.dart';
import 'package:team_task/domain/comment/repositories/i_comment_repository.dart';
import 'package:team_task/service_locator.dart';

class WatchCommentsUseCase {
  Stream<List<CommentEntity>> call(String taskId) {
    return sl<ICommentRepository>().watchComments(taskId);
  }
}
