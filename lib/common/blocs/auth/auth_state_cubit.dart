import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:team_task/domain/auth/entities/app_user.dart';
import 'package:team_task/domain/auth/repositories/i_auth_repository.dart';
import 'package:team_task/service_locator.dart';

part 'auth_state.dart';

/// Cubit global theo dõi trạng thái đăng nhập toàn app.
/// Lắng nghe stream từ Firebase Auth để tự cập nhật khi login/logout.
class AuthStateCubit extends Cubit<AuthState> {
  StreamSubscription<AppUserEntity?>? _sub;

  AuthStateCubit() : super(const AuthInitial());

  void start() {
    _sub?.cancel();
    _sub = sl<IAuthRepository>().authStateChanges().listen((user) {
      if (user == null) {
        emit(const Unauthenticated());
      } else {
        emit(Authenticated(user));
      }
    });
  }

  /// Tải lại thông tin user hiện tại (vd sau khi sửa hồ sơ).
  Future<void> refresh() async {
    final result = await sl<IAuthRepository>().currentUser();
    result.fold((_) {}, (user) => emit(Authenticated(user)));
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
