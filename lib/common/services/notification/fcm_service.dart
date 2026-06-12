import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:team_task/domain/user/repositories/i_user_repository.dart';
import 'package:team_task/service_locator.dart';

/// Background handler — phải là top-level function.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Không cần xử lý gì: hệ thống tự hiển thị notification khi app ở background.
}

/// Quản lý FCM: xin quyền, đăng ký token vào user, hiển thị local notification
/// khi app đang mở (foreground).
class FcmService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  static const _channel = AndroidNotificationChannel(
    'team_task_default',
    'Thông báo công việc',
    description: 'Thông báo khi được giao task hoặc có cập nhật',
    importance: Importance.high,
  );

  StreamSubscription<RemoteMessage>? _onMessageSub;
  StreamSubscription<String>? _onTokenRefreshSub;
  String? _userId;

  /// Gọi sau khi đăng nhập thành công. [userId] để lưu token.
  /// Bọc try/catch để lỗi FCM (vd thiếu VAPID key trên web) không làm sập app.
  Future<void> init(String userId) async {
    _userId = userId;
    try {
      await _messaging.requestPermission();

      // Local notifications không hỗ trợ web → bỏ qua.
      if (!kIsWeb) {
        const initSettings = InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(),
        );
        await _local.initialize(initSettings);
        await _local
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()
            ?.createNotificationChannel(_channel);

        _onMessageSub?.cancel();
        _onMessageSub = FirebaseMessaging.onMessage.listen(_showLocal);
      }

      // Lưu token hiện tại + lắng nghe refresh.
      final token = await _messaging.getToken();
      if (token != null) await _saveToken(token);
      _onTokenRefreshSub?.cancel();
      _onTokenRefreshSub = _messaging.onTokenRefresh.listen(_saveToken);
    } catch (e) {
      debugPrint('FCM init bỏ qua lỗi: $e');
    }
  }

  Future<void> _saveToken(String token) async {
    final uid = _userId;
    if (uid == null) return;
    await sl<IUserRepository>().saveFcmToken(uid, token);
  }

  Future<void> _showLocal(RemoteMessage message) async {
    final n = message.notification;
    if (n == null) return;
    await _local.show(
      n.hashCode,
      n.title,
      n.body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
    );
  }

  /// Gọi khi đăng xuất để dừng lắng nghe.
  Future<void> dispose() async {
    await _onMessageSub?.cancel();
    await _onTokenRefreshSub?.cancel();
    _userId = null;
  }
}
