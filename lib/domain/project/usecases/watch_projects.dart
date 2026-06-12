import 'package:team_task/domain/project/entities/project.dart';
import 'package:team_task/domain/project/repositories/i_project_repository.dart';
import 'package:team_task/service_locator.dart';

/// Stream use case — trả thẳng Stream (không bọc Either).
class WatchProjectsUseCase {
  Stream<List<ProjectEntity>> call(String uid) {
    return sl<IProjectRepository>().watchProjects(uid);
  }
}
