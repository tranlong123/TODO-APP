part of 'auth_form_cubit.dart';

enum AuthFormStatus { idle, submitting, success, error }

class AuthFormState extends Equatable {
  final AuthFormStatus status;
  final String? error;

  const AuthFormState({this.status = AuthFormStatus.idle, this.error});

  bool get isSubmitting => status == AuthFormStatus.submitting;

  AuthFormState copyWith({AuthFormStatus? status, String? error}) {
    return AuthFormState(
      status: status ?? this.status,
      error: error,
    );
  }

  @override
  List<Object?> get props => [status, error];
}
