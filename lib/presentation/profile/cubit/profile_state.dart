part of 'profile_cubit.dart';

enum ProfileStatus { idle, submitting, success, error }

class ProfileState extends Equatable {
  final ProfileStatus status;
  final String? error;

  const ProfileState({this.status = ProfileStatus.idle, this.error});

  bool get isSubmitting => status == ProfileStatus.submitting;

  ProfileState copyWith({ProfileStatus? status, String? error}) {
    return ProfileState(status: status ?? this.status, error: error);
  }

  @override
  List<Object?> get props => [status, error];
}
