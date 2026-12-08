class Task {
  final String id;
  final String title;
  final String category;
  final bool isCompleted;
  final String priority;
  Task({
    required this.id,
    required this.title,
    required this.category,
    required this.isCompleted,
    required this.priority,
  });

  factory Task.fromMap(Map<String, dynamic> data) {
    String readString(String key, String fallback) {
      final value = data[key];
      return value is String ? value : fallback;
    }

    final completed = data['isCompleted'];
    return Task(
      id: readString('id', ''),
      title: readString('title', ''),
      category: readString('category', 'Misc'),
      isCompleted: completed is bool && completed,
      priority: readString('priority', 'Low'),
    );
  }
}
