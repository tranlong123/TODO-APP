part of 'task_detail_cubit.dart';

class TaskDetailState extends Equatable {
  final TaskEntity? task;
  final List<CommentEntity> comments;
  final List<AppUserEntity> users;
  final bool isLoading;
  final bool isSending;

  const TaskDetailState({
    this.task,
    this.comments = const [],
    this.users = const [],
    this.isLoading = false,
    this.isSending = false,
  });

  String nameOf(String? userId) {
    if (userId == null) return 'Chưa giao';
    for (final u in users) {
      if (u.id == userId) return u.name.isEmpty ? u.email : u.name;
    }
    return 'Không rõ';
  }

  TaskDetailState copyWith({
    TaskEntity? task,
    List<CommentEntity>? comments,
    List<AppUserEntity>? users,
    bool? isLoading,
    bool? isSending,
  }) {
    return TaskDetailState(
      task: task ?? this.task,
      comments: comments ?? this.comments,
      users: users ?? this.users,
      isLoading: isLoading ?? this.isLoading,
      isSending: isSending ?? this.isSending,
    );
  }

  @override
  List<Object?> get props => [task, comments, users, isLoading, isSending];
}
