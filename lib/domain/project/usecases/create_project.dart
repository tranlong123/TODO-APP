import 'package:dartz/dartz.dart';
import 'package:team_task/core/error/failures.dart';
import 'package:team_task/core/usecase/usecase.dart';
import 'package:team_task/domain/project/entities/project.dart';
import 'package:team_task/domain/project/repositories/i_project_repository.dart';
import 'package:team_task/service_locator.dart';

class CreateProjectParams {
  final String name;
  final String ownerId;
  const CreateProjectParams({required this.name, required this.ownerId});
}

class CreateProjectUseCase extends UseCase<ProjectEntity, CreateProjectParams> {
  @override
  Future<Either<Failure, ProjectEntity>> call({CreateProjectParams? params}) {
    return sl<IProjectRepository>().createProject(
      name: params!.name,
      ownerId: params.ownerId,
    );
  }
}
