import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:team_task/domain/project/entities/project.dart';
import 'package:team_task/domain/project/usecases/create_project.dart';
import 'package:team_task/domain/project/usecases/watch_projects.dart';
import 'package:team_task/service_locator.dart';

part 'project_list_state.dart';

class ProjectListCubit extends Cubit<ProjectListState> {
  StreamSubscription<List<ProjectEntity>>? _sub;

  ProjectListCubit() : super(const ProjectListState());

  void start(String uid) {
    emit(state.copyWith(isLoading: true));
    _sub?.cancel();
    _sub = sl<WatchProjectsUseCase>().call(uid).listen(
      (projects) => emit(state.copyWith(items: projects, isLoading: false, error: null)),
      onError: (e) =>
          emit(state.copyWith(isLoading: false, error: e.toString())),
    );
  }

  Future<String?> createProject({required String name, required String ownerId}) async {
    final result = await sl<CreateProjectUseCase>().call(
      params: CreateProjectParams(name: name, ownerId: ownerId),
    );
    return result.fold((f) => f.message, (_) => null);
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
