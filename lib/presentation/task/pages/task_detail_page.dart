import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:team_task/common/blocs/auth/auth_state_cubit.dart';
import 'package:team_task/core/theme/app_colors.dart';
import 'package:team_task/domain/comment/entities/comment.dart';
import 'package:team_task/domain/task/entities/task.dart';
import 'package:team_task/domain/task/entities/task_status.dart';
import 'package:team_task/presentation/task/cubit/task_detail_cubit.dart';

class TaskDetailPage extends StatelessWidget {
  final String taskId;
  const TaskDetailPage({super.key, required this.taskId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TaskDetailCubit(taskId)..start(),
      child: const _TaskDetailView(),
    );
  }
}

class _TaskDetailView extends StatefulWidget {
  const _TaskDetailView();

  @override
  State<_TaskDetailView> createState() => _TaskDetailViewState();
}

class _TaskDetailViewState extends State<_TaskDetailView> {
  final _commentCtrl = TextEditingController();
  XFile? _pickedImage;

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final img = await picker.pickImage(
        source: ImageSource.gallery, maxWidth: 1600, imageQuality: 80);
    if (img != null) setState(() => _pickedImage = img);
  }

  Future<void> _editDates(BuildContext context, TaskEntity task) async {
    final cubit = context.read<TaskDetailCubit>();
    DateTime? start = task.startDate;
    DateTime? due = task.dueDate;
    final now = DateTime.now();

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheet) {
            Future<void> pick(bool isStart) async {
              final picked = await showDatePicker(
                context: ctx,
                initialDate: (isStart ? start : due) ?? start ?? now,
                firstDate: DateTime(now.year - 1),
                lastDate: DateTime(now.year + 5),
              );
              if (picked != null) {
                setSheet(() => isStart ? start = picked : due = picked);
              }
            }

            String fmt(DateTime? d) =>
                d != null ? DateFormat('dd/MM/yyyy').format(d) : 'Chưa đặt';

            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Thời gian công việc',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.play_arrow_outlined),
                    title: const Text('Ngày bắt đầu'),
                    subtitle: Text(fmt(start)),
                    trailing: start != null
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () => setSheet(() => start = null),
                          )
                        : null,
                    onTap: () => pick(true),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.flag_outlined),
                    title: const Text('Hạn chót'),
                    subtitle: Text(fmt(due)),
                    trailing: due != null
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () => setSheet(() => due = null),
                          )
                        : null,
                    onTap: () => pick(false),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      if (start != null && due != null && due!.isBefore(start!)) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          const SnackBar(
                              content: Text('Hạn chót phải sau ngày bắt đầu')),
                        );
                        return;
                      }
                      Navigator.pop(ctx, true);
                    },
                    child: const Text('Lưu'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    if (saved == true) {
      await cubit.updateDates(startDate: start, dueDate: due);
    }
  }

  Future<void> _send() async {
    final content = _commentCtrl.text.trim();
    if (content.isEmpty && _pickedImage == null) return;

    final auth = context.read<AuthStateCubit>().state;
    if (auth is! Authenticated) return;

    final error = await context.read<TaskDetailCubit>().addComment(
          userId: auth.user.id,
          content: content,
          imagePath: _pickedImage?.path,
        );
    if (!mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    _commentCtrl.clear();
    setState(() => _pickedImage = null);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chi tiết công việc')),
      body: BlocBuilder<TaskDetailCubit, TaskDetailState>(
        builder: (context, state) {
          if (state.isLoading && state.task == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.task == null) {
            return const Center(child: Text('Task không tồn tại hoặc đã bị xoá'));
          }
          final task = state.task!;
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(task.title,
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _StatusChip(
                          status: task.status,
                          onChange: (s) =>
                              context.read<TaskDetailCubit>().updateStatus(s),
                        ),
                        const SizedBox(width: 12),
                        const Icon(Icons.person_outline,
                            size: 16, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Text(state.nameOf(task.assigneeId),
                            style: const TextStyle(
                                color: AppColors.textSecondary)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _DatesSection(
                      task: task,
                      onEdit: () => _editDates(context, task),
                    ),
                    if (task.description.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(task.description,
                          style: const TextStyle(height: 1.4)),
                    ],
                    const Divider(height: 32),
                    const Text('Bình luận',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    if (state.comments.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Center(
                          child: Text('Chưa có bình luận',
                              style: TextStyle(color: AppColors.textSecondary)),
                        ),
                      ),
                    ...state.comments.map((c) => _CommentItem(
                          comment: c,
                          authorName: state.nameOf(c.userId),
                        )),
                  ],
                ),
              ),
              _CommentInputBar(
                controller: _commentCtrl,
                pickedImage: _pickedImage,
                isSending: state.isSending,
                onPickImage: _pickImage,
                onRemoveImage: () => setState(() => _pickedImage = null),
                onSend: _send,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final TaskStatus status;
  final ValueChanged<TaskStatus> onChange;
  const _StatusChip({required this.status, required this.onChange});

  Color get _color {
    switch (status) {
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
    return PopupMenuButton<TaskStatus>(
      onSelected: onChange,
      itemBuilder: (_) => TaskStatus.values
          .map((s) => PopupMenuItem(value: s, child: Text(s.label)))
          .toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: _color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(status.label,
                style: TextStyle(color: _color, fontWeight: FontWeight.w600)),
            Icon(Icons.arrow_drop_down, color: _color, size: 18),
          ],
        ),
      ),
    );
  }
}

class _DatesSection extends StatelessWidget {
  final TaskEntity task;
  final VoidCallback onEdit;
  const _DatesSection({required this.task, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('dd/MM/yyyy');
    final start = task.startDate != null ? fmt.format(task.startDate!) : '—';
    final due = task.dueDate != null ? fmt.format(task.dueDate!) : '—';
    final overdue = task.isOverdue;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.play_arrow_outlined,
                        size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: 6),
                    Text('Bắt đầu: $start',
                        style: const TextStyle(color: AppColors.textPrimary)),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Icons.flag_outlined,
                        size: 16,
                        color:
                            overdue ? AppColors.error : AppColors.textSecondary),
                    const SizedBox(width: 6),
                    Text('Hạn chót: $due',
                        style: TextStyle(
                          color: overdue ? AppColors.error : AppColors.textPrimary,
                          fontWeight:
                              overdue ? FontWeight.w600 : FontWeight.normal,
                        )),
                    if (overdue) ...[
                      const SizedBox(width: 6),
                      const Text('• Quá hạn',
                          style: TextStyle(
                              color: AppColors.error,
                              fontWeight: FontWeight.w600,
                              fontSize: 12)),
                    ],
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Sửa thời gian',
            icon: const Icon(Icons.edit_calendar_outlined),
            onPressed: onEdit,
          ),
        ],
      ),
    );
  }
}

