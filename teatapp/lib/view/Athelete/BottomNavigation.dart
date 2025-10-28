import 'package:teatapp/view/Athelete/Find_coach_screen.dart';
import 'package:teatapp/view/Athelete/Home_Page.dart';
import 'package:teatapp/view/Athelete/Player_Profile.dart';
import 'package:teatapp/view/Athelete/Player_result.dart';
import 'package:teatapp/view/Athelete/Profile_Page.dart';
import 'package:teatapp/view/Athelete/Setting_Page.dart';
import 'package:teatapp/view/Athelete/Sports_Page.dart';
import 'package:teatapp/view/Athelete/result.dart';
import 'package:flutter/material.dart';
import 'package:teatapp/view/Coach/Setting_coach.dart';

class NavigationBarExample extends StatefulWidget {
  const NavigationBarExample({super.key});

  @override
  State<NavigationBarExample> createState() => _NavigationBarExampleState();
}

class _NavigationBarExampleState extends State<NavigationBarExample> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    HomePage(),
    FindCoachScreen(),
    Result_page(),
    //Result_Screen(),
    SportsPage(),
    PlayerProfile(),
    SettingPage(),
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
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: "Find Coach",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart_rounded),
            label: "Result",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.sports_cricket_outlined),
            label: "Sports",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }
}
