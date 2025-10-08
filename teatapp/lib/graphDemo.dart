import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class AnimatedTeamPerformanceCard extends StatefulWidget {
  const AnimatedTeamPerformanceCard({super.key});

  @override
  State<AnimatedTeamPerformanceCard> createState() =>
      _AnimatedTeamPerformanceCardState();
}

class _AnimatedTeamPerformanceCardState
    extends State<AnimatedTeamPerformanceCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controllergraph;
  late Animation<double> _animationgraph;

  @override
  void initState() {
    super.initState();
    // Smooth fade and curve animation
    _controllergraph = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _animationgraph = CurvedAnimation(
      parent: _controllergraph,
      curve: Curves.easeInOutCubic,
    );
    _controllergraph.forward();
  }

  @override
  void dispose() {
    _controllergraph.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromRGBO(245, 240, 255, 1),
      body: Center(
        child: FadeTransition(
          opacity: _animationgraph,
          child: ScaleTransition(
            scale: _animationgraph,
            child: Container(
              width: 320,
              height: 254,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.purple.withOpacity(0.2),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text(
                        "Team Performance Trends",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      Icon(Icons.trending_up, color: Colors.green, size: 20),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: AnimatedBuilder(
                      animation: _animationgraph,
                      builder: (context, _) {
                        return LineChart(
                          _chartData(_animationgraph.value),
                          duration: const Duration(milliseconds: 800),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  LineChartData _chartData(double progress) {
    final baseSpots = [
      const FlSpot(0, 3.2),
      const FlSpot(1, 3.5),
      const FlSpot(2, 3.1),
      const FlSpot(3, 3.8),
      const FlSpot(4, 4.0),
    ];

    // Scale Y values based on animation progress
    final animatedSpots =
        baseSpots
            .map((e) => FlSpot(e.x, e.y * progress.clamp(0.0, 1.0)))
            .toList();

    return LineChartData(
      minX: 0,
      maxX: 4,
      minY: 0,
      maxY: 6,
      gridData: FlGridData(show: false),
      titlesData: FlTitlesData(
        leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (value, meta) {
              const months = ['Feb', 'Mar', 'Apr', 'May', 'Jun'];
              if (value.toInt() >= 0 && value.toInt() < months.length) {
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    months[value.toInt()],
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
      borderData: FlBorderData(show: false),
      lineBarsData: [
        LineChartBarData(
          spots: animatedSpots,
          isCurved: true,
          barWidth: 3,
          color: const Color.fromRGBO(136, 84, 208, 1),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              colors: [
                const Color.fromRGBO(136, 84, 208, 1).withOpacity(0.4),
                const Color.fromRGBO(136, 84, 208, 1).withOpacity(0.05),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          dotData: FlDotData(show: false),
        ),
      ],
    );
  }
}

void main() {
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AnimatedTeamPerformanceCard(),
    ),
  );
}
