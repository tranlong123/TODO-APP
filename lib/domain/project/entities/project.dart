import 'package:equatable/equatable.dart';

class ProjectEntity extends Equatable {
  final String id;
  final String name;
  final String ownerId;
  final List<String> members;
  final DateTime? createdAt;

  const ProjectEntity({
    required this.id,
    required this.name,
    required this.ownerId,
    this.members = const [],
    this.createdAt,
  });

  bool isOwner(String uid) => ownerId == uid;

  @override
  List<Object?> get props => [id, name, ownerId, members, createdAt];
}
