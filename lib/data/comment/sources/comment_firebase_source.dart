import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:team_task/data/comment/models/comment_model.dart';

abstract class CommentFirebaseSource {
  Stream<List<CommentModel>> watchComments(String taskId);
  Future<void> addComment({
    required String taskId,
    required String userId,
    required String content,
    String? imagePath,
  });
}

class CommentFirebaseSourceImpl implements CommentFirebaseSource {
  final FirebaseFirestore _db;
  final FirebaseStorage _storage;

  CommentFirebaseSourceImpl({FirebaseFirestore? db, FirebaseStorage? storage})
      : _db = db ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance;

  CollectionReference<Map<String, dynamic>> get _comments =>
      _db.collection('comments');

  @override
  Stream<List<CommentModel>> watchComments(String taskId) {
    return _comments
        .where('taskId', isEqualTo: taskId)
        .snapshots()
        .map((snap) => snap.docs.map(CommentModel.fromDoc).toList()
          ..sort((a, b) =>
              (a.createdAt ?? DateTime(0)).compareTo(b.createdAt ?? DateTime(0))));
  }

  @override
  Future<void> addComment({
    required String taskId,
    required String userId,
    required String content,
    String? imagePath,
  }) async {
    String? attachmentUrl;
    if (imagePath != null) {
      attachmentUrl = await _uploadImage(taskId, imagePath);
    }
    await _comments.add(CommentModel.createMap(
      taskId: taskId,
      userId: userId,
      content: content,
      attachmentUrl: attachmentUrl,
    ));
  }

  Future<String> _uploadImage(String taskId, String imagePath) async {
    final file = File(imagePath);
    final ext = imagePath.split('.').last;
    final ref = _storage.ref().child(
        'attachments/$taskId/${DateTime.now().microsecondsSinceEpoch}.$ext');
    final task = await ref.putFile(file);
    return task.ref.getDownloadURL();
  }
}
