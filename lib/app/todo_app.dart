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
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xff00695c),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xff00695c),
        brightness: Brightness.dark,
      ),
      home: Scaffold(
        body: IndexedStack(
          index: _tab,
          children: [
            TaskListPage(controller: _tasks),
            TaskDashboardPage(controller: _tasks),
            const SettingsPage(),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (index) => setState(() => _tab = index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.checklist_rounded),
              label: 'Tasks',
            ),
            NavigationDestination(
              icon: Icon(Icons.insights_outlined),
              label: 'Overview',
            ),
            NavigationDestination(
              icon: Icon(Icons.info_outline_rounded),
              label: 'About',
            ),
          ],
        ),
      ),
    );
  }
}
