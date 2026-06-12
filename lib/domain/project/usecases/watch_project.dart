import 'package:team_task/domain/project/entities/project.dart';
import 'package:team_task/domain/project/repositories/i_project_repository.dart';
import 'package:team_task/service_locator.dart';

class WatchProjectUseCase {
  Stream<ProjectEntity?> call(String projectId) {
    return sl<IProjectRepository>().watchProject(projectId);
  }
}
