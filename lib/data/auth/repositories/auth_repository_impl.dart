import 'package:dartz/dartz.dart';
import 'package:team_task/core/error/failures.dart';
import 'package:team_task/core/error/firebase_failure_mapper.dart';
import 'package:team_task/data/auth/sources/auth_firebase_source.dart';
import 'package:team_task/domain/auth/entities/app_user.dart';
import 'package:team_task/domain/auth/repositories/i_auth_repository.dart';
import 'package:team_task/service_locator.dart';

class AuthRepositoryImpl implements IAuthRepository {
  AuthFirebaseSource get _source => sl<AuthFirebaseSource>();

  @override
  Stream<AppUserEntity?> authStateChanges() {
    return _source.authStateChanges().map((m) => m?.toEntity());
  }

  @override
  Future<Either<Failure, AppUserEntity>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final model = await _source.signIn(email: email, password: password);
      return Right(model.toEntity());
    } catch (e) {
      return Left(mapFirebaseError(e));
    }
  }

  @override
  Future<Either<Failure, AppUserEntity>> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final model = await _source.signUp(
        name: name,
        email: email,
        password: password,
      );
      return Right(model.toEntity());
    } catch (e) {
      return Left(mapFirebaseError(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> signOut() async {
    try {
      await _source.signOut();
      return const Right(unit);
    } catch (e) {
      return Left(mapFirebaseError(e));
    }
  }

  @override
  Future<Either<Failure, AppUserEntity>> currentUser() async {
    try {
      final model = await _source.currentUser();
      if (model == null) {
        return const Left(AuthFailure('Chưa đăng nhập'));
      }
      return Right(model.toEntity());
    } catch (e) {
      return Left(mapFirebaseError(e));
    }
  }
}
