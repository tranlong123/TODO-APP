import 'package:dartz/dartz.dart';
import 'package:team_task/core/error/failures.dart';
import 'package:team_task/domain/auth/entities/app_user.dart';

abstract class IUserRepository {
  /// Lấy toàn bộ user (để chọn assignee / thêm thành viên).
  Future<Either<Failure, List<AppUserEntity>>> getUsers();

  /// Lấy nhiều user theo danh sách id.
  Future<Either<Failure, List<AppUserEntity>>> getUsersByIds(List<String> ids);

  /// Lưu FCM token cho user hiện tại (gửi push khi assign).
  Future<Either<Failure, Unit>> saveFcmToken(String userId, String token);

  /// Cập nhật hồ sơ (tên hiển thị).
  Future<Either<Failure, Unit>> updateProfile({
    required String userId,
    required String name,
  });
}
