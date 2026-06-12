import 'package:dartz/dartz.dart';
import 'package:team_task/core/error/failures.dart';
import 'package:team_task/core/usecase/usecase.dart';
import 'package:team_task/domain/project/repositories/i_project_repository.dart';
import 'package:team_task/service_locator.dart';

class AddMemberParams {
  final String projectId;
  final String userId;
  const AddMemberParams({required this.projectId, required this.userId});
}

class AddMemberUseCase extends UseCase<Unit, AddMemberParams> {
  @override
  Future<Either<Failure, Unit>> call({AddMemberParams? params}) {
    return sl<IProjectRepository>().addMember(
      projectId: params!.projectId,
      userId: params.userId,
    );
  }
}
