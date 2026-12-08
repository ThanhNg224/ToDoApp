import 'dart:async';

/// Storage operations used by the task list and add-task dialog.
abstract interface class TaskStore {
  Stream<List<Map<String, dynamic>>> getTasksStream();

  Future<void> addTask(
    String title,
    String category,
    bool isCompleted,
    String priority,
  );

  Future<void> updateTask(String docId, bool isCompleted);
  Future<void> deleteTask(String docId);
}
