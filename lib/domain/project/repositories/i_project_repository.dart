import 'package:dartz/dartz.dart';
import 'package:team_task/core/error/failures.dart';
import 'package:team_task/domain/project/entities/project.dart';

abstract class IProjectRepository {
  /// Stream các project mà [uid] là thành viên.
  Stream<List<ProjectEntity>> watchProjects(String uid);

  /// Stream một project theo id (null nếu đã xoá).
  Stream<ProjectEntity?> watchProject(String projectId);

  Future<Either<Failure, ProjectEntity>> createProject({
    required String name,
    required String ownerId,
  });

  Future<Either<Failure, Unit>> addMember({
    required String projectId,
    required String userId,
  });

  Future<Either<Failure, Unit>> deleteProject(String projectId);
}
