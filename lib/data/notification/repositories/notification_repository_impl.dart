import 'package:dartz/dartz.dart';
import 'package:team_task/core/error/failures.dart';
import 'package:team_task/core/error/firebase_failure_mapper.dart';
import 'package:team_task/data/notification/sources/notification_firebase_source.dart';
import 'package:team_task/domain/notification/entities/app_notification.dart';
import 'package:team_task/domain/notification/repositories/i_notification_repository.dart';
import 'package:team_task/service_locator.dart';

class NotificationRepositoryImpl implements INotificationRepository {
  NotificationFirebaseSource get _source => sl<NotificationFirebaseSource>();

  @override
  Stream<List<AppNotificationEntity>> watchNotifications(String userId) {
    return _source
        .watchNotifications(userId)
        .map((list) => list.map((m) => m.toEntity()).toList());
  }

  @override
  Future<Either<Failure, Unit>> create({
    required String userId,
    required String title,
    required String body,
    String? taskId,
    String? projectId,
  }) async {
    try {
      await _source.create(
        userId: userId,
        title: title,
        body: body,
        taskId: taskId,
        projectId: projectId,
      );
      return const Right(unit);
    } catch (e) {
      return Left(mapFirebaseError(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> markAsRead(String notificationId) async {
    try {
      await _source.markAsRead(notificationId);
      return const Right(unit);
    } catch (e) {
      return Left(mapFirebaseError(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> markAllRead(String userId) async {
    try {
      await _source.markAllRead(userId);
      return const Right(unit);
    } catch (e) {
      return Left(mapFirebaseError(e));
    }
  }
}
