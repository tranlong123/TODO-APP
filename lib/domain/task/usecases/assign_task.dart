import 'package:dartz/dartz.dart';
import 'package:team_task/core/error/failures.dart';
import 'package:team_task/core/usecase/usecase.dart';
import 'package:team_task/domain/task/repositories/i_task_repository.dart';
import 'package:team_task/service_locator.dart';

class AssignTaskParams {
  final String taskId;
  final String? assigneeId;
  const AssignTaskParams({required this.taskId, this.assigneeId});
}

class AssignTaskUseCase extends UseCase<Unit, AssignTaskParams> {
  @override
  Future<Either<Failure, Unit>> call({AssignTaskParams? params}) {
    return sl<ITaskRepository>().assignTask(
      taskId: params!.taskId,
      assigneeId: params.assigneeId,
    );
  }
}
