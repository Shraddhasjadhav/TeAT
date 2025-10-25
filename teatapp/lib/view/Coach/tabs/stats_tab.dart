import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:animate_do/animate_do.dart';

class StatsTab extends StatelessWidget {
  const StatsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: FadeInUp(
        from: 20,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Skills Assessment",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Container(
              height: 350,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    spreadRadius: 1,
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: RadarChart(
                  RadarChartData(
                    dataSets: [
                      RadarDataSet(
                        dataEntries: [
                          const RadarEntry(value: 80), // Speed
                          const RadarEntry(value: 92), // Agility
                          const RadarEntry(value: 78), // Accuracy
                          const RadarEntry(value: 88), // Consistency
                          const RadarEntry(value: 75), // Stamina
                          const RadarEntry(value: 85), // Focus
                        ],
                        borderColor: Colors.purple,
                        fillColor: Colors.purple.withOpacity(0.4),
                      ),
                    ],
                    radarBackgroundColor: Colors.transparent,
                    borderData: FlBorderData(show: false),
                    radarBorderData: const BorderSide(
                      color: Colors.transparent,
                    ),
                    //titleCount: 6,
                    getTitle: (index, angle) {
                      const style = TextStyle(
                        color: Colors.black87,
                        fontSize: 14,
                      );
                      switch (index) {
                        case 0:
                          return const RadarChartTitle(text: 'Speed', angle: 0);
                        case 1:
                          return const RadarChartTitle(
                            text: 'Agility',
                            angle: 60,
                          );
                        case 2:
                          return const RadarChartTitle(
                            text: 'Accuracy',
                            angle: 120,
                          );
                        case 3:
                          return const RadarChartTitle(
                            text: 'Consistency',
                            angle: 180,
                          );
                        case 4:
                          return const RadarChartTitle(
                            text: 'Stamina',
                            angle: 240,
                          );
                        case 5:
                          return const RadarChartTitle(
                            text: 'Focus',
                            angle: 300,
                          );
                        default:
                          return const RadarChartTitle(text: '');
                      }
                    },
                    tickCount: 4,
                    ticksTextStyle: const TextStyle(color: Colors.transparent),
                    tickBorderData: const BorderSide(
                      color: Colors.grey,
                      width: 0.5,
                    ),
                    gridBorderData: const BorderSide(
                      color: Colors.grey,
                      width: 0.5,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            // You can add "Individual Metrics" here
          ],
        ),
      ),
    );
  }
}
