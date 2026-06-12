import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:team_task/data/auth/models/app_user_model.dart';

abstract class UserFirebaseSource {
  Future<List<AppUserModel>> getUsers();
  Future<List<AppUserModel>> getUsersByIds(List<String> ids);
  Future<void> saveFcmToken(String userId, String token);
  Future<void> updateProfile({required String userId, required String name});
}

class UserFirebaseSourceImpl implements UserFirebaseSource {
  final FirebaseFirestore _db;
  final FirebaseAuth _auth;
  UserFirebaseSourceImpl({FirebaseFirestore? db, FirebaseAuth? auth})
      : _db = db ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _users => _db.collection('users');

  @override
  Future<List<AppUserModel>> getUsers() async {
    final snap = await _users.orderBy('name').get();
    return snap.docs.map(AppUserModel.fromDoc).toList();
  }

  @override
  Future<List<AppUserModel>> getUsersByIds(List<String> ids) async {
    if (ids.isEmpty) return [];
    // Firestore whereIn giới hạn 30 phần tử → chia lô.
    final result = <AppUserModel>[];
    for (var i = 0; i < ids.length; i += 30) {
      final chunk = ids.sublist(i, i + 30 > ids.length ? ids.length : i + 30);
      final snap =
          await _users.where(FieldPath.documentId, whereIn: chunk).get();
      result.addAll(snap.docs.map(AppUserModel.fromDoc));
    }
    return result;
  }

  @override
  Future<void> updateProfile({
    required String userId,
    required String name,
  }) async {
    await _users.doc(userId).set({'name': name}, SetOptions(merge: true));
    final current = _auth.currentUser;
    if (current != null && current.uid == userId) {
      await current.updateDisplayName(name);
    }
  }

  @override
  Future<void> saveFcmToken(String userId, String token) {
    return _users.doc(userId).set(
      {
        'fcmTokens': FieldValue.arrayUnion([token]),
      },
      SetOptions(merge: true),
    );
  }
}
