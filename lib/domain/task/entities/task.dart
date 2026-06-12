import 'package:equatable/equatable.dart';
import 'package:team_task/domain/task/entities/task_status.dart';

class TaskEntity extends Equatable {
  final String id;
  final String title;
  final String description;
  final String projectId;
  final String? assigneeId;
  final TaskStatus status;
  final DateTime? startDate;
  final DateTime? dueDate;
  final DateTime? createdAt;

  const TaskEntity({
    required this.id,
    required this.title,
    this.description = '',
    required this.projectId,
    this.assigneeId,
    this.status = TaskStatus.todo,
    this.startDate,
    this.dueDate,
    this.createdAt,
  });

  /// Quá hạn: có due date, đã qua, và chưa hoàn thành.
  bool get isOverdue =>
      dueDate != null &&
      status != TaskStatus.done &&
      dueDate!.isBefore(DateTime.now());

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        projectId,
        assigneeId,
        status,
        startDate,
        dueDate,
        createdAt,
      ];
}
