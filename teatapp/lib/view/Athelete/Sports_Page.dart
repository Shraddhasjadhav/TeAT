import 'package:flutter/material.dart';
import 'package:teatapp/Model/sports_model.dart';
import 'package:teatapp/view/Athelete/Home_Page.dart';
import 'package:teatapp/view/Athelete/upload.dart';

class SportsPage extends StatefulWidget {
  const SportsPage({super.key});

  @override
  State<SportsPage> createState() => _SportsPageState();
}

class _SportsPageState extends State<SportsPage>
    with SingleTickerProviderStateMixin {
  final List<SportModel> sportsList = [
    SportModel(
      icon: Icons.directions_run,
      title: "Sprint",
      subtitle: "Speed and acceleration analysis",
      duration: "0 seconds",
      tags: ["Top Speed", "Acceleration", "Form"],
      color: Colors.blueAccent,
    ),
    SportModel(
      icon: Icons.directions_walk,
      title: "Jump",
      subtitle: "Vertical and horizontal jump analysis",
      duration: "0 seconds",
      tags: ["Height", "Power", "Landing"],
      color: Colors.green,
    ),
    SportModel(
      icon: Icons.sports_soccer,
      title: "Football",
      subtitle: "Ball control and movement patterns",
      duration: "0 minutes",
      tags: ["Ball Control", "Agility", "Footwork"],
      color: Colors.orangeAccent,
    ),
    SportModel(
      icon: Icons.sports_cricket,
      title: "Cricket",
      subtitle: "Batting and bowling technique",
      duration: "0 minutes",
      tags: ["Technique", "Timing", "Balance"],
      color: Colors.deepPurple,
    ),
  ];

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildAnimatedCard(int i) {
    return ScaleTransition(
      scale: Tween<double>(begin: 0.9, end: 1).animate(
        CurvedAnimation(
          parent: _controller,
          curve: Interval(i * 0.2, 1, curve: Curves.easeOutBack),
        ),
      ),
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) {
                return PoseDetectorApp();
              },
            ),
          );
        },
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          margin: const EdgeInsets.only(bottom: 20),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                sportsList[i].color.withOpacity(0.8),
                sportsList[i].color.withOpacity(0.4),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: sportsList[i].color.withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 600),
                transitionBuilder:
                    (child, anim) =>
                        RotationTransition(turns: anim, child: child),
                child: Icon(
                  sportsList[i].icon,
                  key: ValueKey(sportsList[i].icon),
                  color: Colors.white,
                  size: 40,
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sportsList[i].title,
                        style: const TextStyle(
                          fontSize: 20,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        sportsList[i].subtitle,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(
                            Icons.timer,
                            size: 16,
                            color: Colors.white70,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            sportsList[i].duration,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                color: Colors.white,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ✅ ADDED SECTION STARTS HERE
  Widget _buildCustomAnalysisCard() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 10, bottom: 30),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x11000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xffede7ff),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.track_changes,
              size: 28,
              color: Colors.deepPurple,
            ),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Custom Analysis",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  "Each sport has specialized analysis algorithms designed to capture the unique movements and metrics that matter most for your performance improvement.",
                  style: TextStyle(fontSize: 14, color: Colors.black54),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(IconData icon, String title, String subtitle) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        margin: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: const Color(0xfff7f7ff),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xffddddff)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x11000000),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, size: 30, color: Colors.deepPurple),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 13, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
  // ✅ ADDED SECTION ENDS HERE

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff9f9ff),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(
          top: 100,
          left: 20,
          right: 20,
          bottom: 30,
        ),
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.emoji_events,
                      size: 55,
                      color: Colors.deepPurple,
                    ),
                    SizedBox(height: 12),
                    Text(
                      "Select Sport",
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      "Choose your sport for specialized analysis",
                      style: TextStyle(fontSize: 15, color: Colors.grey),
                    ),
                    SizedBox(height: 25),
                  ],
                ),
              ),
              Column(
                children: List.generate(
                  sportsList.length,
                  (i) => _buildAnimatedCard(i),
                ),
              ),

              // ✅ Added Custom Analysis + only 2 Stats Cards
              _buildCustomAnalysisCard(),
              const SizedBox(height: 10),
              Row(
                children: [
                  _buildStatCard(Icons.sports, "4+", "Sports Supported"),
                  _buildStatCard(Icons.analytics, "12+", "Analysis Types"),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
