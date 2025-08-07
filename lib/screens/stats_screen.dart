import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/todo.dart';
import '../providers/todo_provider.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistics'),
      ),
      body: Consumer<TodoProvider>(
        builder: (context, todoProvider, child) {
          final todosByCategory = todoProvider.todosByCategory;
          final todosByWeek = todoProvider.todosByWeek;
          final todosByMonth = todoProvider.todosByMonth;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSectionTitle(context, 'Category-wise To-Dos'),
                SizedBox(
                  height: 250,
                  child: PieChart(
                    PieChartData(
                      sections: todosByCategory.entries
                          .where((entry) => entry.value > 0)
                          .map((entry) {
                            return PieChartSectionData(
                              color: _getCategoryColor(entry.key),
                              value: entry.value.toDouble(),
                              title: entry.value.toString(),
                              radius: 80,
                              titleStyle: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            );
                          }).toList(),
                      sectionsSpace: 2,
                      centerSpaceRadius: 40,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _buildLegend(context, todosByCategory),
                const Divider(height: 32),

                _buildSectionTitle(context, 'Weekly To-Dos'),
                SizedBox(
                  height: 250,
                  child: BarChart(
                    BarChartData(
                      barGroups: todosByWeek.entries
                          .map((entry) => BarChartGroupData(
                                x: entry.key,
                                barRods: [
                                  BarChartRodData(
                                    toY: entry.value.toDouble(),
                                    color: Theme.of(context).colorScheme.primary,
                                    width: 16,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ],
                              ))
                          .toList(),
                      titlesData: FlTitlesData(
                        show: true,
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              switch (value.toInt()) {
                                case 1: return const Text('Mon');
                                case 2: return const Text('Tue');
                                case 3: return const Text('Wed');
                                case 4: return const Text('Thu');
                                case 5: return const Text('Fri');
                                case 6: return const Text('Sat');
                                case 7: return const Text('Sun');
                                default: return const Text('');
                              }
                            },
                          ),
                        ),
                        leftTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      gridData: const FlGridData(show: false),
                      alignment: BarChartAlignment.spaceAround,
                      maxY: (todosByWeek.values.isNotEmpty
                          ? todosByWeek.values.reduce(
                                (value, element) => value > element ? value : element,
                              )
                          : 1)
                          .toDouble() *
                          1.2,
                    ),
                  ),
                ),
                const Divider(height: 32),

                _buildSectionTitle(context, 'Monthly To-Dos'),
                SizedBox(
                  height: 250,
                  child: BarChart(
                    BarChartData(
                      barGroups: todosByMonth.entries
                          .map((entry) => BarChartGroupData(
                                x: entry.key,
                                barRods: [
                                  BarChartRodData(
                                    toY: entry.value.toDouble(),
                                    color: Theme.of(context).colorScheme.secondary,
                                    width: 8,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ],
                              ))
                          .toList(),
                      titlesData: FlTitlesData(
                        show: true,
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              if (value % 5 == 0) {
                                return Text(value.toInt().toString());
                              }
                              return const Text('');
                            },
                          ),
                        ),
                        leftTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      gridData: const FlGridData(show: false),
                      alignment: BarChartAlignment.spaceAround,
                      maxY: (todosByMonth.values.isNotEmpty
                          ? todosByMonth.values.reduce(
                                (value, element) => value > element ? value : element,
                              )
                          : 1)
                          .toDouble() *
                          1.2,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge,
      ),
    );
  }

  Widget _buildLegend(BuildContext context, Map<TodoCategory, int> todosByCategory) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: todosByCategory.entries
          .where((entry) => entry.value > 0)
          .map((entry) {
            return Row(
              children: [
                Container(
                  width: 16,
                  height: 16,
                  color: _getCategoryColor(entry.key),
                  margin: const EdgeInsets.only(right: 8),
                ),
                Text(
                  '${entry.key.toString().split('.').last} (${entry.value})',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            );
          }).toList(),
    );
  }

  Color _getCategoryColor(TodoCategory category) {
    switch (category) {
      case TodoCategory.work:
        return Colors.blue;
      case TodoCategory.personal:
        return Colors.green;
      case TodoCategory.shopping:
        return Colors.orange;
      case TodoCategory.health:
        return Colors.red;
      case TodoCategory.others:
        return Colors.purple;
    }
  }
}