import 'package:dartz/dartz.dart';
import 'package:team_task/core/error/failures.dart';
import 'package:team_task/core/usecase/usecase.dart';
import 'package:team_task/domain/task/repositories/i_task_repository.dart';
import 'package:team_task/service_locator.dart';

class UpdateTaskDatesParams {
  final String taskId;
  final DateTime? startDate;
  final DateTime? dueDate;
  const UpdateTaskDatesParams({
    required this.taskId,
    this.startDate,
    this.dueDate,
  });
}

class UpdateTaskDatesUseCase extends UseCase<Unit, UpdateTaskDatesParams> {
  @override
  Future<Either<Failure, Unit>> call({UpdateTaskDatesParams? params}) {
    return sl<ITaskRepository>().updateDates(
      taskId: params!.taskId,
      startDate: params.startDate,
      dueDate: params.dueDate,
    );
  }
}
