import 'package:flutter/material.dart';
import '../domain/task.dart';
import 'task_controller.dart';
import 'widgets/task_entry_dialog.dart';

class TaskListPage extends StatelessWidget {
  const TaskListPage({super.key, required this.controller});

  final TaskController controller;

  void _showAddTaskDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => TaskEntryDialog(onSubmit: controller.create),
    );
  }

  Future<void> _runWrite(
    BuildContext context,
    Future<bool> pending,
    String errorMessage,
  ) async {
    if (await pending || !context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(errorMessage)));
  }

  // Get card color based on priority
  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'High':
        return Colors.redAccent;
      case 'Medium':
        return Colors.orangeAccent;
      default:
        return Colors.greenAccent; // 'Low'
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder:
          (context, _) => Scaffold(
            appBar: AppBar(
              title: const Text('To-Do App'),
              centerTitle: true,
              backgroundColor: const Color.fromARGB(255, 33, 122, 166),
              actions: [
                // Sort button
                IconButton(
                  icon: Icon(
                    controller.sortByPriority
                        ? Icons.sort_by_alpha
                        : Icons.sort,
                  ),
                  onPressed: controller.togglePrioritySort,
                ),
              ],
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(kToolbarHeight),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: TextField(
                    onChanged: controller.setQuery,
                    decoration: InputDecoration(
                      hintText: 'Search tasks or categories...',
                      prefixIcon: const Icon(Icons.search),
                      fillColor: Colors.white,
                      filled: true,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 0,
                        horizontal: 16,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            backgroundColor: const Color.fromARGB(255, 164, 211, 235),

            floatingActionButton: FloatingActionButton(
              backgroundColor: const Color.fromARGB(255, 33, 122, 166),
              onPressed: () => _showAddTaskDialog(context),
              child: const Icon(Icons.add),
            ),

            body: Builder(
              builder: (context) {
                if (controller.status == TaskListStatus.loading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (controller.status == TaskListStatus.failed) {
                  return const Center(child: Text('Could not load tasks.'));
                }
                if (controller.tasks.isEmpty) {
                  return const Center(
                    child: Text(
                      'No tasks found.',
                      style: TextStyle(fontSize: 18),
                    ),
                  );
                }
                final filteredTasks = controller.visibleTasks;
                if (filteredTasks.isEmpty) {
                  return const Center(
                    child: Text('No tasks found for your search.'),
                  );
                }

                return ListView.builder(
                  itemCount: filteredTasks.length,
                  itemBuilder: (context, index) {
                    final task = filteredTasks[index];
                    return Card(
                      key: ValueKey(task.id),
                      // Color-coded by priority
                      color: _getPriorityColor(task.priority),
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        title: Text(
                          task.title,
                          style: TextStyle(
                            fontSize: 16,
                            color:
                                task.isCompleted
                                    ? Colors.grey[800]
                                    : Colors.black,
                            decoration:
                                task.isCompleted
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                          ),
                        ),
                        subtitle: Text(
                          'Category: ${task.category} | Priority: ${task.priority}',
                          style: TextStyle(
                            color:
                                task.isCompleted
                                    ? Colors.grey[700]
                                    : Colors.black87,
                          ),
                        ),
                        leading: Checkbox(
                          value: task.isCompleted,
                          onChanged:
                              controller.isPending(task.id)
                                  ? null
                                  : (value) => _runWrite(
                                    context,
                                    controller.setCompleted(
                                      task,
                                      value ?? false,
                                    ),
                                    'Could not update the task.',
                                  ),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed:
                              controller.isPending(task.id)
                                  ? null
                                  : () => _runWrite(
                                    context,
                                    controller.delete(task),
                                    'Could not delete the task.',
                                  ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
    );
  }
}
