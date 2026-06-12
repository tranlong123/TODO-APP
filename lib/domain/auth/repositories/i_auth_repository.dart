import 'package:dartz/dartz.dart';
import 'package:team_task/core/error/failures.dart';
import 'package:team_task/domain/auth/entities/app_user.dart';

abstract class IAuthRepository {
  /// Phát ra user hiện tại mỗi khi trạng thái đăng nhập đổi (null = đã logout).
  Stream<AppUserEntity?> authStateChanges();

  Future<Either<Failure, AppUserEntity>> signIn({
    required String email,
    required String password,
  });

  Future<Either<Failure, AppUserEntity>> signUp({
    required String name,
    required String email,
    required String password,
  });

  Future<Either<Failure, Unit>> signOut();

  Future<Either<Failure, AppUserEntity>> currentUser();
}
