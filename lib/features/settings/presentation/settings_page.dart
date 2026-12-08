import 'package:flutter/material.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Testing'),
        backgroundColor: const Color.fromARGB(255, 33, 122, 166),
      ),
      body: const Center(child: Text('just a testing app')),
    );
  }
}
