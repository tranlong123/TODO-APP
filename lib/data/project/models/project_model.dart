import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:team_task/domain/project/entities/project.dart';

class ProjectModel {
  final String id;
  final String name;
  final String ownerId;
  final List<String> members;
  final DateTime? createdAt;

  const ProjectModel({
    required this.id,
    required this.name,
    required this.ownerId,
    this.members = const [],
    this.createdAt,
  });

  factory ProjectModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const {};
    return ProjectModel(
      id: doc.id,
      name: (data['name'] ?? '') as String,
      ownerId: (data['ownerId'] ?? '') as String,
      members: List<String>.from(data['members'] ?? const []),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toCreateMap() => {
        'name': name,
        'ownerId': ownerId,
        'members': members,
        'createdAt': FieldValue.serverTimestamp(),
      };

  ProjectEntity toEntity() => ProjectEntity(
        id: id,
        name: name,
        ownerId: ownerId,
        members: members,
        createdAt: createdAt,
      );
}
