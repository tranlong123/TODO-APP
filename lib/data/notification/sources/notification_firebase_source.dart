import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:team_task/data/notification/models/app_notification_model.dart';

abstract class NotificationFirebaseSource {
  Stream<List<AppNotificationModel>> watchNotifications(String userId);
  Future<void> create({
    required String userId,
    required String title,
    required String body,
    String? taskId,
    String? projectId,
  });
  Future<void> markAsRead(String notificationId);
  Future<void> markAllRead(String userId);
}

class NotificationFirebaseSourceImpl implements NotificationFirebaseSource {
  final FirebaseFirestore _db;
  NotificationFirebaseSourceImpl({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _notifications =>
      _db.collection('notifications');

  @override
  Stream<List<AppNotificationModel>> watchNotifications(String userId) {
    return _notifications
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snap) => snap.docs.map(AppNotificationModel.fromDoc).toList()
          ..sort((a, b) =>
              (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0))));
  }

  @override
  Future<void> create({
    required String userId,
    required String title,
    required String body,
    String? taskId,
    String? projectId,
  }) {
    return _notifications.add(AppNotificationModel.createMap(
      userId: userId,
      title: title,
      body: body,
      taskId: taskId,
      projectId: projectId,
    ));
  }

  @override
  Future<void> markAsRead(String notificationId) {
    return _notifications.doc(notificationId).update({'read': true});
  }

  @override
  Future<void> markAllRead(String userId) async {
    final snap = await _notifications
        .where('userId', isEqualTo: userId)
        .where('read', isEqualTo: false)
        .get();
    final batch = _db.batch();
    for (final doc in snap.docs) {
      batch.update(doc.reference, {'read': true});
    }
    await batch.commit();
  }
}
