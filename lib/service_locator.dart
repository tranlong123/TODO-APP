import 'package:get_it/get_it.dart';

import 'package:team_task/common/blocs/auth/auth_state_cubit.dart';
import 'package:team_task/common/services/notification/fcm_service.dart';

// Sources
import 'package:team_task/data/auth/sources/auth_firebase_source.dart';
import 'package:team_task/data/user/sources/user_firebase_source.dart';
import 'package:team_task/data/project/sources/project_firebase_source.dart';
import 'package:team_task/data/task/sources/task_firebase_source.dart';
import 'package:team_task/data/comment/sources/comment_firebase_source.dart';
import 'package:team_task/data/notification/sources/notification_firebase_source.dart';

// Repositories
import 'package:team_task/data/auth/repositories/auth_repository_impl.dart';
import 'package:team_task/data/user/repositories/user_repository_impl.dart';
import 'package:team_task/data/project/repositories/project_repository_impl.dart';
import 'package:team_task/data/task/repositories/task_repository_impl.dart';
import 'package:team_task/data/comment/repositories/comment_repository_impl.dart';
import 'package:team_task/data/notification/repositories/notification_repository_impl.dart';
import 'package:team_task/domain/auth/repositories/i_auth_repository.dart';
import 'package:team_task/domain/user/repositories/i_user_repository.dart';
import 'package:team_task/domain/project/repositories/i_project_repository.dart';
import 'package:team_task/domain/task/repositories/i_task_repository.dart';
import 'package:team_task/domain/comment/repositories/i_comment_repository.dart';
import 'package:team_task/domain/notification/repositories/i_notification_repository.dart';

// UseCases
import 'package:team_task/domain/auth/usecases/sign_in.dart';
import 'package:team_task/domain/auth/usecases/sign_up.dart';
import 'package:team_task/domain/auth/usecases/sign_out.dart';
import 'package:team_task/domain/user/usecases/get_users.dart';
import 'package:team_task/domain/user/usecases/update_profile.dart';
import 'package:team_task/domain/project/usecases/watch_projects.dart';
import 'package:team_task/domain/project/usecases/watch_project.dart';
import 'package:team_task/domain/project/usecases/create_project.dart';
import 'package:team_task/domain/project/usecases/add_member.dart';
import 'package:team_task/domain/task/usecases/watch_tasks.dart';
import 'package:team_task/domain/task/usecases/watch_task.dart';
import 'package:team_task/domain/task/usecases/create_task.dart';
import 'package:team_task/domain/task/usecases/update_task_status.dart';
import 'package:team_task/domain/task/usecases/update_task_dates.dart';
import 'package:team_task/domain/task/usecases/assign_task.dart';
import 'package:team_task/domain/comment/usecases/watch_comments.dart';
import 'package:team_task/domain/comment/usecases/add_comment.dart';
import 'package:team_task/domain/notification/usecases/watch_notifications.dart';
import 'package:team_task/domain/notification/usecases/create_notification.dart';
import 'package:team_task/domain/notification/usecases/mark_notification_read.dart';

final sl = GetIt.instance;

/// Đăng ký dependency theo thứ tự: Sources → Repositories → UseCases →
/// Services → Cubits global.
Future<void> setupServiceLocator() async {
  if (sl.isRegistered<IAuthRepository>()) return;

  _registerSources();
  _registerRepositories();
  _registerUseCases();
  _registerServices();
  _registerBlocs();
}

void _registerSources() {
  sl.registerLazySingleton<AuthFirebaseSource>(() => AuthFirebaseSourceImpl());
  sl.registerLazySingleton<UserFirebaseSource>(() => UserFirebaseSourceImpl());
  sl.registerLazySingleton<ProjectFirebaseSource>(
      () => ProjectFirebaseSourceImpl());
  sl.registerLazySingleton<TaskFirebaseSource>(() => TaskFirebaseSourceImpl());
  sl.registerLazySingleton<CommentFirebaseSource>(
      () => CommentFirebaseSourceImpl());
  sl.registerLazySingleton<NotificationFirebaseSource>(
      () => NotificationFirebaseSourceImpl());
}

void _registerRepositories() {
  sl.registerLazySingleton<IAuthRepository>(() => AuthRepositoryImpl());
  sl.registerLazySingleton<IUserRepository>(() => UserRepositoryImpl());
  sl.registerLazySingleton<IProjectRepository>(() => ProjectRepositoryImpl());
  sl.registerLazySingleton<ITaskRepository>(() => TaskRepositoryImpl());
  sl.registerLazySingleton<ICommentRepository>(() => CommentRepositoryImpl());
  sl.registerLazySingleton<INotificationRepository>(
      () => NotificationRepositoryImpl());
}

void _registerUseCases() {
  // Auth
  sl.registerLazySingleton(() => SignInUseCase());
  sl.registerLazySingleton(() => SignUpUseCase());
  sl.registerLazySingleton(() => SignOutUseCase());
  // User
  sl.registerLazySingleton(() => GetUsersUseCase());
  sl.registerLazySingleton(() => UpdateProfileUseCase());
  // Project
  sl.registerLazySingleton(() => WatchProjectsUseCase());
  sl.registerLazySingleton(() => WatchProjectUseCase());
  sl.registerLazySingleton(() => CreateProjectUseCase());
  sl.registerLazySingleton(() => AddMemberUseCase());
  // Task
  sl.registerLazySingleton(() => WatchTasksUseCase());
  sl.registerLazySingleton(() => WatchTaskUseCase());
  sl.registerLazySingleton(() => CreateTaskUseCase());
  sl.registerLazySingleton(() => UpdateTaskStatusUseCase());
  sl.registerLazySingleton(() => UpdateTaskDatesUseCase());
  sl.registerLazySingleton(() => AssignTaskUseCase());
  // Comment
  sl.registerLazySingleton(() => WatchCommentsUseCase());
  sl.registerLazySingleton(() => AddCommentUseCase());
  // Notification
  sl.registerLazySingleton(() => WatchNotificationsUseCase());
  sl.registerLazySingleton(() => CreateNotificationUseCase());
  sl.registerLazySingleton(() => MarkNotificationReadUseCase());
  sl.registerLazySingleton(() => MarkAllNotificationsReadUseCase());
}

void _registerServices() {
  sl.registerLazySingleton<FcmService>(() => FcmService());
}

void _registerBlocs() {
  sl.registerLazySingleton<AuthStateCubit>(() => AuthStateCubit());
}
