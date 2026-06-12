import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:team_task/domain/user/usecases/update_profile.dart';
import 'package:team_task/service_locator.dart';

part 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit() : super(const ProfileState());

  Future<void> updateName({required String userId, required String name}) async {
    emit(state.copyWith(status: ProfileStatus.submitting, error: null));
    final result = await sl<UpdateProfileUseCase>().call(
      params: UpdateProfileParams(userId: userId, name: name),
    );
    result.fold(
      (f) => emit(state.copyWith(status: ProfileStatus.error, error: f.message)),
      (_) => emit(state.copyWith(status: ProfileStatus.success)),
    );
  }
}
