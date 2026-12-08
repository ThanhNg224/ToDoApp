import 'package:app/models/task.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads typed Firestore task values', () {
    final task = Task.fromMap({
      'id': 'task-1',
      'title': 'Read one chapter',
      'category': 'Study',
      'isCompleted': true,
      'priority': 'High',
    });

    expect(task.id, 'task-1');
    expect(task.title, 'Read one chapter');
    expect(task.category, 'Study');
    expect(task.isCompleted, isTrue);
    expect(task.priority, 'High');
  });

  test('uses defaults for older or malformed Firestore documents', () {
    final task = Task.fromMap({
      'id': 7,
      'title': null,
      'category': ['Study'],
      'isCompleted': 'true',
    });

    expect(task.id, isEmpty);
    expect(task.title, isEmpty);
    expect(task.category, 'Misc');
    expect(task.isCompleted, isFalse);
    expect(task.priority, 'Low');
  });
}
