import 'package:flutter/material.dart';
import '../api/firebase_api.dart';
import '../models/task.dart';
import '../services/task_store.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, this.taskStore});

  final TaskStore? taskStore;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final TaskStore _taskStore = widget.taskStore ?? FirestoreService();
  late final Stream<List<Map<String, dynamic>>> _tasks =
      _taskStore.getTasksStream();

  // Priority numeric order for sorting
  final Map<String, int> priorityOrder = {
    'High': 3,
    'Medium': 2,
    'Low': 1,
  };

  // Controllers & selection states
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  // Whether we're sorting by priority
  bool _sortByPriority = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Toggle sorting
  void _toggleSortByPriority() {
    setState(() {
      _sortByPriority = !_sortByPriority;
    });
  }

  // Update search query as user types
  void _updateSearchQuery(String query) {
    setState(() => _searchQuery = query);
  }

  void _showAddTaskDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _AddTaskDialog(taskStore: _taskStore),
    );
  }

  // Toggle completion status
  Future<void> _toggleComplete(Task task, bool? value) async {
    await _taskStore.updateTask(task.id, value ?? false);
  }

  // Delete a task
  Future<void> _deleteTask(Task task) async {
    await _taskStore.deleteTask(task.id);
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('To-Do App'),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 33, 122, 166),
        actions: [
          // Sort button
          IconButton(
            icon: Icon(_sortByPriority ? Icons.sort_by_alpha : Icons.sort),
            onPressed: _toggleSortByPriority,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(kToolbarHeight),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: _searchController,
              onChanged: _updateSearchQuery,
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

      // Real-time stream of tasks from Firestore
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _tasks,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Could not load tasks.'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text('No tasks found.', style: TextStyle(fontSize: 18)),
            );
          }

          // Convert Firestore docs into Task objects
          final allTasks = snapshot.data!
              .map((docData) => Task.fromMap(docData))
              .toList();

          // Filter tasks by search query
          final filteredTasks = allTasks.where((task) {
            final query = _searchQuery.toLowerCase();
            return task.title.toLowerCase().contains(query) ||
                task.category.toLowerCase().contains(query);
          }).toList();

          if (filteredTasks.isEmpty) {
            return const Center(
              child: Text('No tasks found for your search.'),
            );
          }

          // Sort by priority if toggled
          if (_sortByPriority) {
            filteredTasks.sort((a, b) {
              final aVal = priorityOrder[a.priority] ?? 1;
              final bVal = priorityOrder[b.priority] ?? 1;
              // Descending order: High (3) > Medium (2) > Low (1)
              return bVal.compareTo(aVal);
            });
          }

          return ListView.builder(
            itemCount: filteredTasks.length,
            itemBuilder: (context, index) {
              final task = filteredTasks[index];
              return Card(
                // Color-coded by priority
                color: _getPriorityColor(task.priority),
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
                      color: task.isCompleted
                          ? Colors.grey[800]
                          : Colors.black,
                      decoration: task.isCompleted
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),
                  subtitle: Text(
                    'Category: ${task.category} | Priority: ${task.priority}',
                    style: TextStyle(
                      color: task.isCompleted ? Colors.grey[700] : Colors.black87,
                    ),
                  ),
                  leading: Checkbox(
                    value: task.isCompleted,
                    onChanged: (bool? value) => _toggleComplete(task, value),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _deleteTask(task),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _AddTaskDialog extends StatefulWidget {
  const _AddTaskDialog({required this.taskStore});

  final TaskStore taskStore;

  @override
  State<_AddTaskDialog> createState() => _AddTaskDialogState();
}

class _AddTaskDialogState extends State<_AddTaskDialog> {
  static const categories = [
    'Chores',
    'Work',
    'Entertainment',
    'Leisure',
    'Health',
    'Social',
    'Travel',
    'Misc',
  ];
  static const priorities = ['High', 'Medium', 'Low'];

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
      await widget.taskStore.addTask(
        _title.text.trim(),
        _category ?? 'Misc',
        false,
        _priority ?? 'Low',
      );
      if (!mounted) return;
      if (ModalRoute.of(context)?.isCurrent == true) Navigator.of(context).pop();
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
    return AlertDialog(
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
                validator: (value) => (value ?? '').trim().isEmpty
                    ? 'Enter a task name.'
                    : null,
              ),
              DropdownButtonFormField<String>(
                value: _category,
                items: categories
                    .map((value) => DropdownMenuItem(
                          value: value,
                          child: Text(value),
                        ))
                    .toList(),
                onChanged: _saving
                    ? null
                    : (value) => setState(() => _category = value),
                decoration: const InputDecoration(labelText: 'Category'),
              ),
              DropdownButtonFormField<String>(
                value: _priority,
                items: priorities
                    .map((value) => DropdownMenuItem(
                          value: value,
                          child: Text(value),
                        ))
                    .toList(),
                onChanged: _saving
                    ? null
                    : (value) => setState(() => _priority = value),
                decoration: const InputDecoration(labelText: 'Priority'),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    _error!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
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
    );
  }
}
