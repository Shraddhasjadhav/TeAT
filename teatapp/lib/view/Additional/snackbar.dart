import 'package:flutter/material.dart';

class Snackbarcls {
  static showSnackBar(
    BuildContext context,
    String message, {
    Color bgcolor = Colors.green,
  }) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message), backgroundColor: bgcolor));
  }
}
