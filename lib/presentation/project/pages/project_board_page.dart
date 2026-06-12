import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:team_task/common/blocs/auth/auth_state_cubit.dart';
import 'package:team_task/common/routes/routes_name.dart';
import 'package:team_task/core/theme/app_colors.dart';
import 'package:team_task/domain/auth/entities/app_user.dart';
import 'package:team_task/domain/task/entities/task.dart';
import 'package:team_task/domain/task/entities/task_status.dart';
import 'package:team_task/presentation/project/cubit/project_board_cubit.dart';
import 'package:team_task/presentation/project/widgets/members_sheet.dart';
import 'package:team_task/presentation/project/widgets/task_card.dart';
import 'package:team_task/presentation/task/widgets/create_task_sheet.dart';

class ProjectBoardPage extends StatelessWidget {
  final String projectId;
  const ProjectBoardPage({super.key, required this.projectId});

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthStateCubit>().state;
    final uid = authState is Authenticated ? authState.user.id : '';
    return BlocProvider(
      create: (_) => ProjectBoardCubit(projectId, uid)..start(),
      child: const _BoardView(),
    );
  }
}

class _BoardView extends StatelessWidget {
  const _BoardView();

  void _openMembers(BuildContext context) {
    final cubit = context.read<ProjectBoardCubit>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: const MembersSheet(),
      ),
    );
  }

  Future<void> _openCreate(BuildContext context) async {
    final cubit = context.read<ProjectBoardCubit>();
    final users = cubit.state.users;
    final result = await showModalBottomSheet<CreateTaskResult>(
      context: context,
      isScrollControlled: true,
      builder: (_) => CreateTaskSheet(users: users),
    );
    if (result == null || !context.mounted) return;
    final error = await cubit.createTask(
      title: result.title,
      description: result.description,
      assigneeId: result.assigneeId,
      startDate: result.startDate,
      dueDate: result.dueDate,
    );
    if (error != null && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: TaskStatus.values.length,
      child: Scaffold(
        appBar: AppBar(
          title: BlocBuilder<ProjectBoardCubit, ProjectBoardState>(
            buildWhen: (p, c) => p.project?.name != c.project?.name,
            builder: (context, state) =>
                Text(state.project?.name ?? 'Bảng công việc'),
          ),
          actions: [
            IconButton(
              tooltip: 'Thành viên',
              icon: const Icon(Icons.group_add),
              onPressed: () => _openMembers(context),
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Cần làm'),
              Tab(text: 'Đang làm'),
              Tab(text: 'Hoàn thành'),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _openCreate(context),
          icon: const Icon(Icons.add_task),
          label: const Text('Task'),
        ),
        body: BlocBuilder<ProjectBoardCubit, ProjectBoardState>(
          builder: (context, state) {
            if (state.isLoading && state.tasks.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            return TabBarView(
              children: TaskStatus.values
                  .map((status) => _TaskColumn(status: status, state: state))
                  .toList(),
            );
          },
        ),
      ),
    );
  }
}

class _TaskColumn extends StatelessWidget {
  final TaskStatus status;
  final ProjectBoardState state;
  const _TaskColumn({required this.status, required this.state});

  @override
  Widget build(BuildContext context) {
    final tasks = state.byStatus(status);
    if (tasks.isEmpty) {
      return Center(
        child: Text('Không có task ${status.label.toLowerCase()}',
            style: const TextStyle(color: AppColors.textSecondary)),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: tasks.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final task = tasks[i];
        return TaskCard(
          task: task,
          assigneeName: state.nameOf(task.assigneeId),
          onTap: () => context.push(RoutesPath.taskOf(task.id)),
          onChangeStatus: (s) =>
              context.read<ProjectBoardCubit>().updateStatus(task.id, s),
          onAssign: () => _pickAssignee(context, task, state.users),
        );
      },
    );
  }

  Future<void> _pickAssignee(
    BuildContext context,
    TaskEntity task,
    List<AppUserEntity> users,
  ) async {
    final cubit = context.read<ProjectBoardCubit>();
    final selected = await showModalBottomSheet<String?>(
      context: context,
      builder: (_) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const ListTile(
              title: Text('Giao cho', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            ListTile(
              leading: const Icon(Icons.person_off_outlined),
              title: const Text('Bỏ giao'),
              onTap: () => Navigator.pop(context, '__none__'),
            ),
            ...users.map((u) => ListTile(
                  leading: CircleAvatar(
                    child: Text((u.name.isEmpty ? u.email : u.name)
                        .characters
                        .first
                        .toUpperCase()),
                  ),
                  title: Text(u.name.isEmpty ? u.email : u.name),
                  subtitle: Text(u.email),
                  onTap: () => Navigator.pop(context, u.id),
                )),
          ],
        ),
      ),
    );
    if (selected == null) return;
    await cubit.assign(task.id, selected == '__none__' ? null : selected);
  }
}
