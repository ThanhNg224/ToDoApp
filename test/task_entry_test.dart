import 'dart:async';

import 'package:app/app/todo_app.dart';
import 'package:app/features/tasks/domain/task.dart';
import 'package:app/features/tasks/domain/task_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pie_chart/pie_chart.dart';

class FakeTasks implements TaskRepository {
  final feed = StreamController<List<Task>>.broadcast();
  final pending = Completer<void>();
  final writes = <TaskDraft>[];
  int reads = 0;
  bool shouldRejectUpdates = false;

  @override
  Stream<List<Task>> watchTasks() {
    reads++;
    return feed.stream;
  }

  @override
  Future<void> create(TaskDraft draft) {
    writes.add(draft);
    return writes.length == 1 ? pending.future : Future.value();
  }

  @override
  Future<void> setCompleted(String id, bool completed) async {
    if (shouldRejectUpdates) throw StateError('write failed');
  }

  @override
  Future<void> delete(String id) async {}
}

const example = Task(
  id: 'one',
  title: 'Study notes',
  category: 'Work',
  isCompleted: false,
  priority: 'Medium',
);

Future<FakeTasks> showApp(
  WidgetTester tester, [
  List<Task> tasks = const [],
]) async {
  final repository = FakeTasks();
  addTearDown(() => unawaited(repository.feed.close()));
  await tester.pumpWidget(TodoApp(repository: repository));
  repository.feed.add(tasks);
  await tester.pumpAndSettle();
  return repository;
}

void main() {
  testWidgets(
    'failed save preserves title, category and priority through retry',
    (tester) async {
      final repository = await showApp(tester);
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.text('Enter a task name.'), findsOneWidget);
      expect(repository.writes, isEmpty);

      await tester.enterText(find.byType(TextFormField), '  Read  ');
      await tester.tap(find.byType(DropdownButtonFormField<String>).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Work').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DropdownButtonFormField<String>).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('High').last);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Add'));
      await tester.tap(find.text('Add'));
      await tester.pump();
      expect(repository.writes.single.title, 'Read');
      expect(repository.writes.single.category, 'Work');
      expect(repository.writes.single.priority, 'High');
      expect(find.text('Saving…'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.text('Add New Task'), findsOneWidget);

      repository.pending.completeError(StateError('write failed'));
      await tester.pumpAndSettle();
      expect(find.text('Could not save the task. Try again.'), findsOneWidget);
      expect(find.text('  Read  '), findsOneWidget);
      expect(find.text('Work'), findsOneWidget);
      expect(find.text('High'), findsOneWidget);

      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(repository.writes.length, 2);
      expect(repository.writes.last.title, 'Read');
      expect(repository.writes.last.category, 'Work');
      expect(repository.writes.last.priority, 'High');
      expect(find.text('Add New Task'), findsNothing);
      expect(repository.reads, 1);
    },
  );

  testWidgets('list search and dashboard share one typed subscription', (
    tester,
  ) async {
    final repository = await showApp(tester, [example]);
    await tester.enterText(find.byType(TextField), '  WORK  ');
    await tester.pumpAndSettle();
    expect(find.text('Study notes'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.dashboard));
    await tester.pumpAndSettle();
    expect(find.byType(PieChart), findsNWidgets(2));
    await tester.tap(find.byIcon(Icons.home));
    await tester.pumpAndSettle();
    expect(find.text('  WORK  '), findsOneWidget);
    expect(repository.reads, 1);
    repository.feed.addError(StateError('offline'));
    await tester.pumpAndSettle();
    expect(find.text('Could not load tasks.'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.dashboard));
    await tester.pumpAndSettle();
    expect(find.text('Could not load tasks.'), findsOneWidget);
    expect(repository.reads, 1);
  });

  testWidgets('failed completion write leaves the original task visible', (
    tester,
  ) async {
    final repository = await showApp(tester, [example]);
    repository.shouldRejectUpdates = true;
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(find.text('Could not update the task.'), findsOneWidget);
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);
  });
}
