import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:team_task/common/blocs/auth/auth_state_cubit.dart';
import 'package:team_task/core/theme/app_colors.dart';
import 'package:team_task/core/usecase/usecase.dart';
import 'package:team_task/domain/auth/entities/app_user.dart';
import 'package:team_task/domain/auth/usecases/sign_out.dart';
import 'package:team_task/presentation/profile/cubit/profile_cubit.dart';
import 'package:team_task/service_locator.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProfileCubit(),
      child: const _ProfileView(),
    );
  }
}

class _ProfileView extends StatefulWidget {
  const _ProfileView();

  @override
  State<_ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<_ProfileView> {
  final _nameCtrl = TextEditingController();
  bool _initialized = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  void _save(AppUserEntity user) {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Tên không được để trống')));
      return;
    }
    context.read<ProfileCubit>().updateName(userId: user.id, name: name);
  }

  Future<void> _signOut() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Đăng xuất'),
        content: const Text('Bạn chắc chắn muốn đăng xuất?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Huỷ')),
          ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Đăng xuất')),
        ],
      ),
    );
    if (confirm == true) {
      await sl<SignOutUseCase>().call(params: const NoParams());
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthStateCubit>().state;
    if (authState is! Authenticated) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final user = authState.user;
    if (!_initialized) {
      _nameCtrl.text = user.name;
      _initialized = true;
    }
    final displayName = user.name.isEmpty ? user.email : user.name;

    return Scaffold(
      appBar: AppBar(title: const Text('Hồ sơ')),
      body: BlocListener<ProfileCubit, ProfileState>(
        listenWhen: (p, c) => p.status != c.status,
        listener: (context, state) {
          if (state.status == ProfileStatus.success) {
            context.read<AuthStateCubit>().refresh();
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Đã cập nhật hồ sơ')));
          } else if (state.status == ProfileStatus.error) {
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.error ?? 'Lỗi cập nhật')));
          }
        },
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: CircleAvatar(
                radius: 44,
                backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                child: Text(
                  displayName.characters.first.toUpperCase(),
                  style: const TextStyle(
                      fontSize: 36,
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text('Tên hiển thị',
                style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.person_outline),
                hintText: 'Nhập tên của bạn',
              ),
            ),
            const SizedBox(height: 16),
            _ReadOnlyField(
              label: 'Email',
              value: user.email,
              icon: Icons.email_outlined,
            ),
            const SizedBox(height: 16),
            _ReadOnlyField(
              label: 'Vai trò',
              value: user.role == 'admin' ? 'Quản trị' : 'Thành viên',
              icon: Icons.badge_outlined,
            ),
            const SizedBox(height: 28),
            BlocBuilder<ProfileCubit, ProfileState>(
              builder: (context, state) {
                return ElevatedButton.icon(
                  onPressed: state.isSubmitting ? null : () => _save(user),
                  icon: state.isSubmitting
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: AppColors.white),
                        )
                      : const Icon(Icons.save_outlined),
                  label: const Text('Lưu thay đổi'),
                );
              },
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _signOut,
              icon: const Icon(Icons.logout, color: AppColors.error),
              label: const Text('Đăng xuất',
                  style: TextStyle(color: AppColors.error)),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                side: const BorderSide(color: AppColors.error),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReadOnlyField extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _ReadOnlyField({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Icon(icon, size: 20, color: AppColors.textSecondary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(value,
                    style: const TextStyle(color: AppColors.textPrimary)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
