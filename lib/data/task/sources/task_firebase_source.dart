import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:team_task/data/task/models/task_model.dart';
import 'package:team_task/domain/task/entities/task_status.dart';

abstract class TaskFirebaseSource {
  Stream<List<TaskModel>> watchTasks(String projectId);
  Stream<TaskModel?> watchTask(String taskId);
  Future<TaskModel> createTask({
    required String projectId,
    required String title,
    required String description,
    String? assigneeId,
    DateTime? startDate,
    DateTime? dueDate,
  });
  Future<void> updateDates({
    required String taskId,
    DateTime? startDate,
    DateTime? dueDate,
  });
  Future<void> updateStatus({required String taskId, required TaskStatus status});
  Future<void> assignTask({required String taskId, required String? assigneeId});
  Future<void> deleteTask(String taskId);
}

class TaskFirebaseSourceImpl implements TaskFirebaseSource {
  final FirebaseFirestore _db;
  TaskFirebaseSourceImpl({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _tasks => _db.collection('tasks');

  @override
  Stream<List<TaskModel>> watchTasks(String projectId) {
    return _tasks
        .where('projectId', isEqualTo: projectId)
        .snapshots()
        .map((snap) => snap.docs.map(TaskModel.fromDoc).toList()
          ..sort((a, b) =>
              (a.createdAt ?? DateTime(0)).compareTo(b.createdAt ?? DateTime(0))));
  }

  @override
  Stream<TaskModel?> watchTask(String taskId) {
    return _tasks.doc(taskId).snapshots().map(
          (doc) => doc.exists ? TaskModel.fromDoc(doc) : null,
        );
  }

  @override
  Future<TaskModel> createTask({
    required String projectId,
    required String title,
    required String description,
    String? assigneeId,
    DateTime? startDate,
    DateTime? dueDate,
  }) async {
    final model = TaskModel(
      id: '',
      title: title,
      description: description,
      projectId: projectId,
      assigneeId: assigneeId,
      startDate: startDate,
      dueDate: dueDate,
    );
    final ref = await _tasks.add(model.toCreateMap());
    final doc = await ref.get();
    return TaskModel.fromDoc(doc);
  }

  @override
  Future<void> updateDates({
    required String taskId,
    DateTime? startDate,
    DateTime? dueDate,
  }) {
    return _tasks.doc(taskId).update({
      'startDate': startDate != null ? Timestamp.fromDate(startDate) : null,
      'dueDate': dueDate != null ? Timestamp.fromDate(dueDate) : null,
    });
  }

  @override
  Future<void> updateStatus({
    required String taskId,
    required TaskStatus status,
  }) {
    return _tasks.doc(taskId).update({'status': status.name});
  }

  @override
  Future<void> assignTask({
    required String taskId,
    required String? assigneeId,
  }) {
    return _tasks.doc(taskId).update({'assigneeId': assigneeId});
  }

  @override
  Future<void> deleteTask(String taskId) => _tasks.doc(taskId).delete();
}
