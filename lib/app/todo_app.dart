import 'package:flutter/material.dart';

import '../features/settings/presentation/settings_page.dart';
import '../features/tasks/domain/task_repository.dart';
import '../features/tasks/presentation/task_controller.dart';
import '../features/tasks/presentation/task_dashboard_page.dart';
import '../features/tasks/presentation/task_list_page.dart';

class TodoApp extends StatefulWidget {
  const TodoApp({super.key, required this.repository});

  final TaskRepository repository;

  @override
  State<TodoApp> createState() => _TodoAppState();
}

class _TodoAppState extends State<TodoApp> {
  late final _tasks = TaskController(widget.repository);
  int _tab = 0;

  @override
  void dispose() {
    _tasks.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ToDo App',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: Scaffold(
        body: IndexedStack(
          index: _tab,
          children: [
            TaskListPage(controller: _tasks),
            TaskDashboardPage(controller: _tasks),
            const SettingsPage(),
          ],
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _tab,
          onTap: (index) => setState(() => _tab = index),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings),
              label: 'Setting',
            ),
          ],
        ),
      ),
    );
  }
}
