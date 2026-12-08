import 'package:flutter/material.dart';

import '../../domain/task.dart';

class TaskEntryDialog extends StatefulWidget {
  const TaskEntryDialog({super.key, required this.onSubmit});

  final Future<void> Function(TaskDraft) onSubmit;

  @override
  State<TaskEntryDialog> createState() => TaskEntryDialogState();
}

class TaskEntryDialogState extends State<TaskEntryDialog> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  String? _category;
  String? _priority;
  bool _saving = false;
  String? _error;

  Future<void> _submit() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSubmit(
        TaskDraft(
          title: _title.text,
          category: _category ?? 'Misc',
          priority: _priority ?? 'Low',
        ),
      );
      if (!mounted) return;
      if (ModalRoute.of(context)?.isCurrent == true) {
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

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_saving,
      child: AlertDialog(
        title: const Text('Add New Task'),
        content: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _title,
                  enabled: !_saving,
                  decoration: const InputDecoration(labelText: 'Task Name'),
                  validator:
                      (value) =>
                          (value ?? '').trim().isEmpty
                              ? 'Enter a task name.'
                              : null,
                ),
                DropdownButtonFormField<String>(
                  value: _category,
                  items:
                      TaskDraft.categories
                          .map(
                            (value) => DropdownMenuItem(
                              value: value,
                              child: Text(value),
                            ),
                          )
                          .toList(),
                  onChanged:
                      _saving
                          ? null
                          : (value) => setState(() => _category = value),
                  decoration: const InputDecoration(labelText: 'Category'),
                ),
                DropdownButtonFormField<String>(
                  value: _priority,
                  items:
                      TaskDraft.priorities
                          .map(
                            (value) => DropdownMenuItem(
                              value: value,
                              child: Text(value),
                            ),
                          )
                          .toList(),
                  onChanged:
                      _saving
                          ? null
                          : (value) => setState(() => _priority = value),
                  decoration: const InputDecoration(labelText: 'Priority'),
                ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      _error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _saving ? null : () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: _saving ? null : _submit,
            child: Text(_saving ? 'Saving…' : 'Add'),
          ),
        ],
      ),
    );
  }
}
