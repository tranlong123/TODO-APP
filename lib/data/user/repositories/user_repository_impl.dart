import 'package:dartz/dartz.dart';
import 'package:team_task/core/error/failures.dart';
import 'package:team_task/core/error/firebase_failure_mapper.dart';
import 'package:team_task/data/user/sources/user_firebase_source.dart';
import 'package:team_task/domain/auth/entities/app_user.dart';
import 'package:team_task/domain/user/repositories/i_user_repository.dart';
import 'package:team_task/service_locator.dart';

class UserRepositoryImpl implements IUserRepository {
  UserFirebaseSource get _source => sl<UserFirebaseSource>();

  @override
  Future<Either<Failure, List<AppUserEntity>>> getUsers() async {
    try {
      final list = await _source.getUsers();
      return Right(list.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(mapFirebaseError(e));
    }
  }

  @override
  Future<Either<Failure, List<AppUserEntity>>> getUsersByIds(
      List<String> ids) async {
    try {
      final list = await _source.getUsersByIds(ids);
      return Right(list.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(mapFirebaseError(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> saveFcmToken(String userId, String token) async {
    try {
      await _source.saveFcmToken(userId, token);
      return const Right(unit);
    } catch (e) {
      return Left(mapFirebaseError(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateProfile({
    required String userId,
    required String name,
  }) async {
    try {
      await _source.updateProfile(userId: userId, name: name);
      return const Right(unit);
    } catch (e) {
      return Left(mapFirebaseError(e));
    }
  }
}
