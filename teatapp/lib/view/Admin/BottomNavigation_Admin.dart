import 'package:teatapp/view/Admin/Admin_Setting.dart';
import 'package:teatapp/view/Admin/Admin_User_Page.dart';
import 'package:teatapp/view/Admin/Analytics_Page.dart';
import 'package:teatapp/view/Admin/Assesment_monitaring.dart';
import 'package:teatapp/view/Admin/Coach_Manage.dart';
import 'package:teatapp/view/Admin/Player_Performance.dart';
import 'package:teatapp/view/Admin/Reports_Feedback_page.dart';
import 'package:teatapp/view/Admin/dashboard_page.dart';
import 'package:flutter/material.dart';

class NavigationBarAdmin extends StatefulWidget {
  const NavigationBarAdmin({super.key});

  @override
  State<NavigationBarAdmin> createState() => _NavigationBarAdminState();
}

class _NavigationBarAdminState extends State<NavigationBarAdmin> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    DashboardPage(),
    AdminUserPage(),
    CoachManage(),
    PlayerPerformancePage(),
    AssessmentMonitoringPage(),
    AnalyticsInsightsPage(),
    ReportsFeedbackPage(),
    SystemSettingsPage(),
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

      bottomNavigationBar: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: MediaQuery.of(context).size.width * 1.5, // allows scrolling
          child: BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: _onItemTapped,

            backgroundColor: Colors.white,
            selectedItemColor: Colors.deepPurpleAccent,
            unselectedItemColor: Colors.grey,
            showUnselectedLabels: true,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.dashboard_outlined),
                label: "Dashboard",
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.group_outlined),
                label: "User",
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.group_add_outlined),
                label: "Coaches",
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.trending_up_outlined),
                label: "Players",
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.assessment_outlined),
                label: "Assessment",
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.bar_chart_outlined),
                label: "Analytics",
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.chat_bubble_outline),
                label: "Feedback",
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.settings),
                label: "Setting",
              ),
            ],
          ),
        ),
      ),
    );
  }
}
