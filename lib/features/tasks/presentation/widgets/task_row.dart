import 'package:flutter/material.dart';

import '../../domain/task.dart';

enum _TaskAction { edit, delete }

class TaskRow extends StatelessWidget {
  const TaskRow({
    super.key,
    required this.task,
    required this.pending,
    required this.onCompleted,
    required this.onEdit,
    required this.onDelete,
  });

  final Task task;
  final bool pending;
  final ValueChanged<bool> onCompleted;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final (badge, badgeText) = switch (task.priority) {
      'High' => (colors.errorContainer, colors.onErrorContainer),
      'Medium' => (colors.secondaryContainer, colors.onSecondaryContainer),
      _ => (colors.surfaceContainerHighest, colors.onSurfaceVariant),
    };
    final title = task.title.isEmpty ? 'Untitled task' : task.title;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              label:
                  task.isCompleted ? 'Mark $title active' : 'Complete $title',
              child: Checkbox(
                value: task.isCompleted,
                onChanged:
                    pending ? null : (value) => onCompleted(value ?? false),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        decoration:
                            task.isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(task.category, style: theme.textTheme.bodyMedium),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: badge,
                            borderRadius: BorderRadius.circular(32),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            child: Text(
                              task.priority,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: badgeText,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            PopupMenuButton<_TaskAction>(
              tooltip: 'Options for $title',
              enabled: !pending,
              onSelected: (action) {
                switch (action) {
                  case _TaskAction.edit:
                    onEdit();
                  case _TaskAction.delete:
                    onDelete();
                }
              },
              itemBuilder:
                  (_) => const [
                    PopupMenuItem(
                      value: _TaskAction.edit,
                      child: Text('Edit details'),
                    ),
                    PopupMenuItem(
                      value: _TaskAction.delete,
                      child: Text('Delete…'),
                    ),
                  ],
            ),
          ],
        ),
      ),
    );
  }
}
