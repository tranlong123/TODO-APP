import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:team_task/core/theme/app_colors.dart';
import 'package:team_task/domain/auth/entities/app_user.dart';
import 'package:team_task/presentation/project/cubit/project_board_cubit.dart';

/// Bottom sheet xem thành viên hiện tại + thêm thành viên vào project.
/// Cubit do trang gọi cung cấp qua BlocProvider.value.
class MembersSheet extends StatelessWidget {
  const MembersSheet({super.key});

  Future<void> _add(BuildContext context, AppUserEntity user) async {
    final messenger = ScaffoldMessenger.of(context);
    final error = await context.read<ProjectBoardCubit>().addMember(user.id);
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
    } else {
      messenger.showSnackBar(
        SnackBar(content: Text('Đã thêm ${user.name.isEmpty ? user.email : user.name}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return BlocBuilder<ProjectBoardCubit, ProjectBoardState>(
          builder: (context, state) {
            final members = state.memberUsers;
            final candidates = state.nonMembers;
            return ListView(
              controller: scrollController,
              padding: const EdgeInsets.all(20),
              children: [
                Row(
                  children: [
                    const Icon(Icons.groups_rounded, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Text(
                      'Thành viên (${members.length})',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...members.map((u) => _UserTile(user: u, isMember: true)),
                const Divider(height: 32),
                const Text('Thêm thành viên',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                if (candidates.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Text('Tất cả người dùng đã ở trong project',
                        style: TextStyle(color: AppColors.textSecondary)),
                  )
                else
                  ...candidates.map((u) => _UserTile(
                        user: u,
                        isMember: false,
                        onAdd: () => _add(context, u),
                      )),
              ],
            );
          },
        );
      },
    );
  }
}

class _UserTile extends StatelessWidget {
  final AppUserEntity user;
  final bool isMember;
  final VoidCallback? onAdd;

  const _UserTile({required this.user, required this.isMember, this.onAdd});

  @override
  Widget build(BuildContext context) {
    final name = user.name.isEmpty ? user.email : user.name;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: AppColors.primary.withValues(alpha: 0.12),
        child: Text(name.characters.first.toUpperCase(),
            style: const TextStyle(color: AppColors.primary)),
      ),
      title: Text(name),
      subtitle: Text(user.email),
      trailing: isMember
          ? const Icon(Icons.check_circle, color: AppColors.statusDone)
          : TextButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Thêm'),
            ),
    );
  }
}
