import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:team_task/data/project/models/project_model.dart';

abstract class ProjectFirebaseSource {
  Stream<List<ProjectModel>> watchProjects(String uid);
  Stream<ProjectModel?> watchProject(String projectId);
  Future<ProjectModel> createProject({required String name, required String ownerId});
  Future<void> addMember({required String projectId, required String userId});
  Future<void> deleteProject(String projectId);
}

class ProjectFirebaseSourceImpl implements ProjectFirebaseSource {
  final FirebaseFirestore _db;
  ProjectFirebaseSourceImpl({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _projects =>
      _db.collection('projects');

  @override
  Stream<List<ProjectModel>> watchProjects(String uid) {
    return _projects
        .where('members', arrayContains: uid)
        .snapshots()
        .map((snap) => snap.docs.map(ProjectModel.fromDoc).toList()
          ..sort((a, b) =>
              (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0))));
  }

  @override
  Stream<ProjectModel?> watchProject(String projectId) {
    return _projects.doc(projectId).snapshots().map(
          (doc) => doc.exists ? ProjectModel.fromDoc(doc) : null,
        );
  }

  @override
  Future<ProjectModel> createProject({
    required String name,
    required String ownerId,
  }) async {
    final model = ProjectModel(
      id: '',
      name: name,
      ownerId: ownerId,
      members: [ownerId],
    );
    final ref = await _projects.add(model.toCreateMap());
    final doc = await ref.get();
    return ProjectModel.fromDoc(doc);
  }

  @override
  Future<void> addMember({
    required String projectId,
    required String userId,
  }) {
    return _projects.doc(projectId).update({
      'members': FieldValue.arrayUnion([userId]),
    });
  }

  @override
  Future<void> deleteProject(String projectId) {
    return _projects.doc(projectId).delete();
  }
}
