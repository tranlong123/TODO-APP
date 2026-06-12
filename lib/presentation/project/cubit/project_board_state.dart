part of 'project_board_cubit.dart';

class ProjectBoardState extends Equatable {
  final ProjectEntity? project;
  final List<TaskEntity> tasks;
  final List<AppUserEntity> users;
  final bool isLoading;
  final String? error;

  const ProjectBoardState({
    this.project,
    this.tasks = const [],
    this.users = const [],
    this.isLoading = false,
    this.error,
  });

  /// User chưa phải thành viên (để hiển thị danh sách có thể thêm).
  List<AppUserEntity> get nonMembers {
    final members = project?.members ?? const [];
    return users.where((u) => !members.contains(u.id)).toList();
  }

  /// User đã là thành viên.
  List<AppUserEntity> get memberUsers {
    final members = project?.members ?? const [];
    return users.where((u) => members.contains(u.id)).toList();
  }

  List<TaskEntity> byStatus(TaskStatus status) =>
      tasks.where((t) => t.status == status).toList();

  /// Tên hiển thị của user theo id (rỗng nếu chưa giao).
  String nameOf(String? userId) {
    if (userId == null) return 'Chưa giao';
    for (final u in users) {
      if (u.id == userId) return u.name.isEmpty ? u.email : u.name;
    }
    return 'Không rõ';
  }

  ProjectBoardState copyWith({
    ProjectEntity? project,
    List<TaskEntity>? tasks,
    List<AppUserEntity>? users,
    bool? isLoading,
    String? error,
  }) {
    return ProjectBoardState(
      project: project ?? this.project,
      tasks: tasks ?? this.tasks,
      users: users ?? this.users,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  @override
  List<Object?> get props => [project, tasks, users, isLoading, error];
}
