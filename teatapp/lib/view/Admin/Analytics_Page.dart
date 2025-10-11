import 'package:flutter/material.dart';
import 'package:teatapp/Model/Analytics_model.dart';

class AnalyticsInsightsPage extends StatelessWidget {
  const AnalyticsInsightsPage({super.key});

  // Dummy data list using the model class
  List<AnalyticsStat> get analyticsStats => [
    AnalyticsStat(
      title: "Total Active Users",
      value: "2,847",
      change: "+12.5%",
      icon: Icons.person,
      color: Colors.purple.shade700,
    ),
    AnalyticsStat(
      title: "Daily Sessions",
      value: "487",
      change: "+8.3%",
      icon: Icons.show_chart,
      color: Colors.purple.shade700,
    ),
    AnalyticsStat(
      title: "Avg Session Time",
      value: "24m",
      change: "+5.2%",
      icon: Icons.schedule,
      color: Colors.purple.shade700,
    ),
    AnalyticsStat(
      title: "Growth Rate",
      value: "18.7%",
      change: "+2.1%",
      icon: Icons.trending_up,
      color: Colors.purple.shade700,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF6200EA), // Purple background
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Analytics & Insights",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),

                // All boxes in a single column
                Column(
                  children:
                      analyticsStats
                          .map(
                            (stat) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: buildStatCard(stat),
                            ),
                          )
                          .toList(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildStatCard(AnalyticsStat stat) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title and Icon Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  stat.title,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black87,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: stat.color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.all(6),
                child: Icon(stat.icon, color: stat.color, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            stat.value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            stat.change,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.green,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
