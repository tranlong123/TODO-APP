import 'package:firebase_auth/firebase_auth.dart';
import 'package:team_task/core/error/failures.dart';

/// Map exception của Firebase sang [Failure] tập trung.
Failure mapFirebaseError(Object e) {
  if (e is FirebaseAuthException) {
    return AuthFailure(_authMessage(e.code), code: e.code);
  }
  if (e is FirebaseException) {
    switch (e.code) {
      case 'permission-denied':
        return const PermissionFailure();
      case 'unavailable':
      case 'network-request-failed':
        return const NetworkFailure();
      default:
        return ServerFailure(e.message ?? 'Lỗi máy chủ', code: e.code);
    }
  }
  return UnexpectedFailure(e.toString());
}

String _authMessage(String code) {
  switch (code) {
    case 'invalid-email':
      return 'Email không hợp lệ';
    case 'user-disabled':
      return 'Tài khoản đã bị khoá';
    case 'user-not-found':
    case 'wrong-password':
    case 'invalid-credential':
      return 'Email hoặc mật khẩu không đúng';
    case 'email-already-in-use':
      return 'Email đã được sử dụng';
    case 'weak-password':
      return 'Mật khẩu quá yếu (tối thiểu 6 ký tự)';
    case 'too-many-requests':
      return 'Thử lại quá nhiều lần, vui lòng đợi';
    case 'network-request-failed':
      return 'Không có kết nối mạng';
    default:
      return 'Lỗi xác thực ($code)';
  }
}
