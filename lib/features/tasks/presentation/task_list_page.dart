import 'package:flutter/material.dart';

import '../domain/task.dart';
import 'task_controller.dart';
import 'widgets/task_editor_page.dart';
import 'widgets/task_notice.dart';
import 'widgets/task_row.dart';

class TaskListPage extends StatefulWidget {
  const TaskListPage({super.key, required this.controller});

  final TaskController controller;

  @override
  State<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends State<TaskListPage> {
  late final _search = TextEditingController(text: widget.controller.query);
  TaskController get _tasks => widget.controller;
  bool _editorOpen = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _search.clear();
    _tasks.setQuery('');
  }

  Future<void> _openEditor([Task? task]) async {
    if (_editorOpen) return;
    _editorOpen = true;
    try {
      FocusScope.of(context).unfocus();
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder:
              (_) => TaskEditorPage(
                task: task,
                onSubmit:
                    task == null
                        ? _tasks.create
                        : (draft) => _tasks.updateDetails(task, draft),
              ),
        ),
      );
    } finally {
      _editorOpen = false;
    }
  }

  Future<void> _setCompleted(Task task, bool value) async {
    if (_tasks.isPending(task.id)) return;
    if (!await _tasks.setCompleted(task, value) && mounted) {
      _showError('Could not update the task.');
    }
  }

  Future<void> _confirmDelete(Task task) async {
    if (_tasks.isPending(task.id)) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            scrollable: true,
            title: const Text('Delete this task?'),
            content: Text(task.title),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Delete task'),
              ),
            ],
          ),
    );
    if (confirmed != true || !mounted || _tasks.isPending(task.id)) return;
    if (!await _tasks.delete(task) && mounted) {
      _showError('Could not delete the task.');
    }
  }

  void _showError(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _tasks,
      builder: (context, _) {
        final theme = Theme.of(context);
        final visible = _tasks.visibleTasks;
        final summary = _tasks.summary;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Tasks'),
            actions: [
              IconButton(
                isSelected: _tasks.sortByPriority,
                tooltip:
                    _tasks.sortByPriority
                        ? 'Restore list order'
                        : 'Sort by priority',
                onPressed: _tasks.togglePrioritySort,
                icon: const Icon(Icons.sort_rounded),
                selectedIcon: const Icon(Icons.low_priority_rounded),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _openEditor,
            tooltip: 'Add task',
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add task'),
          ),
          body: SafeArea(
            top: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: CustomScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (_tasks.status == TaskListStatus.ready) ...[
                              Text(
                                '${summary.remaining} active · ${summary.completed} completed',
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 12),
                            ],
                            TextField(
                              controller: _search,
                              onChanged: _tasks.setQuery,
                              decoration: InputDecoration(
                                labelText: 'Search tasks or categories',
                                prefixIcon: const Icon(Icons.search_rounded),
                                border: const OutlineInputBorder(),
                                suffixIcon:
                                    _tasks.query.isEmpty
                                        ? null
                                        : IconButton(
                                          tooltip: 'Clear search',
                                          icon: const Icon(Icons.close_rounded),
                                          onPressed: _clearSearch,
                                        ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              children: [
                                for (final entry
                                    in const {
                                      TaskFilter.all: 'All',
                                      TaskFilter.active: 'Active',
                                      TaskFilter.completed: 'Completed',
                                    }.entries)
                                  ChoiceChip(
                                    label: Text(entry.value),
                                    selected: _tasks.filter == entry.key,
                                    onSelected:
                                        (_) => _tasks.setFilter(entry.key),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (_notice() case final notice?)
                      SliverToBoxAdapter(child: notice)
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 96),
                        sliver: SliverList.builder(
                          itemCount: visible.length,
                          itemBuilder: (context, index) {
                            final task = visible[index];
                            return TaskRow(
                              key: ValueKey(task.id),
                              task: task,
                              pending: _tasks.isPending(task.id),
                              onCompleted:
                                  (value) => _setCompleted(task, value),
                              onEdit: () => _openEditor(task),
                              onDelete: () => _confirmDelete(task),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget? _notice() {
    if (_tasks.status == TaskListStatus.loading) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(
          child: CircularProgressIndicator(semanticsLabel: 'Loading tasks'),
        ),
      );
    }
    if (_tasks.status == TaskListStatus.failed) {
      return TaskNotice(
        icon: Icons.cloud_off_outlined,
        title: 'Could not load tasks.',
        description:
            'Check your connection and try loading the workspace again.',
        actionLabel: 'Try again',
        onAction: _tasks.refresh,
      );
    }
    if (_tasks.tasks.isEmpty) {
      return const TaskNotice(
        icon: Icons.checklist_rounded,
        title: 'No tasks yet',
        description: 'Tap Add task to capture the first thing on your list.',
      );
    }
    if (_tasks.visibleTasks.isEmpty) {
      return TaskNotice(
        icon: Icons.filter_alt_off_outlined,
        title: 'No matching tasks',
        description: 'Try a different search or show all task statuses.',
        actionLabel: 'Reset search and filters',
        onAction: () {
          _clearSearch();
          _tasks.setFilter(TaskFilter.all);
        },
      );
    }
    return null;
  }
}
