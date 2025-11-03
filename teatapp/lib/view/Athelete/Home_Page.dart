import 'dart:async';
import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:teatapp/view/Athelete/ChatBot.dart';
import 'package:teatapp/view/Athelete/Sports_Page.dart';
import 'package:teatapp/view/Athelete/result.dart';
import 'package:teatapp/view/Athelete/upload.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  final FirebaseFirestore _firebaseFirestore = FirebaseFirestore.instance;
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final List<Color> gradientColors = [
    const Color.fromRGBO(38, 1, 243, 1),
    const Color.fromRGBO(23, 1, 223, 1),
    const Color.fromRGBO(136, 2, 224, 1),
    const Color.fromRGBO(231, 3, 220, 0.702),
  ];
  List<Map<String, dynamic>> playerData = [];

  _getData() async {
    // Use a temporary list to avoid multiple setStates
    List<Map<String, dynamic>> tempPlayerData = [];
    try {
      QuerySnapshot<Map<String, dynamic>> data_player =
          await _firebaseFirestore.collection("Player").get();

      if (_firebaseAuth.currentUser != null) {
        for (var ele in data_player.docs) {
          if (_firebaseAuth.currentUser!.email == ele.data()["Email"]) {
            tempPlayerData.add(ele.data());
            break;
          }
        }
      }

      if (mounted) {
        setState(() {
          playerData = tempPlayerData;
        });
      }
    } catch (e) {
      log("Error fetching player data: $e");
    }
  }

  double speed = 0;
  int postureScore = 0;
  int injuryRisk = 0;

  late AnimationController _controller;
  late Animation<double> fadeIn;
  late Animation<double> scaleAnim;

  int currentGradientIndex = 0;
  late Timer gradientTimer;

  @override
  void initState() {
    super.initState();
    _getData();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    fadeIn = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic),
    );
    scaleAnim = Tween<double>(
      begin: 0.9,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));

    _controller.forward();

    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        setState(() {
          speed = 18.2;
          postureScore = 92;
          injuryRisk = 8;
        });
      }
    });

    gradientTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (mounted) {
        setState(() {
          currentGradientIndex =
              (currentGradientIndex + 1) % (gradientColors.length - 1);
        });
      }
    });
  }

  @override
  void dispose() {
    gradientTimer.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ⭐️ Critical Fix: Check for empty data *before* trying to access it.
    // Display a centered loading indicator.
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5FF),
      body:
          playerData.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : Stack(
                children: [
                  // 🌈 Animated Gradient Background
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 2000),
                    curve: Curves.easeInOut,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          gradientColors[currentGradientIndex],
                          gradientColors[(currentGradientIndex + 1) %
                              gradientColors.length],
                        ],
                      ),
                      borderRadius: const BorderRadius.only(
                        bottomRight: Radius.circular(150),
                      ),
                    ),
                  ),

                  FadeTransition(
                    opacity: fadeIn,
                    child: ScaleTransition(
                      scale: scaleAnim,
                      child: Padding(
                        padding: EdgeInsets.only(
                          top: MediaQuery.of(context).padding.top + 20,
                          left: 20,
                          right: 20,
                          bottom: 90,
                        ),
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // 👋 Header
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            // ⭐️ Fix: Correct null-coalescing
                                            "Hey ${playerData[0]["Name"] ?? 'Player'}",
                                            style: GoogleFonts.quicksand(
                                              fontSize: 40,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          const Icon(
                                            Icons.waving_hand,
                                            color: Colors.orangeAccent,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        "Ready to analyze your performance?",
                                        style: GoogleFonts.quicksand(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white70,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const CircleAvatar(
                                    radius: 24,
                                    backgroundColor: Colors.white24,
                                    child: Icon(
                                      Icons.emoji_events,
                                      color: Colors.white,
                                      size: 26,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 30),

                              // 🎥 Upload Video Button
                              Center(
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 700),
                                  curve: Curves.easeOutBack,
                                  height: 100,
                                  width: 360,
                                  child: FloatingActionButton.extended(
                                    heroTag: "uploadFAB",
                                    backgroundColor: Colors.white.withOpacity(
                                      0.9,
                                    ),
                                    elevation: 10,
                                    onPressed: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder:
                                              (context) =>
                                                  const PoseDetectorApp(),
                                        ),
                                      );
                                    },
                                    icon: const Icon(
                                      Icons.file_upload_outlined,
                                      color: Colors.deepPurple,
                                      size: 45,
                                    ),
                                    label: Text(
                                      "Upload Video for Analysis",
                                      style: GoogleFonts.quicksand(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.deepPurple,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 30),

                              Text(
                                "Performance Summary",
                                style: GoogleFonts.quicksand(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 18),

                              // 📊 Performance Summary Cards
                              AnimatedOpacity(
                                opacity: speed > 0 ? 1 : 0,
                                duration: const Duration(milliseconds: 800),
                                child: Column(
                                  children: [
                                    buildSummaryCard(
                                      icon: Icons.speed,
                                      label: "Speed Analysis",
                                      value: "${speed.toStringAsFixed(1)} km/h",
                                      color: Colors.greenAccent,
                                      percentageChange:
                                          "${(speed / 20 * 100).toStringAsFixed(0)}%",
                                    ),
                                    const SizedBox(height: 10),
                                    buildSummaryCard(
                                      icon: Icons.show_chart,
                                      label: "Posture Score",
                                      value: "$postureScore/100",
                                      color: Colors.blueAccent,
                                      percentageChange: "$postureScore%",
                                    ),
                                    const SizedBox(height: 10),
                                    buildSummaryCard(
                                      icon: Icons.shield,
                                      label: "Injury Risk",
                                      value: "$injuryRisk%",
                                      color: Colors.pinkAccent,
                                      percentageChange: "$injuryRisk%",
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 30),
                              Text(
                                "Quick Actions",
                                style: GoogleFonts.quicksand(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 14),

                              // ⚡ Quick Actions
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  buildActionButton(
                                    icon: Icons.play_circle_outline,
                                    label: "Sport Tests",
                                    onPressed: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder:
                                              (context) => const SportsPage(),
                                        ),
                                      );
                                    },
                                  ),
                                  buildActionButton(
                                    icon: Icons.calendar_month,
                                    label: "View Results",
                                    onPressed: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (context) => Result_page(),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(height: 30),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      floatingActionButton: FloatingActionButton(
        heroTag: "bottomFAB",
        backgroundColor: Colors.white70,
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) {
                return ChatBotPage();
              },
            ),
          );
        },
        child: const Icon(Icons.android_outlined, color: Colors.deepPurple),
      ),
    );
  }

  // 📊 Summary Card Widget
  Widget buildSummaryCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required String percentageChange,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white24, width: 1),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.4),
            blurRadius: 10,
            spreadRadius: 1,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color,
            child: Icon(icon, color: Colors.white),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.quicksand(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: GoogleFonts.quicksand(
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
          Text(
            percentageChange,
            style: GoogleFonts.quicksand(
              color:
                  percentageChange.startsWith('-')
                      ? Colors.redAccent
                      : Colors.lightGreenAccent,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // ⚡ Quick Action Button Widget
  Widget buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return AnimatedScale(
      duration: const Duration(milliseconds: 300),
      scale: 1,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white.withOpacity(0.85),
          minimumSize: const Size(160, 90),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Colors.white, width: 1.5),
          ),
          elevation: 10,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.deepPurple, size: 30),
            const SizedBox(height: 8),
            Text(
              label,
              style: GoogleFonts.quicksand(
                color: Colors.deepPurple,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
