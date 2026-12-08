class Task {
  const Task({
    required this.id,
    required this.title,
    required this.category,
    required this.isCompleted,
    required this.priority,
  });

  final String id;
  final String title;
  final String category;
  final bool isCompleted;
  final String priority;
}

enum TaskFilter { all, active, completed }

class TaskDraft {
  TaskDraft({
    required String title,
    this.category = 'Misc',
    this.priority = 'Low',
  }) : title = title.trim() {
    if (this.title.isEmpty) {
      throw ArgumentError('A task title is required.');
    }
  }

  static const categories = [
    'Chores',
    'Work',
    'Entertainment',
    'Leisure',
    'Health',
    'Social',
    'Travel',
    'Misc',
  ];
  static const priorities = ['High', 'Medium', 'Low'];

  final String title;
  final String category;
  final String priority;
}
