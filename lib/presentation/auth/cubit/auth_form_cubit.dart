import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:team_task/domain/auth/usecases/sign_in.dart';
import 'package:team_task/domain/auth/usecases/sign_up.dart';
import 'package:team_task/service_locator.dart';

part 'auth_form_state.dart';

/// Cubit cục bộ cho màn đăng nhập/đăng ký. Chỉ lo loading + lỗi;
/// khi thành công, AuthStateCubit (stream) sẽ tự điều hướng.
class AuthFormCubit extends Cubit<AuthFormState> {
  AuthFormCubit() : super(const AuthFormState());

  Future<void> signIn({required String email, required String password}) async {
    emit(state.copyWith(status: AuthFormStatus.submitting, error: null));
    final result = await sl<SignInUseCase>().call(
      params: SignInParams(email: email, password: password),
    );
    result.fold(
      (f) => emit(state.copyWith(status: AuthFormStatus.error, error: f.message)),
      (_) => emit(state.copyWith(status: AuthFormStatus.success)),
    );
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    emit(state.copyWith(status: AuthFormStatus.submitting, error: null));
    final result = await sl<SignUpUseCase>().call(
      params: SignUpParams(name: name, email: email, password: password),
    );
    result.fold(
      (f) => emit(state.copyWith(status: AuthFormStatus.error, error: f.message)),
      (_) => emit(state.copyWith(status: AuthFormStatus.success)),
    );
  }
}
