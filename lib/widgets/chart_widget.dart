import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../models/expense.dart';

class ChartWidget extends StatelessWidget {
  final List<Expense> expenses;
  const ChartWidget({super.key, required this.expenses});

  @override
  Widget build(BuildContext context) {
    if (expenses.isEmpty) {
      return const Center(child: Text('No expenses to show'));
    }

    // aggregate totals per category
    final Map<String, double> totals = {};
    for (var e in expenses) {
      totals[e.category] = (totals[e.category] ?? 0) + e.amount;
    }

    final categories = totals.keys.toList();
    final values = totals.values.toList();

    // choose colors from material primaries
    final colors = List.generate(categories.length,
        (i) => Colors.primaries[i % Colors.primaries.length].shade400);

    final sections = List.generate(categories.length, (i) {
      final value = values[i];
      final percent = value / (values.fold(0.0, (a, b) => a + b));
      return PieChartSectionData(
        color: colors[i],
        value: value,
        title: '${categories[i]}\n${percent * 100.0 < 6 ? '' : value.toStringAsFixed(0)}',
        radius: 48,
        titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
      );
    });

    return PieChart(
      PieChartData(
        sections: sections,
        centerSpaceRadius: 26,
        sectionsSpace: 4,
        pieTouchData: PieTouchData(enabled: true),
      ),
    );
  }
}
