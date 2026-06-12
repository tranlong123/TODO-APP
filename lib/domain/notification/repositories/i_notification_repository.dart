import 'package:dartz/dartz.dart';
import 'package:team_task/core/error/failures.dart';
import 'package:team_task/domain/notification/entities/app_notification.dart';

abstract class INotificationRepository {
  /// Stream thông báo của một user (mới → cũ).
  Stream<List<AppNotificationEntity>> watchNotifications(String userId);

  Future<Either<Failure, Unit>> create({
    required String userId,
    required String title,
    required String body,
    String? taskId,
    String? projectId,
  });

  Future<Either<Failure, Unit>> markAsRead(String notificationId);

  Future<Either<Failure, Unit>> markAllRead(String userId);
}