class _CommentItem extends StatelessWidget {
  final CommentEntity comment;
  final String authorName;
  const _CommentItem({required this.comment, required this.authorName});

  @override
  Widget build(BuildContext context) {
    final time = comment.createdAt != null
        ? DateFormat('dd/MM HH:mm').format(comment.createdAt!)
        : '';
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.primary.withValues(alpha: 0.12),
            child: Text(
              authorName.characters.first.toUpperCase(),
              style: const TextStyle(color: AppColors.primary, fontSize: 13),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(authorName,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(width: 8),
                    Text(time,
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 11)),
                  ],
                ),
                if (comment.content.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(comment.content),
                ],
                if (comment.attachmentUrl != null) ...[
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      comment.attachmentUrl!,
                      height: 160,
                      fit: BoxFit.cover,
                      loadingBuilder: (c, child, p) => p == null
                          ? child
                          : Container(
                              height: 160,
                              alignment: Alignment.center,
                              child: const CircularProgressIndicator(),
                            ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CommentInputBar extends StatelessWidget {
  final TextEditingController controller;
  final XFile? pickedImage;
  final bool isSending;
  final VoidCallback onPickImage;
  final VoidCallback onRemoveImage;
  final VoidCallback onSend;

  const _CommentInputBar({
    required this.controller,
    required this.pickedImage,
    required this.isSending,
    required this.onPickImage,
    required this.onRemoveImage,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (pickedImage != null)
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(left: 8, bottom: 6),
                  child: Chip(
                    avatar: const Icon(Icons.image, size: 18),
                    label: const Text('Đã chọn ảnh'),
                    onDeleted: onRemoveImage,
                  ),
                ),
              ),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.image_outlined),
                  onPressed: isSending ? null : onPickImage,
                ),
                Expanded(
                  child: TextField(
                    controller: controller,
                    minLines: 1,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      hintText: 'Viết bình luận...',
                      border: InputBorder.none,
                    ),
                  ),
                ),
                isSending
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : IconButton(
                        icon: const Icon(Icons.send, color: AppColors.primary),
                        onPressed: onSend,
                      ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
