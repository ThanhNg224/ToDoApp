import 'dart:async';

import 'package:app/app/todo_app.dart';
import 'package:app/features/tasks/domain/task.dart';
import 'package:app/features/tasks/domain/task_repository.dart';
import 'package:app/features/tasks/presentation/task_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeTasks implements TaskRepository {
  final feed = StreamController<List<Task>>.broadcast();
  final pending = Completer<void>();
  final writes = <TaskDraft>[];
  final edits = <(String, TaskDraft)>[];
  final deletions = <String>[];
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
  Future<void> updateDetails(String id, TaskDraft draft) async {
    edits.add((id, draft));
  }

  @override
  Future<void> setCompleted(String id, bool completed) async {
    if (shouldRejectUpdates) throw StateError('write failed');
  }

  @override
  Future<void> delete(String id) async => deletions.add(id);
}

const example = Task(
  id: 'one',
  title: 'Study notes',
  category: 'Work',
  isCompleted: false,
  priority: 'Medium',
);
const done = Task(
  id: 'two',
  title: 'Pick up book',
  category: 'Leisure',
  isCompleted: true,
  priority: 'Low',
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

Future<void> choose(WidgetTester tester, int index, String value) async {
  final field = find.byType(DropdownButtonFormField<String>).at(index);
  await tester.ensureVisible(field);
  await tester.tap(field);
  await tester.pumpAndSettle();
  await tester.tap(find.text(value).last);
  await tester.pumpAndSettle();
}

Future<void> tapEditorSave(WidgetTester tester, String text) async {
  final button = find.widgetWithText(FilledButton, text);
  await tester.ensureVisible(button);
  await tester.tap(button);
}

void main() {
  test('retry replaces a failed stream and accepts fresh data', () async {
    final repository = FakeTasks();
    final controller = TaskController(repository);
    addTearDown(() async {
      controller.dispose();
      await repository.feed.close();
    });
    repository.feed.addError(StateError('offline'));
    await Future<void>.delayed(Duration.zero);
    expect(controller.status, TaskListStatus.failed);
    expect(repository.feed.hasListener, isFalse);
    await controller.refresh();
    expect(repository.reads, 2);
    repository.feed.add([example]);
    await Future<void>.delayed(Duration.zero);
    expect(controller.status, TaskListStatus.ready);
    expect(controller.tasks.single.id, example.id);
  });

  testWidgets(
    'failed save preserves title, category and priority through retry',
    (tester) async {
      final repository = await showApp(tester);
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await tapEditorSave(tester, 'Add task');
      await tester.pumpAndSettle();
      expect(find.text('Enter a task name.'), findsOneWidget);
      expect(repository.writes, isEmpty);

      await tester.enterText(find.byType(TextFormField), '  Read  ');
      await tester.pump();
      await choose(tester, 0, 'Work');
      await choose(tester, 1, 'High');
      await tapEditorSave(tester, 'Add task');
      await tester.pump();
      expect(repository.writes.single.title, 'Read');
      expect(repository.writes.single.category, 'Work');
      expect(repository.writes.single.priority, 'High');
      expect(find.text('Saving…'), findsOneWidget);
      final saving = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Saving…'),
      );
      expect(saving.onPressed, isNull);
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.text('New task'), findsOneWidget);

      repository.pending.completeError(StateError('write failed'));
      await tester.pumpAndSettle();
      expect(find.text('Could not save the task. Try again.'), findsOneWidget);
      expect(find.text('  Read  '), findsOneWidget);
      expect(find.text('Work'), findsOneWidget);
      expect(find.text('High'), findsOneWidget);

      await tapEditorSave(tester, 'Add task');
      await tester.pumpAndSettle();
      expect(repository.writes.length, 2);
      expect(repository.writes.last.title, 'Read');
      expect(repository.writes.last.category, 'Work');
      expect(repository.writes.last.priority, 'High');
      expect(find.text('New task'), findsNothing);
      expect(repository.reads, 1);
    },
  );

  testWidgets(
    'system back needs confirmation for a dirty draft, and Done saves',
    (tester) async {
      final repository = await showApp(tester);
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'Call Mum');
      await tester.pump();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Discard your changes?'), findsOneWidget);
      await tester.tap(find.text('Keep editing'));
      await tester.pumpAndSettle();
      expect(find.text('Call Mum'), findsOneWidget);
      await tester.showKeyboard(find.byType(TextFormField));
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(repository.writes.single.title, 'Call Mum');
      repository.pending.complete();
      await tester.pumpAndSettle();
      expect(find.text('New task'), findsNothing);
    },
  );

  testWidgets(
    'editing only passes task details and deleting needs confirmation',
    (tester) async {
      final repository = await showApp(tester, [done]);
      await tester.tap(find.byTooltip('Options for Pick up book'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit details'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField),
        'Pick up library book',
      );
      await tapEditorSave(tester, 'Save changes');
      await tester.pumpAndSettle();
      expect(repository.edits.single.$1, done.id);
      expect(repository.edits.single.$2.title, 'Pick up library book');
      expect(repository.edits.single.$2.category, done.category);
      expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);

      await tester.tap(find.byTooltip('Options for Pick up book'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete…'));
      await tester.pumpAndSettle();
      expect(repository.deletions, isEmpty);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(repository.deletions, isEmpty);
      await tester.tap(find.byTooltip('Options for Pick up book'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete…'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete task'));
      await tester.pumpAndSettle();
      expect(repository.deletions, [done.id]);
    },
  );

  testWidgets(
    'status and search filters reset; overview and retry use the same feed',
    (tester) async {
      final repository = await showApp(tester, [example, done]);
      await tester.tap(find.widgetWithText(ChoiceChip, 'Completed'));
      await tester.pumpAndSettle();
      expect(find.text('Study notes'), findsNothing);
      expect(find.text('Pick up book'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '  WORK  ');
      await tester.pumpAndSettle();
      expect(find.text('No matching tasks'), findsOneWidget);
      await tester.tap(find.text('Reset search and filters'));
      await tester.pumpAndSettle();
      expect(find.text('Study notes'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.insights_outlined));
      await tester.pumpAndSettle();
      expect(find.text('1 of 2 tasks complete'), findsOneWidget);
      expect(repository.reads, 1);
      await tester.tap(find.byIcon(Icons.checklist_rounded));
      await tester.pumpAndSettle();
      repository.feed.addError(StateError('offline'));
      await tester.pumpAndSettle();
      expect(find.text('Could not load tasks.'), findsOneWidget);
      final retry = find.widgetWithText(FilledButton, 'Try again');
      await tester.ensureVisible(retry);
      await tester.tap(retry);
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(repository.reads, 2);
      repository.feed.add([example]);
      await tester.pumpAndSettle();
      expect(find.text('Study notes'), findsOneWidget);
    },
  );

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

  testWidgets(
    'narrow screen, large text and keyboard leave the composer usable',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await showApp(tester, [example]);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      tester.view.viewInsets = const FakeViewPadding(bottom: 240);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField),
        'A task on a narrow screen',
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('A task on a narrow screen'), findsOneWidget);
    },
  );

  testWidgets('overview switches to dark theme at tablet width', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 960);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await showApp(tester, [example, done]);
    await tester.tap(find.byIcon(Icons.insights_outlined));
    await tester.pumpAndSettle();
    final headline = find.text('1 of 2 tasks complete');
    expect(Theme.of(tester.element(headline)).brightness, Brightness.dark);
    expect(tester.takeException(), isNull);
  });
}
