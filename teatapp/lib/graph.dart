import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class ModernGraphUI extends StatelessWidget {
  const ModernGraphUI({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "Performance Overview",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        elevation: 2,
        backgroundColor: Colors.indigo,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              colors: [
                Color.fromRGBO(245, 245, 255, 1),
                Color.fromRGBO(250, 250, 255, 1),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.indigo.withOpacity(0.15),
                blurRadius: 10,
                spreadRadius: 3,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: LineChart(_mainData()),
          ),
        ),
      ),
    );
  }

  LineChartData _mainData() {
    return LineChartData(
      minX: 0,
      maxX: 6,
      minY: 0,
      maxY: 10,
      gridData: FlGridData(
        show: true,
        drawVerticalLine: true,
        horizontalInterval: 2,
        verticalInterval: 1,
        getDrawingHorizontalLine: (value) {
          return FlLine(color: Colors.indigo.withOpacity(0.1), strokeWidth: 1);
        },
        getDrawingVerticalLine: (value) {
          return FlLine(color: Colors.indigo.withOpacity(0.1), strokeWidth: 1);
        },
      ),
      borderData: FlBorderData(
        show: true,
        border: Border.all(color: Colors.indigo.withOpacity(0.3)),
      ),
      titlesData: FlTitlesData(
        bottomTitles: AxisTitles(
          axisNameWidget: const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
              "Days of Week",
              style: TextStyle(
                color: Colors.indigo,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 40,
            getTitlesWidget: (value, meta) {
              const labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
              if (value.toInt() < labels.length) {
                return Text(
                  labels[value.toInt()],
                  style: const TextStyle(color: Colors.indigo, fontSize: 12),
                );
              }
              return const Text('');
            },
          ),
        ),
        leftTitles: AxisTitles(
          axisNameWidget: const Padding(
            padding: EdgeInsets.only(right: 8),
            child: Text(
              "Score",
              style: TextStyle(
                color: Colors.indigo,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 40,
            getTitlesWidget: (value, meta) {
              return Text(
                value.toInt().toString(),
                style: const TextStyle(color: Colors.indigo, fontSize: 12),
              );
            },
          ),
        ),
      ),
      lineBarsData: [
        LineChartBarData(
          spots: const [
            FlSpot(0, 3),
            FlSpot(1, 4),
            FlSpot(2, 6),
            FlSpot(3, 5),
            FlSpot(4, 7),
            FlSpot(5, 6.5),
            FlSpot(6, 8),
          ],
          isCurved: true,
          barWidth: 4,
          gradient: const LinearGradient(
            colors: [
              Color.fromRGBO(79, 70, 229, 1),
              Color.fromRGBO(181, 93, 221, 1),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              colors: [
                const Color.fromRGBO(79, 70, 229, 1).withOpacity(0.25),
                const Color.fromRGBO(181, 93, 221, 1).withOpacity(0.05),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          dotData: FlDotData(
            show: true,
            getDotPainter:
                (spot, percent, barData, index) => FlDotCirclePainter(
                  radius: 4,
                  color: Colors.white,
                  strokeWidth: 3,
                  strokeColor: Colors.indigo,
                ),
          ),
        ),
      ],
    );
  }
}
