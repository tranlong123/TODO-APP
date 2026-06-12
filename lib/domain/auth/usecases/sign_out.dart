import 'package:dartz/dartz.dart';
import 'package:team_task/core/error/failures.dart';
import 'package:team_task/core/usecase/usecase.dart';
import 'package:team_task/domain/auth/repositories/i_auth_repository.dart';
import 'package:team_task/service_locator.dart';

class SignOutUseCase extends UseCase<Unit, NoParams> {
  @override
  Future<Either<Failure, Unit>> call({NoParams? params}) {
    return sl<IAuthRepository>().signOut();
  }
}
