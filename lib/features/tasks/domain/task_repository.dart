import 'task.dart';

abstract interface class TaskRepository {
  Stream<List<Task>> watchTasks();
  Future<void> create(TaskDraft draft);
  Future<void> updateDetails(String id, TaskDraft draft);
  Future<void> setCompleted(String id, bool completed);
  Future<void> delete(String id);
}
