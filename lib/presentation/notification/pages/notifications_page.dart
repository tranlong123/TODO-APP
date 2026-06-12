import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:team_task/common/blocs/auth/auth_state_cubit.dart';
import 'package:team_task/common/routes/routes_name.dart';
import 'package:team_task/core/theme/app_colors.dart';
import 'package:team_task/domain/notification/entities/app_notification.dart';
import 'package:team_task/presentation/notification/cubit/notification_cubit.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthStateCubit>().state;
    final uid = authState is Authenticated ? authState.user.id : '';
    return BlocProvider(
      create: (_) => NotificationCubit()..start(uid),
      child: const _NotificationsView(),
    );
  }
}

class _NotificationsView extends StatelessWidget {
  const _NotificationsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thông báo'),
        actions: [
          TextButton(
            onPressed: () => context.read<NotificationCubit>().markAllRead(),
            child: const Text('Đọc tất cả'),
          ),
        ],
      ),
      body: BlocBuilder<NotificationCubit, NotificationState>(
        builder: (context, state) {
          if (state.items.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.notifications_none,
                      size: 72, color: AppColors.textSecondary),
                  SizedBox(height: 12),
                  Text('Chưa có thông báo',
                      style: TextStyle(color: AppColors.textSecondary)),
                ],
              ),
            );
          }
          return ListView.separated(
            itemCount: state.items.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) =>
                _NotificationTile(notification: state.items[i]),
          );
        },
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final AppNotificationEntity notification;
  const _NotificationTile({required this.notification});

  @override
  Widget build(BuildContext context) {
    final time = notification.createdAt != null
        ? DateFormat('dd/MM/yyyy HH:mm').format(notification.createdAt!)
        : '';
    return Container(
      color: notification.read
          ? null
          : AppColors.primary.withValues(alpha: 0.06),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.primary.withValues(alpha: 0.12),
          child: const Icon(Icons.assignment_ind_outlined,
              color: AppColors.primary),
        ),
        title: Text(notification.title,
            style: TextStyle(
                fontWeight:
                    notification.read ? FontWeight.normal : FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(notification.body),
            const SizedBox(height: 2),
            Text(time,
                style: const TextStyle(
                    fontSize: 11, color: AppColors.textSecondary)),
          ],
        ),
        trailing: notification.read
            ? null
            : Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                    color: AppColors.primary, shape: BoxShape.circle),
              ),
        onTap: () {
          context.read<NotificationCubit>().markRead(notification.id);
          if (notification.taskId != null) {
            context.push(RoutesPath.taskOf(notification.taskId!));
          }
        },
      ),
    );
  }
}
