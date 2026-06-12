import 'package:dartz/dartz.dart';
import 'package:team_task/core/error/failures.dart';
import 'package:team_task/domain/task/entities/task.dart';
import 'package:team_task/domain/task/entities/task_status.dart';

abstract class ITaskRepository {
  /// Stream task của một project.
  Stream<List<TaskEntity>> watchTasks(String projectId);

  /// Stream một task theo id (null nếu đã xoá).
  Stream<TaskEntity?> watchTask(String taskId);

  Future<Either<Failure, TaskEntity>> createTask({
    required String projectId,
    required String title,
    required String description,
    String? assigneeId,
    DateTime? startDate,
    DateTime? dueDate,
  });

  Future<Either<Failure, Unit>> updateDates({
    required String taskId,
    DateTime? startDate,
    DateTime? dueDate,
  });

  Future<Either<Failure, Unit>> updateStatus({
    required String taskId,
    required TaskStatus status,
  });

  Future<Either<Failure, Unit>> assignTask({
    required String taskId,
    required String? assigneeId,
  });

  Future<Either<Failure, Unit>> deleteTask(String taskId);
}
