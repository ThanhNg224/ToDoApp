import '../domain/task.dart';

/// Firestore schema boundary. Document identity comes from the snapshot id.
Task decodeTaskDocument(String id, Map<String, dynamic> data) {
  String readString(String key, String fallback) {
    final value = data[key];
    return value is String ? value : fallback;
  }

  final completed = data['isCompleted'];
  return Task(
    id: id,
    title: readString('title', ''),
    category: readString('category', 'Misc'),
    isCompleted: completed is bool && completed,
    priority: readString('priority', 'Low'),
  );
}

Map<String, Object> encodeTaskDetails(TaskDraft draft) => {
  'title': draft.title,
  'category': draft.category,
  'priority': draft.priority,
};

Map<String, Object> encodeTaskDraft(TaskDraft draft) => {
  ...encodeTaskDetails(draft),
  'isCompleted': false,
};
