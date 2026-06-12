part of 'auth_state_cubit.dart';

abstract class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

/// Chưa biết trạng thái (đang khởi tạo / splash).
class AuthInitial extends AuthState {
  const AuthInitial();
}

class Authenticated extends AuthState {
  final AppUserEntity user;
  const Authenticated(this.user);

  @override
  List<Object?> get props => [user];
}

class Unauthenticated extends AuthState {
  const Unauthenticated();
}
