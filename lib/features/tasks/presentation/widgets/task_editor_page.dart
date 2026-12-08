import 'package:flutter/material.dart';

import '../../domain/task.dart';

class TaskEditorPage extends StatefulWidget {
  const TaskEditorPage({super.key, this.task, required this.onSubmit});

  final Task? task;
  final Future<void> Function(TaskDraft) onSubmit;

  @override
  State<TaskEditorPage> createState() => _TaskEditorPageState();
}

class _TaskEditorPageState extends State<TaskEditorPage> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.task?.title ?? '');
  late final String _openingCategory = widget.task?.category ?? 'Misc';
  late final String _openingPriority = widget.task?.priority ?? 'Low';
  late String _category = _openingCategory;
  late String _priority = _openingPriority;
  bool _saving = false;
  bool _askingToDiscard = false;
  String? _error;

  bool get _dirty =>
      _title.text != (widget.task?.title ?? '') ||
      _category != _openingCategory ||
      _priority != _openingPriority;

  Future<void> _submit() async {
    if (_saving || !_form.currentState!.validate()) return;
    final draft = TaskDraft(
      title: _title.text,
      category: _category,
      priority: _priority,
    );
    setState(() {
      _saving = true;
      _error = null;
    });
    FocusScope.of(context).unfocus();
    try {
      await widget.onSubmit(draft);
      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        Navigator.of(context).pop();
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Could not save the task. Try again.';
      });
    }
  }

  Future<void> _requestClose() async {
    if (_saving || _askingToDiscard) return;
    if (!_dirty) {
      Navigator.of(context).pop();
      return;
    }

    _askingToDiscard = true;
    final discard = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Discard your changes?'),
            content: const Text('Your draft will not be saved.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Keep editing'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Discard'),
              ),
            ],
          ),
    );
    if (!mounted) return;
    _askingToDiscard = false;
    if (discard == true) Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.task != null;
    return PopScope<Object?>(
      canPop: !_saving && !_dirty,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _requestClose();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(editing ? 'Edit task' : 'New task'),
          leading: IconButton(
            tooltip: 'Close editor',
            icon: const Icon(Icons.close_rounded),
            onPressed: _saving ? null : _requestClose,
          ),
        ),
        body: SafeArea(
          top: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Form(
                key: _form,
                child: ListView(
                  key: const ValueKey('task-editor-fields'),
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  children: [
                    Text(
                      editing
                          ? 'Update the task details.'
                          : 'What needs doing?',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _title,
                      autofocus: !editing,
                      enabled: !_saving,
                      textInputAction: TextInputAction.done,
                      decoration: const InputDecoration(
                        labelText: 'Task name',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (_) => setState(() {}),
                      onFieldSubmitted: (_) => _submit(),
                      validator:
                          (value) =>
                              (value ?? '').trim().isEmpty
                                  ? 'Enter a task name.'
                                  : null,
                    ),
                    const SizedBox(height: 16),
                    _choice(
                      label: 'Category',
                      selected: _category,
                      choices: {...TaskDraft.categories, _openingCategory},
                      onChanged: (value) => setState(() => _category = value),
                    ),
                    const SizedBox(height: 16),
                    _choice(
                      label: 'Priority',
                      selected: _priority,
                      choices: {...TaskDraft.priorities, _openingPriority},
                      onChanged: (value) => setState(() => _priority = value),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 16),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          _error!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _saving ? null : _submit,
                      child: Text(
                        _saving
                            ? 'Saving…'
                            : editing
                            ? 'Save changes'
                            : 'Add task',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _choice({
    required String label,
    required String selected,
    required Set<String> choices,
    required ValueChanged<String> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: selected,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      items:
          choices
              .map((item) => DropdownMenuItem(value: item, child: Text(item)))
              .toList(),
      onChanged:
          _saving
              ? null
              : (value) {
                if (value != null) onChanged(value);
              },
    );
  }
}
