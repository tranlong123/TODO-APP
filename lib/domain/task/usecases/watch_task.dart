import 'package:team_task/domain/task/entities/task.dart';
import 'package:team_task/domain/task/repositories/i_task_repository.dart';
import 'package:team_task/service_locator.dart';

class WatchTaskUseCase {
  Stream<TaskEntity?> call(String taskId) {
    return sl<ITaskRepository>().watchTask(taskId);
  }
}
