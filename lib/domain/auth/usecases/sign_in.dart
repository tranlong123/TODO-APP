import 'package:dartz/dartz.dart';
import 'package:team_task/core/error/failures.dart';
import 'package:team_task/core/usecase/usecase.dart';
import 'package:team_task/domain/auth/entities/app_user.dart';
import 'package:team_task/domain/auth/repositories/i_auth_repository.dart';
import 'package:team_task/service_locator.dart';

class SignInParams {
  final String email;
  final String password;
  const SignInParams({required this.email, required this.password});
}

class SignInUseCase extends UseCase<AppUserEntity, SignInParams> {
  @override
  Future<Either<Failure, AppUserEntity>> call({SignInParams? params}) {
    return sl<IAuthRepository>().signIn(
      email: params!.email,
      password: params.password,
    );
  }
}
