import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/task.dart';
import '../domain/task_repository.dart';
import 'task_document.dart';

class FirestoreTaskRepository implements TaskRepository {
  FirestoreTaskRepository(FirebaseFirestore database)
    : _tasks = database.collection('tasks');

  final CollectionReference<Map<String, dynamic>> _tasks;

  @override
  Stream<List<Task>> watchTasks() => _tasks.snapshots().map(
    (snapshot) => List.unmodifiable(
      snapshot.docs.map(
        (document) => decodeTaskDocument(document.id, document.data()),
      ),
    ),
  );

  @override
  Future<void> create(TaskDraft draft) async {
    await _tasks.add(encodeTaskDraft(draft));
  }

  @override
  Future<void> updateDetails(String id, TaskDraft draft) =>
      _tasks.doc(id).update(encodeTaskDetails(draft));

  @override
  Future<void> setCompleted(String id, bool completed) =>
      _tasks.doc(id).update({'isCompleted': completed});

  @override
  Future<void> delete(String id) => _tasks.doc(id).delete();
}
