import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:team_task/data/auth/models/app_user_model.dart';

abstract class AuthFirebaseSource {
  Stream<AppUserModel?> authStateChanges();
  Future<AppUserModel> signIn({required String email, required String password});
  Future<AppUserModel> signUp({
    required String name,
    required String email,
    required String password,
  });
  Future<void> signOut();
  Future<AppUserModel?> currentUser();
}

class AuthFirebaseSourceImpl implements AuthFirebaseSource {
  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  AuthFirebaseSourceImpl({FirebaseAuth? auth, FirebaseFirestore? db})
      : _auth = auth ?? FirebaseAuth.instance,
        _db = db ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _users => _db.collection('users');

  @override
  Stream<AppUserModel?> authStateChanges() {
    return _auth.authStateChanges().asyncMap((user) async {
      if (user == null) return null;
      return _fetchOrFallback(user);
    });
  }

  @override
  Future<AppUserModel> signIn({
    required String email,
    required String password,
  }) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    return _fetchOrFallback(cred.user!);
  }

  @override
  Future<AppUserModel> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = cred.user!;
    await user.updateDisplayName(name);

    final model = AppUserModel(
      id: user.uid,
      name: name,
      email: email.trim(),
      role: 'member',
    );
    await _users.doc(user.uid).set(model.toCreateMap());
    return model;
  }

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  Future<AppUserModel?> currentUser() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    return _fetchOrFallback(user);
  }

  /// Lấy doc `users/{uid}`; nếu thiếu (vd đăng ký lỗi giữa chừng) thì
  /// dựng từ thông tin Auth để không chặn đăng nhập.
  Future<AppUserModel> _fetchOrFallback(User user) async {
    final doc = await _users.doc(user.uid).get();
    if (doc.exists) return AppUserModel.fromDoc(doc);
    return AppUserModel(
      id: user.uid,
      name: user.displayName ?? '',
      email: user.email ?? '',
    );
  }
}
