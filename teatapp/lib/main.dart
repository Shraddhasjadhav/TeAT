import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:teatapp/Bar.dart';
import 'package:teatapp/view/Admin/BottomNavigation_Admin.dart';
import 'package:teatapp/view/Athelete/BottomNavigation.dart';
import 'package:teatapp/view/Athelete/LoginScreen.dart';
import 'package:teatapp/view/Athelete/splash.dart';
import 'package:teatapp/view/Coach/Analytics_overview.dart';
import 'package:teatapp/view/Coach/Analytics_performance.dart';
import 'package:teatapp/view/Coach/Scheduling.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: FirebaseOptions(
      apiKey: "AIzaSyAW2Lcd5uvbx9_YcI8eOhcoNnqtt5cfk2g",
      appId: "1:225018368071:android:7f6cec1d2b166c54cca162",
      messagingSenderId: "225018368071",
      projectId: "flutterapp-fca85",
    ),
  );
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(title: "TeAt", home: AnimatedSplashScreen());
  }
}
