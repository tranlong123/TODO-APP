import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:team_task/core/theme/app_colors.dart';
import 'package:team_task/domain/task/entities/task.dart';
import 'package:team_task/domain/task/entities/task_status.dart';

class TaskCard extends StatelessWidget {
  final TaskEntity task;
  final String assigneeName;
  final VoidCallback onTap;
  final ValueChanged<TaskStatus> onChangeStatus;
  final VoidCallback onAssign;

  const TaskCard({
    super.key,
    required this.task,
    required this.assigneeName,
    required this.onTap,
    required this.onChangeStatus,
    required this.onAssign,
  });

  static String _dateRangeText(TaskEntity task) {
    final fmt = DateFormat('dd/MM');
    final start = task.startDate != null ? fmt.format(task.startDate!) : null;
    final due = task.dueDate != null ? fmt.format(task.dueDate!) : null;
    if (start != null && due != null) return '$start → $due';
    if (due != null) return 'Hạn: $due';
    return 'Bắt đầu: $start';
  }

  Color get _statusColor {
    switch (task.status) {
      case TaskStatus.todo:
        return AppColors.statusTodo;
      case TaskStatus.inProgress:
        return AppColors.statusInProgress;
      case TaskStatus.done:
        return AppColors.statusDone;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      task.title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 15),
                    ),
                  ),
                  PopupMenuButton<TaskStatus>(
                    tooltip: 'Đổi trạng thái',
                    onSelected: onChangeStatus,
                    itemBuilder: (_) => TaskStatus.values
                        .map((s) =>
                            PopupMenuItem(value: s, child: Text(s.label)))
                        .toList(),
                    child: Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _statusColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        task.status.label,
                        style: TextStyle(
                            color: _statusColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
              if (task.description.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  task.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 13),
                ),
              ],
              if (task.startDate != null || task.dueDate != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.event_outlined,
                        size: 14,
                        color: task.isOverdue
                            ? AppColors.error
                            : AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      _dateRangeText(task),
                      style: TextStyle(
                        fontSize: 12,
                        color: task.isOverdue
                            ? AppColors.error
                            : AppColors.textSecondary,
                        fontWeight:
                            task.isOverdue ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                    if (task.isOverdue) ...[
                      const SizedBox(width: 4),
                      const Text('• Quá hạn',
                          style: TextStyle(
                              fontSize: 12,
                              color: AppColors.error,
                              fontWeight: FontWeight.w600)),
                    ],
                  ],
                ),
              ],
              const SizedBox(height: 10),
              InkWell(
                onTap: onAssign,
                borderRadius: BorderRadius.circular(20),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.person_outline,
                        size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Text(assigneeName,
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 13)),
                    const Icon(Icons.arrow_drop_down,
                        size: 18, color: AppColors.textSecondary),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
