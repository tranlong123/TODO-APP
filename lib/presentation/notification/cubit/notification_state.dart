part of 'notification_cubit.dart';

class NotificationState extends Equatable {
  final List<AppNotificationEntity> items;

  const NotificationState({this.items = const []});

  int get unreadCount => items.where((n) => !n.read).length;

  NotificationState copyWith({List<AppNotificationEntity>? items}) {
    return NotificationState(items: items ?? this.items);
  }

  @override
  List<Object?> get props => [items];
}
