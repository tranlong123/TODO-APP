import 'package:team_task/domain/task/entities/task.dart';
import 'package:team_task/domain/task/repositories/i_task_repository.dart';
import 'package:team_task/service_locator.dart';

class WatchTasksUseCase {
  Stream<List<TaskEntity>> call(String projectId) {
    return sl<ITaskRepository>().watchTasks(projectId);
  }
}
