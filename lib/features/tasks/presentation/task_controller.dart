import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/task.dart';
import '../domain/task_queries.dart';
import '../domain/task_repository.dart';

enum TaskListStatus { loading, ready, failed }

/// Owns one repository subscription for the task workspace, not one per tab.
class TaskController extends ChangeNotifier {
  TaskController(this._repository) {
    refresh();
  }

  final TaskRepository _repository;
  StreamSubscription<List<Task>>? _subscription;
  TaskListStatus _status = TaskListStatus.loading;
  List<Task> _tasks = const [];
  final Set<String> _pending = {};
  bool _disposed = false;
  int _requestEpoch = 0;
  String _query = '';
  TaskFilter _filter = TaskFilter.all;
  bool _sortByPriority = false;

  TaskListStatus get status => _status;
  List<Task> get tasks => _tasks;
  String get query => _query;
  TaskFilter get filter => _filter;
  bool get sortByPriority => _sortByPriority;
  List<Task> get visibleTasks => selectTasks(
    _tasks,
    query: _query,
    sortByPriority: _sortByPriority,
    filter: _filter,
  );
  TaskSummary get summary => TaskSummary.fromTasks(_tasks);
  bool isPending(String id) => _pending.contains(id);

  Future<void> refresh() async {
    if (_disposed) return;
    final epoch = ++_requestEpoch;
    _status = TaskListStatus.loading;
    notifyListeners();

    final previous = _subscription;
    _subscription = null;
    try {
      if (previous != null) await previous.cancel();
      if (!_isCurrent(epoch)) return;
      _subscription = _repository.watchTasks().listen(
        (tasks) {
          if (!_isCurrent(epoch)) return;
          _tasks = List.unmodifiable(tasks);
          _status = TaskListStatus.ready;
          notifyListeners();
        },
        onError: (Object _, StackTrace __) => _readFailed(epoch),
        cancelOnError: true,
      );
    } catch (_) {
      _readFailed(epoch);
    }
  }

  bool _isCurrent(int epoch) => !_disposed && epoch == _requestEpoch;

  void _readFailed(int epoch) {
    if (!_isCurrent(epoch)) return;
    _subscription = null;
    _status = TaskListStatus.failed;
    notifyListeners();
  }

  void setQuery(String value) {
    if (_query == value) return;
    _query = value;
    notifyListeners();
  }

  void setFilter(TaskFilter filter) {
    if (_filter == filter) return;
    _filter = filter;
    notifyListeners();
  }

  void togglePrioritySort() {
    _sortByPriority = !_sortByPriority;
    notifyListeners();
  }

  Future<void> create(TaskDraft draft) => _repository.create(draft);

  Future<void> updateDetails(Task task, TaskDraft draft) async {
    if (!await _mutate(
      task.id,
      () => _repository.updateDetails(task.id, draft),
    )) {
      throw StateError('Task update was not confirmed.');
    }
  }

  Future<bool> setCompleted(Task task, bool completed) =>
      _mutate(task.id, () => _repository.setCompleted(task.id, completed));

  Future<bool> delete(Task task) =>
      _mutate(task.id, () => _repository.delete(task.id));

  Future<bool> _mutate(String id, Future<void> Function() operation) async {
    if (_disposed || !_pending.add(id)) return false;
    notifyListeners();
    try {
      await operation();
      return true;
    } catch (_) {
      return false;
    } finally {
      _pending.remove(id);
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_subscription?.cancel());
    super.dispose();
  }
}
