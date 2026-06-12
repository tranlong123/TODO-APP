import 'package:team_task/domain/notification/entities/app_notification.dart';
import 'package:team_task/domain/notification/repositories/i_notification_repository.dart';
import 'package:team_task/service_locator.dart';

class WatchNotificationsUseCase {
  Stream<List<AppNotificationEntity>> call(String userId) {
    return sl<INotificationRepository>().watchNotifications(userId);
  }
}
