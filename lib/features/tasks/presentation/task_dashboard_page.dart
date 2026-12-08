import 'package:flutter/material.dart';

import 'task_controller.dart';
import 'widgets/task_notice.dart';

class TaskDashboardPage extends StatelessWidget {
  const TaskDashboardPage({super.key, required this.controller});

  final TaskController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final summary = controller.summary;
        final progress =
            summary.total == 0 ? 0.0 : summary.completed / summary.total;
        return Scaffold(
          appBar: AppBar(title: const Text('Overview')),
          body: SafeArea(
            top: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (controller.status == TaskListStatus.loading)
                      const Center(
                        child: CircularProgressIndicator(
                          semanticsLabel: 'Loading tasks',
                        ),
                      )
                    else if (controller.status == TaskListStatus.failed)
                      TaskNotice(
                        icon: Icons.cloud_off_outlined,
                        title: 'Could not load tasks.',
                        description:
                            'Reload the workspace to update your overview.',
                        actionLabel: 'Try again',
                        onAction: controller.refresh,
                      )
                    else if (summary.total == 0)
                      const TaskNotice(
                        icon: Icons.insights_outlined,
                        title: 'No activity yet',
                        description:
                            'Add a task to see completion and category breakdowns.',
                      )
                    else ...[
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Completion',
                                style: theme.textTheme.titleLarge,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${summary.completed} of ${summary.total} tasks complete',
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 12),
                              LinearProgressIndicator(
                                value: progress,
                                minHeight: 8,
                                semanticsLabel: 'Task completion',
                                semanticsValue:
                                    '${summary.completed} of ${summary.total}',
                              ),
                              const SizedBox(height: 8),
                              Text('${summary.remaining} remaining'),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          'By category',
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                      const SizedBox(height: 6),
                      for (final entry in summary.byCategory.entries)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${entry.key}: ${entry.value}',
                                  style: theme.textTheme.titleMedium,
                                ),
                                const SizedBox(height: 8),
                                ExcludeSemantics(
                                  child: LinearProgressIndicator(
                                    value: entry.value / summary.total,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
