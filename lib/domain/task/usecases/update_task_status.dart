import 'package:dartz/dartz.dart';
import 'package:team_task/core/error/failures.dart';
import 'package:team_task/core/usecase/usecase.dart';
import 'package:team_task/domain/task/entities/task_status.dart';
import 'package:team_task/domain/task/repositories/i_task_repository.dart';
import 'package:team_task/service_locator.dart';

class UpdateTaskStatusParams {
  final String taskId;
  final TaskStatus status;
  const UpdateTaskStatusParams({required this.taskId, required this.status});
}

class UpdateTaskStatusUseCase extends UseCase<Unit, UpdateTaskStatusParams> {
  @override
  Future<Either<Failure, Unit>> call({UpdateTaskStatusParams? params}) {
    return sl<ITaskRepository>().updateStatus(
      taskId: params!.taskId,
      status: params.status,
    );
  }
}
