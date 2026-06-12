import 'package:dartz/dartz.dart';
import 'package:team_task/core/error/failures.dart';
import 'package:team_task/core/usecase/usecase.dart';
import 'package:team_task/domain/auth/entities/app_user.dart';
import 'package:team_task/domain/user/repositories/i_user_repository.dart';
import 'package:team_task/service_locator.dart';

class GetUsersUseCase extends UseCase<List<AppUserEntity>, NoParams> {
  @override
  Future<Either<Failure, List<AppUserEntity>>> call({NoParams? params}) {
    return sl<IUserRepository>().getUsers();
  }
}
