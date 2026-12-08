import 'task.dart';

List<Task> selectTasks(
  Iterable<Task> tasks, {
  String query = '',
  bool sortByPriority = false,
  TaskFilter filter = TaskFilter.all,
}) {
  final search = query.trim().toLowerCase();
  final selected = tasks.where((task) {
    final matchesStatus = switch (filter) {
      TaskFilter.all => true,
      TaskFilter.active => !task.isCompleted,
      TaskFilter.completed => task.isCompleted,
    };
    if (!matchesStatus) return false;
    return task.title.toLowerCase().contains(search) ||
        task.category.toLowerCase().contains(search);
  });
  if (!sortByPriority) return List.unmodifiable(selected);

  // Sorting stays stable for tasks of equal rank, including legacy priorities.
  return List.unmodifiable([
    for (final priority in const ['High', 'Medium', 'Low'])
      ...selected.where(
        (task) =>
            priority == 'Low'
                ? task.priority != 'High' && task.priority != 'Medium'
                : task.priority == priority,
      ),
  ]);
}

class TaskSummary {
  TaskSummary._(this.byCategory, this.completed, this.remaining);

  factory TaskSummary.fromTasks(Iterable<Task> tasks) {
    final counts = <String, int>{};
    var completed = 0;
    var remaining = 0;
    for (final task in tasks) {
      counts.update(task.category, (value) => value + 1, ifAbsent: () => 1);
      if (task.isCompleted) {
        completed++;
      } else {
        remaining++;
      }
    }
    return TaskSummary._(Map.unmodifiable(counts), completed, remaining);
  }

  final Map<String, int> byCategory;
  final int completed;
  final int remaining;
  int get total => completed + remaining;
}
