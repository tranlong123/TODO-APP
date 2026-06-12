import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:team_task/domain/task/entities/task.dart';
import 'package:team_task/domain/task/entities/task_status.dart';

class TaskModel {
  final String id;
  final String title;
  final String description;
  final String projectId;
  final String? assigneeId;
  final TaskStatus status;
  final DateTime? startDate;
  final DateTime? dueDate;
  final DateTime? createdAt;

  const TaskModel({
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

  factory TaskModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const {};
    return TaskModel(
      id: doc.id,
      title: (data['title'] ?? '') as String,
      description: (data['description'] ?? '') as String,
      projectId: (data['projectId'] ?? '') as String,
      assigneeId: data['assigneeId'] as String?,
      status: TaskStatus.fromName(data['status'] as String?),
      startDate: (data['startDate'] as Timestamp?)?.toDate(),
      dueDate: (data['dueDate'] as Timestamp?)?.toDate(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toCreateMap() => {
        'title': title,
        'description': description,
        'projectId': projectId,
        'assigneeId': assigneeId,
        'status': status.name,
        'startDate': startDate != null ? Timestamp.fromDate(startDate!) : null,
        'dueDate': dueDate != null ? Timestamp.fromDate(dueDate!) : null,
        'createdAt': FieldValue.serverTimestamp(),
      };

  TaskEntity toEntity() => TaskEntity(
        id: id,
        title: title,
        description: description,
        projectId: projectId,
        assigneeId: assigneeId,
        status: status,
        startDate: startDate,
        dueDate: dueDate,
        createdAt: createdAt,
      );
}
