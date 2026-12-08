import 'package:app/features/tasks/data/task_document.dart';
import 'package:app/features/tasks/domain/task.dart';
import 'package:app/features/tasks/domain/task_queries.dart';
import 'package:flutter_test/flutter_test.dart';

Task task(
  String id,
  String title,
  String category,
  String priority, {
  bool completed = false,
}) => Task(
  id: id,
  title: title,
  category: category,
  isCompleted: completed,
  priority: priority,
);

void main() {
  test(
    'Firestore mapping keeps snapshot identity and existing field defaults',
    () {
      final first = decodeTaskDocument('server-id', {
        'id': 'ignored',
        'title': 'Read',
        'category': 'Study',
        'isCompleted': true,
        'priority': 'High',
      });
      expect(first.id, 'server-id');
      expect(first.title, 'Read');
      expect(first.category, 'Study');
      expect(first.isCompleted, isTrue);
      expect(first.priority, 'High');

      final legacy = decodeTaskDocument('legacy', {
        'title': null,
        'category': ['Study'],
        'isCompleted': 'true',
      });
      expect(legacy.id, 'legacy');
      expect(legacy.title, isEmpty);
      expect(legacy.category, 'Misc');
      expect(legacy.isCompleted, isFalse);
      expect(legacy.priority, 'Low');
    },
  );

  test('new drafts validate and serialize the same Firestore fields', () {
    expect(() => TaskDraft(title: '   '), throwsArgumentError);
    expect(encodeTaskDraft(TaskDraft(title: '  Read  ')), {
      'title': 'Read',
      'category': 'Misc',
      'isCompleted': false,
      'priority': 'Low',
    });
  });

  test('priority ordering is stable, including unknown legacy priorities', () {
    final tasks = [
      task('one', 'Read', 'Work', 'Rushed'),
      task('two', 'Open', 'Mail', 'High'),
      task('three', 'Review', 'Work', 'High'),
      task('four', 'Close', 'Work', 'Low'),
    ];
    expect(
      selectTasks(
        tasks,
        query: '  WORK ',
        sortByPriority: true,
      ).map((task) => task.id),
      ['three', 'one', 'four'],
    );
    expect(tasks.map((task) => task.id), ['one', 'two', 'three', 'four']);
    final summary = TaskSummary.fromTasks([
      ...tasks,
      task('five', 'Pick up', 'Mail', 'Medium', completed: true),
    ]);
    expect(summary.byCategory, {'Work': 3, 'Mail': 2});
    expect(summary.completed, 1);
    expect(summary.remaining, 4);
  });

  test(
    'editing details does not overwrite completion or document identity',
    () {
      expect(
        encodeTaskDetails(
          TaskDraft(title: 'Write', category: 'Work', priority: 'High'),
        ),
        {'title': 'Write', 'category': 'Work', 'priority': 'High'},
      );
    },
  );

  test('status filters work with search and leave the input untouched', () {
    final tasks = [
      task('one', 'Read', 'Work', 'High'),
      task('two', 'Circulate', 'Work', 'Low', completed: true),
      task('three', 'Send', 'Other', 'Medium', completed: true),
    ];
    expect(
      selectTasks(
        tasks,
        query: '  WORK ',
        filter: TaskFilter.completed,
      ).single.id,
      'two',
    );
    expect(selectTasks(tasks, filter: TaskFilter.active).single.id, 'one');
    expect(tasks.length, 3);
  });
}
