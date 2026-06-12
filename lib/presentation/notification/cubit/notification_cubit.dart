import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:team_task/domain/notification/entities/app_notification.dart';
import 'package:team_task/domain/notification/usecases/mark_notification_read.dart';
import 'package:team_task/domain/notification/usecases/watch_notifications.dart';
import 'package:team_task/service_locator.dart';

part 'notification_state.dart';

class NotificationCubit extends Cubit<NotificationState> {
  StreamSubscription<List<AppNotificationEntity>>? _sub;
  String _userId = '';

  NotificationCubit() : super(const NotificationState());

  void start(String userId) {
    _userId = userId;
    _sub?.cancel();
    _sub = sl<WatchNotificationsUseCase>().call(userId).listen(
          (items) => emit(state.copyWith(items: items)),
        );
  }

  Future<void> markRead(String id) async {
    await sl<MarkNotificationReadUseCase>().call(params: id);
  }

  Future<void> markAllRead() async {
    if (_userId.isEmpty) return;
    await sl<MarkAllNotificationsReadUseCase>().call(params: _userId);
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
