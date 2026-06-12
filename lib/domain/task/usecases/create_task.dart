import 'package:dartz/dartz.dart';
import 'package:team_task/core/error/failures.dart';
import 'package:team_task/core/usecase/usecase.dart';
import 'package:team_task/domain/task/entities/task.dart';
import 'package:team_task/domain/task/repositories/i_task_repository.dart';
import 'package:team_task/service_locator.dart';

class CreateTaskParams {
  final String projectId;
  final String title;
  final String description;
  final String? assigneeId;
  final DateTime? startDate;
  final DateTime? dueDate;
  const CreateTaskParams({
    required this.projectId,
    required this.title,
    this.description = '',
    this.assigneeId,
    this.startDate,
    this.dueDate,
  });
}

class CreateTaskUseCase extends UseCase<TaskEntity, CreateTaskParams> {
  @override
  Future<Either<Failure, TaskEntity>> call({CreateTaskParams? params}) {
    return sl<ITaskRepository>().createTask(
      projectId: params!.projectId,
      title: params.title,
      description: params.description,
      assigneeId: params.assigneeId,
      startDate: params.startDate,
      dueDate: params.dueDate,
    );
  }
}
