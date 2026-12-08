import 'package:flutter/material.dart';
import 'package:pie_chart/pie_chart.dart';

import 'task_controller.dart';

class TaskDashboardPage extends StatelessWidget {
  const TaskDashboardPage({super.key, required this.controller});

  final TaskController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (controller.status == TaskListStatus.loading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (controller.status == TaskListStatus.failed) {
          return const Scaffold(
            body: Center(child: Text('Could not load tasks.')),
          );
        }
        final summary = controller.summary;
        if (summary.total == 0) {
          return const Scaffold(
            body: Center(child: Text('No tasks available for chart')),
          );
        }
        final categoryMap = summary.byCategory.map(
          (key, value) => MapEntry(key, value.toDouble()),
        );
        final completionMap = {
          'Completed': summary.completed.toDouble(),
          'Incomplete': summary.remaining.toDouble(),
        };
        // Build the two charts side by side
        final categoryChart = PieChart(
          dataMap: categoryMap,
          chartType: ChartType.ring,
          chartRadius: MediaQuery.of(context).size.width / 2.5,
          colorList: const [
            Colors.blue,
            Colors.orange,
            Colors.purple,
            Colors.green,
            Colors.red,
            Colors.cyan,
            Colors.yellow,
            Colors.brown,
          ],
          ringStrokeWidth: 32,
          legendOptions: const LegendOptions(
            legendPosition: LegendPosition.bottom,
          ),
          chartValuesOptions: const ChartValuesOptions(
            showChartValuesInPercentage: true,
            showChartValuesOutside: true,
          ),
        );

        final completionChart = PieChart(
          dataMap: completionMap,
          chartType: ChartType.disc,
          chartRadius: MediaQuery.of(context).size.width / 2.5,
          colorList: const [Colors.green, Colors.grey],
          legendOptions: const LegendOptions(
            legendPosition: LegendPosition.bottom,
          ),
          chartValuesOptions: const ChartValuesOptions(
            showChartValuesInPercentage: true,
            showChartValuesOutside: true,
          ),
        );

        // Use the integrated layout
        return Scaffold(
          appBar: AppBar(
            title: const Text('Dashboard'),
            centerTitle: true,
            backgroundColor: const Color.fromARGB(255, 33, 122, 166),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(child: categoryChart),
                const SizedBox(width: 16),
                Expanded(child: completionChart),
              ],
            ),
          ),
        );
      },
    );
  }
}
