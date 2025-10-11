import 'package:flutter/material.dart';

class AnalyticsStat {
  final String title;
  final String value;
  final String change;
  final IconData icon;
  final Color color;

  AnalyticsStat({
    required this.title,
    required this.value,
    required this.change,
    required this.icon,
    required this.color,
  });
}
