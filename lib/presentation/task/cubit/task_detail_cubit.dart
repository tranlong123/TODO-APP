import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:team_task/core/usecase/usecase.dart';
import 'package:team_task/domain/auth/entities/app_user.dart';
import 'package:team_task/domain/comment/entities/comment.dart';
import 'package:team_task/domain/comment/usecases/add_comment.dart';
import 'package:team_task/domain/comment/usecases/watch_comments.dart';
import 'package:team_task/domain/task/entities/task.dart';
import 'package:team_task/domain/task/entities/task_status.dart';
import 'package:team_task/domain/task/usecases/update_task_status.dart';
import 'package:team_task/domain/task/usecases/update_task_dates.dart';
import 'package:team_task/domain/task/usecases/watch_task.dart';
import 'package:team_task/domain/user/usecases/get_users.dart';
import 'package:team_task/service_locator.dart';

part 'task_detail_state.dart';

class TaskDetailCubit extends Cubit<TaskDetailState> {
  final String taskId;
  StreamSubscription<TaskEntity?>? _taskSub;
  StreamSubscription<List<CommentEntity>>? _commentSub;

  TaskDetailCubit(this.taskId) : super(const TaskDetailState());

  Future<void> start() async {
    emit(state.copyWith(isLoading: true));

    final usersResult = await sl<GetUsersUseCase>().call(params: const NoParams());
    usersResult.fold((_) {}, (users) => emit(state.copyWith(users: users)));

    _taskSub?.cancel();
    _taskSub = sl<WatchTaskUseCase>().call(taskId).listen(
          (task) => emit(state.copyWith(task: task, isLoading: false)),
        );

    _commentSub?.cancel();
    _commentSub = sl<WatchCommentsUseCase>().call(taskId).listen(
          (comments) => emit(state.copyWith(comments: comments)),
        );
  }

  Future<String?> addComment({
    required String userId,
    required String content,
    String? imagePath,
  }) async {
    emit(state.copyWith(isSending: true));
    final result = await sl<AddCommentUseCase>().call(
      params: AddCommentParams(
        taskId: taskId,
        userId: userId,
        content: content,
        imagePath: imagePath,
      ),
    );
    emit(state.copyWith(isSending: false));
    return result.fold((f) => f.message, (_) => null);
  }

  Future<void> updateStatus(TaskStatus status) async {
    await sl<UpdateTaskStatusUseCase>().call(
      params: UpdateTaskStatusParams(taskId: taskId, status: status),
    );
  }

  Future<void> updateDates({DateTime? startDate, DateTime? dueDate}) async {
    await sl<UpdateTaskDatesUseCase>().call(
      params: UpdateTaskDatesParams(
        taskId: taskId,
        startDate: startDate,
        dueDate: dueDate,
      ),
    );
  }

  @override
  Future<void> close() {
    _taskSub?.cancel();
    _commentSub?.cancel();
    return super.close();
  }
}
