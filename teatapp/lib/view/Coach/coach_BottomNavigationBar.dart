import 'package:teatapp/view/Athelete/Home_Page.dart';
import 'package:teatapp/view/Athelete/Profile_Page.dart';
import 'package:teatapp/view/Athelete/Setting_Page.dart';
import 'package:teatapp/view/Athelete/Sports_Page.dart';
import 'package:teatapp/view/Athelete/result.dart';
import 'package:flutter/material.dart';
import 'package:teatapp/view/Coach/Analytics_overview.dart';
import 'package:teatapp/view/Coach/Coach_home.dart';
import 'package:teatapp/view/Coach/Player.dart';
import 'package:teatapp/view/Coach/Scheduling.dart';
import 'package:teatapp/view/Coach/Setting_coach.dart';

class CoachBottomnavigationbar extends StatefulWidget {
  const CoachBottomnavigationbar({super.key});

  @override
  State<CoachBottomnavigationbar> createState() => _NavigationBarExampleState();
}

class _NavigationBarExampleState extends State<CoachBottomnavigationbar> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    CoachHome(),
    Player(),
    AnalyticsOverview(),
    SessionSchedulingScreen(),
    SettingsScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,

        backgroundColor: Colors.white,
        selectedItemColor: Colors.deepPurpleAccent,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_max_rounded),
            label: "Dashboard",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people_alt_outlined),
            label: "Players",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart_rounded),
            label: "Analytics",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today),
            label: "Schedule",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }
}
