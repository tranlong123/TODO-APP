import 'package:dartz/dartz.dart';
import 'package:team_task/core/error/failures.dart';
import 'package:team_task/core/usecase/usecase.dart';
import 'package:team_task/domain/user/repositories/i_user_repository.dart';
import 'package:team_task/service_locator.dart';

class UpdateProfileParams {
  final String userId;
  final String name;
  const UpdateProfileParams({required this.userId, required this.name});
}

class UpdateProfileUseCase extends UseCase<Unit, UpdateProfileParams> {
  @override
  Future<Either<Failure, Unit>> call({UpdateProfileParams? params}) {
    return sl<IUserRepository>().updateProfile(
      userId: params!.userId,
      name: params.name,
    );
  }
}
