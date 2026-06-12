import 'package:dartz/dartz.dart';
import 'package:team_task/core/error/failures.dart';
import 'package:team_task/core/error/firebase_failure_mapper.dart';
import 'package:team_task/data/task/sources/task_firebase_source.dart';
import 'package:team_task/domain/task/entities/task.dart';
import 'package:team_task/domain/task/entities/task_status.dart';
import 'package:team_task/domain/task/repositories/i_task_repository.dart';
import 'package:team_task/service_locator.dart';

class TaskRepositoryImpl implements ITaskRepository {
  TaskFirebaseSource get _source => sl<TaskFirebaseSource>();

  @override
  Stream<List<TaskEntity>> watchTasks(String projectId) {
    return _source
        .watchTasks(projectId)
        .map((list) => list.map((m) => m.toEntity()).toList());
  }

  @override
  Stream<TaskEntity?> watchTask(String taskId) {
    return _source.watchTask(taskId).map((m) => m?.toEntity());
  }

  @override
  Future<Either<Failure, TaskEntity>> createTask({
    required String projectId,
    required String title,
    required String description,
    String? assigneeId,
    DateTime? startDate,
    DateTime? dueDate,
  }) async {
    try {
      final model = await _source.createTask(
        projectId: projectId,
        title: title,
        description: description,
        assigneeId: assigneeId,
        startDate: startDate,
        dueDate: dueDate,
      );
      return Right(model.toEntity());
    } catch (e) {
      return Left(mapFirebaseError(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateDates({
    required String taskId,
    DateTime? startDate,
    DateTime? dueDate,
  }) async {
    try {
      await _source.updateDates(
        taskId: taskId,
        startDate: startDate,
        dueDate: dueDate,
      );
      return const Right(unit);
    } catch (e) {
      return Left(mapFirebaseError(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateStatus({
    required String taskId,
    required TaskStatus status,
  }) async {
    try {
      await _source.updateStatus(taskId: taskId, status: status);
      return const Right(unit);
    } catch (e) {
      return Left(mapFirebaseError(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> assignTask({
    required String taskId,
    required String? assigneeId,
  }) async {
    try {
      await _source.assignTask(taskId: taskId, assigneeId: assigneeId);
      return const Right(unit);
    } catch (e) {
      return Left(mapFirebaseError(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteTask(String taskId) async {
    try {
      await _source.deleteTask(taskId);
      return const Right(unit);
    } catch (e) {
      return Left(mapFirebaseError(e));
    }
  }
}
