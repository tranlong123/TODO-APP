import 'package:equatable/equatable.dart';

/// Base class cho mọi lỗi nghiệp vụ. UI chỉ nhận [message].
abstract class Failure extends Equatable {
  final String message;
  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

class ServerFailure extends Failure {
  final String? code;
  const ServerFailure(super.message, {this.code});

  @override
  List<Object?> get props => [message, code];
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Không có kết nối mạng']);
}

class AuthFailure extends Failure {
  final String? code;
  const AuthFailure(super.message, {this.code});

  @override
  List<Object?> get props => [message, code];
}

class PermissionFailure extends Failure {
  const PermissionFailure([super.message = 'Bạn không có quyền thực hiện']);
}

class UnexpectedFailure extends Failure {
  const UnexpectedFailure([super.message = 'Đã có lỗi xảy ra']);
}
