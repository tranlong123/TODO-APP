import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:team_task/core/usecase/usecase.dart';
import 'package:team_task/domain/auth/entities/app_user.dart';
import 'package:team_task/domain/notification/usecases/create_notification.dart';
import 'package:team_task/domain/project/entities/project.dart';
import 'package:team_task/domain/project/usecases/add_member.dart';
import 'package:team_task/domain/project/usecases/watch_project.dart';
import 'package:team_task/domain/task/entities/task.dart';
import 'package:team_task/domain/task/entities/task_status.dart';
import 'package:team_task/domain/task/usecases/assign_task.dart';
import 'package:team_task/domain/task/usecases/create_task.dart';
import 'package:team_task/domain/task/usecases/update_task_status.dart';
import 'package:team_task/domain/task/usecases/watch_tasks.dart';
import 'package:team_task/domain/user/usecases/get_users.dart';
import 'package:team_task/service_locator.dart';

part 'project_board_state.dart';

class ProjectBoardCubit extends Cubit<ProjectBoardState> {
  final String projectId;
  final String currentUserId;
  StreamSubscription<List<TaskEntity>>? _sub;
  StreamSubscription<ProjectEntity?>? _projectSub;

  ProjectBoardCubit(this.projectId, this.currentUserId)
      : super(const ProjectBoardState());

  Future<void> start() async {
    emit(state.copyWith(isLoading: true));

    // Tải danh sách user 1 lần để hiển thị tên assignee + chọn người giao.
    final usersResult = await sl<GetUsersUseCase>().call(params: const NoParams());
    usersResult.fold(
      (_) {},
      (users) => emit(state.copyWith(users: users)),
    );

    _projectSub?.cancel();
    _projectSub = sl<WatchProjectUseCase>().call(projectId).listen(
          (project) => emit(state.copyWith(project: project)),
        );

    _sub?.cancel();
    _sub = sl<WatchTasksUseCase>().call(projectId).listen(
      (tasks) => emit(state.copyWith(tasks: tasks, isLoading: false, error: null)),
      onError: (e) => emit(state.copyWith(isLoading: false, error: e.toString())),
    );
  }

  Future<String?> addMember(String userId) async {
    final result = await sl<AddMemberUseCase>().call(
      params: AddMemberParams(projectId: projectId, userId: userId),
    );
    return result.fold((f) => f.message, (_) => null);
  }

  Future<String?> createTask({
    required String title,
    required String description,
    String? assigneeId,
    DateTime? startDate,
    DateTime? dueDate,
  }) async {
    final result = await sl<CreateTaskUseCase>().call(
      params: CreateTaskParams(
        projectId: projectId,
        title: title,
        description: description,
        assigneeId: assigneeId,
        startDate: startDate,
        dueDate: dueDate,
      ),
    );
    return result.fold(
      (f) => f.message,
      (task) {
        _notifyAssignee(assigneeId, task.title, taskId: task.id);
        return null;
      },
    );
  }

  Future<void> updateStatus(String taskId, TaskStatus status) async {
    await sl<UpdateTaskStatusUseCase>().call(
      params: UpdateTaskStatusParams(taskId: taskId, status: status),
    );
  }

  Future<void> assign(String taskId, String? assigneeId) async {
    await sl<AssignTaskUseCase>().call(
      params: AssignTaskParams(taskId: taskId, assigneeId: assigneeId),
    );
    final matches = state.tasks.where((t) => t.id == taskId);
    final title = matches.isEmpty ? 'công việc' : matches.first.title;
    _notifyAssignee(assigneeId, title, taskId: taskId);
  }

  /// Tạo thông báo cho người được giao (không tự thông báo cho chính mình).
  void _notifyAssignee(String? assigneeId, String taskTitle, {String? taskId}) {
    if (assigneeId == null || assigneeId == currentUserId) return;
    final actor = state.nameOf(currentUserId);
    sl<CreateNotificationUseCase>().call(
      params: CreateNotificationParams(
        userId: assigneeId,
        title: 'Bạn được giao công việc',
        body: '$actor giao cho bạn: $taskTitle',
        taskId: taskId,
        projectId: projectId,
      ),
    );
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    _projectSub?.cancel();
    return super.close();
  }
}
