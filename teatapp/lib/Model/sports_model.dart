import 'package:flutter/material.dart';

/// Model for representing a Sport
class SportModel {
  final IconData icon;
  final String title;
  final String subtitle;
  final String duration;
  final List<String> tags;
  final Color color;

  SportModel({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.duration,
    required this.tags,
    required this.color,
  });
}

/// Model for performance metrics returned from video analysis or sport selection
class PerformanceMetrics {
  final double speed;
  final int postureScore;
  final int injuryRisk;

  PerformanceMetrics({
    required this.speed,
    required this.postureScore,
    required this.injuryRisk,
  });
}

class ReportCard {
  final Color color;
  final IconData icon;
  final String title;
  final int score;
  final String time;
  final String duration;

  const ReportCard({
    required this.color,
    required this.icon,
    required this.title,
    required this.score,
    required this.time,
    required this.duration,
  });
}
