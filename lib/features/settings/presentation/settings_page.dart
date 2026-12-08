import 'package:flutter/material.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text('ToDoApp', style: theme.textTheme.headlineSmall),
                const SizedBox(height: 12),
                const Text(
                  'Capture tasks, sort them by priority, and review progress in Overview.',
                ),
                const SizedBox(height: 24),
                Text('Appearance', style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),
                const Text('Light and dark mode follow your device setting.'),
                const SizedBox(height: 24),
                Text('Notifications', style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),
                const Text(
                  'Manage notification permission in your device settings. Task due dates and reminders are not part of this app.',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
