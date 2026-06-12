part of 'project_list_cubit.dart';

class ProjectListState extends Equatable {
  final List<ProjectEntity> items;
  final bool isLoading;
  final String? error;

  const ProjectListState({
    this.items = const [],
    this.isLoading = false,
    this.error,
  });

  bool get isEmpty => items.isEmpty && !isLoading;

  ProjectListState copyWith({
    List<ProjectEntity>? items,
    bool? isLoading,
    String? error,
  }) {
    return ProjectListState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  @override
  List<Object?> get props => [items, isLoading, error];
}
