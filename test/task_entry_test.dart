import 'dart:async';

import 'package:app/pages/home_page.dart';
import 'package:app/services/task_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Store implements TaskStore {
  final pending = Completer<void>();
  final tasks = StreamController<List<Map<String, dynamic>>>();
  final writes = <(String, String, bool, String)>[];
  int reads = 0;

  @override
  Future<void> addTask(
    String title, String category, bool isCompleted, String priority,
  ) {
    writes.add((title, category, isCompleted, priority));
    return writes.length == 1 ? pending.future : Future.value();
  }

  @override
  Stream<List<Map<String, dynamic>>> getTasksStream() {
    reads++;
    return tasks.stream;
  }

  @override
  Future<void> updateTask(String docId, bool isCompleted) async {}

  @override
  Future<void> deleteTask(String docId) async {}
}

Future<_Store> _showHome(WidgetTester tester) async {
  final store = _Store();
  addTearDown(() {
    unawaited(store.tasks.close());
  });
  await tester.pumpWidget(MaterialApp(home: HomePage(taskStore: store)));
  store.tasks.add([]);
  await tester.pumpAndSettle();
  return store;
}

void main() {
  testWidgets('a failed add preserves the draft and permits one retry',
      (tester) async {
    final store = await _showHome(tester);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a task name.'), findsOneWidget);
    expect(store.writes, isEmpty);

    await tester.enterText(find.byType(TextFormField), '  Read  ');
    await tester.tap(find.text('Add'));
    await tester.tap(find.text('Add'));
    await tester.pump();
    expect(store.writes, [('Read', 'Misc', false, 'Low')]);
    expect(find.text('Saving…'), findsOneWidget);

    store.pending.completeError(StateError('write failed'));
    await tester.pumpAndSettle();
    expect(find.text('Could not save the task. Try again.'), findsOneWidget);
    expect(find.text('  Read  '), findsOneWidget);

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(store.writes.length, 2);
    expect(find.text('Add New Task'), findsNothing);
    expect(store.reads, 1);
  });

  testWidgets('stream errors do not look like an empty task list', (tester) async {
    final store = await _showHome(tester);
    await tester.enterText(find.byType(TextField), 'study');
    await tester.pumpAndSettle();
    expect(store.reads, 1);
    store.tasks.addError(StateError('offline'));
    await tester.pumpAndSettle();
    expect(find.text('Could not load tasks.'), findsOneWidget);
  });
}
