import 'package:dartz/dartz.dart';
import 'package:team_task/core/error/failures.dart';
import 'package:team_task/core/usecase/usecase.dart';
import 'package:team_task/domain/auth/entities/app_user.dart';
import 'package:team_task/domain/auth/repositories/i_auth_repository.dart';
import 'package:team_task/service_locator.dart';

class SignUpParams {
  final String name;
  final String email;
  final String password;
  const SignUpParams({
    required this.name,
    required this.email,
    required this.password,
  });
}

class SignUpUseCase extends UseCase<AppUserEntity, SignUpParams> {
  @override
  Future<Either<Failure, AppUserEntity>> call({SignUpParams? params}) {
    return sl<IAuthRepository>().signUp(
      name: params!.name,
      email: params.email,
      password: params.password,
    );
  }
}
