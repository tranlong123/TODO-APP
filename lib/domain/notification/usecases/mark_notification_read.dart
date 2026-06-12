import 'package:dartz/dartz.dart';
import 'package:team_task/core/error/failures.dart';
import 'package:team_task/core/usecase/usecase.dart';
import 'package:team_task/domain/notification/repositories/i_notification_repository.dart';
import 'package:team_task/service_locator.dart';

/// Đánh dấu 1 thông báo đã đọc.
class MarkNotificationReadUseCase extends UseCase<Unit, String> {
  @override
  Future<Either<Failure, Unit>> call({String? params}) {
    return sl<INotificationRepository>().markAsRead(params!);
  }
}

/// Đánh dấu tất cả thông báo của user đã đọc.
class MarkAllNotificationsReadUseCase extends UseCase<Unit, String> {
  @override
  Future<Either<Failure, Unit>> call({String? params}) {
    return sl<INotificationRepository>().markAllRead(params!);
  }
}
