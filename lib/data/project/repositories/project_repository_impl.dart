import 'package:dartz/dartz.dart';
import 'package:team_task/core/error/failures.dart';
import 'package:team_task/core/error/firebase_failure_mapper.dart';
import 'package:team_task/data/project/sources/project_firebase_source.dart';
import 'package:team_task/domain/project/entities/project.dart';
import 'package:team_task/domain/project/repositories/i_project_repository.dart';
import 'package:team_task/service_locator.dart';

class ProjectRepositoryImpl implements IProjectRepository {
  ProjectFirebaseSource get _source => sl<ProjectFirebaseSource>();

  @override
  Stream<List<ProjectEntity>> watchProjects(String uid) {
    return _source
        .watchProjects(uid)
        .map((list) => list.map((m) => m.toEntity()).toList());
  }

  @override
  Stream<ProjectEntity?> watchProject(String projectId) {
    return _source.watchProject(projectId).map((m) => m?.toEntity());
  }

  @override
  Future<Either<Failure, ProjectEntity>> createProject({
    required String name,
    required String ownerId,
  }) async {
    try {
      final model = await _source.createProject(name: name, ownerId: ownerId);
      return Right(model.toEntity());
    } catch (e) {
      return Left(mapFirebaseError(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> addMember({
    required String projectId,
    required String userId,
  }) async {
    try {
      await _source.addMember(projectId: projectId, userId: userId);
      return const Right(unit);
    } catch (e) {
      return Left(mapFirebaseError(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteProject(String projectId) async {
    try {
      await _source.deleteProject(projectId);
      return const Right(unit);
    } catch (e) {
      return Left(mapFirebaseError(e));
    }
  }
}
