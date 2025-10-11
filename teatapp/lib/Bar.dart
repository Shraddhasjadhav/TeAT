import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class MyBarChart extends StatelessWidget {
  const MyBarChart({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weekly Expenses Chart'),
        backgroundColor: Colors.deepPurple.shade300,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: AspectRatio(
          aspectRatio: 1.6,
          child: BarChart(
            // 1. The main data for the chart
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: 20, // The max value on the Y-axis
              // --- Styling and Titles ---
              titlesData: _buildTitles(),
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
              // --- Bar Data ---
              barGroups: _generateBarGroups(),
              // --- Touch Interaction ---
              barTouchData: BarTouchData(
                enabled: true,
                touchTooltipData: BarTouchTooltipData(
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    String weekDay = _getWeekDay(group.x);
                    return BarTooltipItem(
                      '$weekDay\n',
                      const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                      children: <TextSpan>[
                        TextSpan(
                          text: (rod.toY - 1).toString(),
                          style: const TextStyle(
                            color: Colors.yellow,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // 2. Function to generate the list of bars
  List<BarChartGroupData> _generateBarGroups() {
    return [
      _makeGroupData(0, 5), // Mon
      _makeGroupData(1, 12), // Tue
      _makeGroupData(2, 8), // Wed
      _makeGroupData(3, 11), // Thu
      _makeGroupData(4, 15), // Fri
      _makeGroupData(5, 6), // Sat
      _makeGroupData(6, 7), // Sun
    ];
  }

  // 3. Helper function to create a single bar group
  BarChartGroupData _makeGroupData(int x, double y) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y, // The value (height) of the bar
          color: Colors.deepPurple,
          width: 22,
          borderRadius: BorderRadius.circular(6),
        ),
      ],
    );
  }

  // 4. Function to configure the titles on the axes
  FlTitlesData _buildTitles() {
    return FlTitlesData(
      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          getTitlesWidget: (double value, TitleMeta meta) {
            return SideTitleWidget(
              axisSide: meta.axisSide,
              space: 4.0,
              child: Text(_getWeekDay(value.toInt())),
            );
          },
          reservedSize: 32,
        ),
      ),
      leftTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 40,
          getTitlesWidget: (double value, TitleMeta meta) {
            if (value % 5 == 0) {
              // Show titles at intervals of 5
              return Text(
                '${value.toInt()}',
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              );
            }
            return const Text('');
          },
        ),
      ),
    );
  }

  // Helper to get weekday string from index
  String _getWeekDay(int value) {
    switch (value) {
      case 0:
        return 'Mo';
      case 1:
        return 'Tu';
      case 2:
        return 'We';
      case 3:
        return 'Th';
      case 4:
        return 'Fr';
      case 5:
        return 'Sa';
      case 6:
        return 'Su';
      default:
        return '';
    }
  }
}
