import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path/path.dart';
import 'package:teatapp/view/Athelete/chat.dart';

class CoachDashboard extends StatefulWidget {
  String name;
  String specialty;
  String experience;
  String athletes;
  String rating;
  String price;
  bool available;
  String email;
  String id;

  CoachDashboard({
    super.key,
    required this.name,
    required this.specialty,
    required this.experience,
    required this.athletes,
    required this.rating,
    required this.price,
    required this.available,
    required this.email,
    required this.id,
  });

  static List<Map<String, dynamic>> coach = [];

  FirebaseFirestore _firebaseFirestore = FirebaseFirestore.instance;
  FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  _get() async {
    QuerySnapshot<Map<String, dynamic>> data =
        await _firebaseFirestore.collection("Coach").get();
    for (var ele in data.docs) {
      if (email == ele.data()["Email"]) {
        coach.add(ele.data());
        id = ele.id;
      }
    }
  }

  @override
  State<CoachDashboard> createState() => _CoachDashboardState(id: id);

  static Widget _infoItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey),
        const SizedBox(width: 5),
        Text(text, style: GoogleFonts.poppins(fontSize: 12)),
      ],
    );
  }

  static Widget _actionButton_call(IconData icon, String text, Color color) {
    return ElevatedButton.icon(
      onPressed: () {},
      icon: Icon(icon, size: 16),
      label: Text(text, style: GoogleFonts.poppins(fontSize: 12)),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
    );
  }

  static Widget _actionButton_videocall({
    required IconData icon,
    required String text,
    required Color color,
    required String selectedUserId,
    required String currentUserId,
  }) {
    return ElevatedButton.icon(
      onPressed: () {},
      icon: Icon(icon, size: 16),
      label: Text(text, style: GoogleFonts.poppins(fontSize: 12)),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
    );
  }

  static Widget _actionButton_message({
    required IconData icon,
    required String text,
    required Color color,
    required BuildContext context,
    required String selectedUserId,
    required String currentUserId,
  }) {
    return ElevatedButton.icon(
      onPressed: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) {
              return ChatPage(
                selectedUserId: selectedUserId,
                currentUserId: currentUserId,
                data: coach[0],
                currentUserName: coach[0]["Name"],
              );
            },
          ),
        );
      },
      icon: Icon(icon, size: 16),
      label: Text(text, style: GoogleFonts.poppins(fontSize: 12)),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
    );
  }

  static Widget _progressBox(
    String title,
    String value,
    String from,
    String change,
    bool positive,
  ) {
    return Container(
      width: 150,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: Colors.grey[700],
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            from,
            style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey),
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              Icon(
                positive ? Icons.arrow_upward : Icons.arrow_downward,
                color: positive ? Colors.green : Colors.red,
                size: 14,
              ),
              Text(
                change,
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: positive ? Colors.green : Colors.red,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static Widget _programCard(
    String title,
    String level,
    String desc,
    double progress,
  ) {
    Color color;
    switch (level) {
      case "Advanced":
        color = Colors.redAccent;
        break;
      case "Intermediate":
        color = Colors.amber;
        break;
      default:
        color = Colors.green;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  level,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: color,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          Text(
            desc,
            style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            backgroundColor: Colors.grey.shade200,
            color: Colors.blueAccent,
            borderRadius: BorderRadius.circular(10),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _infoItem(Icons.access_time, "8 weeks"),
              _infoItem(Icons.calendar_today, "Next: Tomorrow, 10 AM"),
            ],
          ),
        ],
      ),
    );
  }
}

class _CoachDashboardState extends State<CoachDashboard> {
  String id;
  _CoachDashboardState({required this.id});

  @override
  void initState() {
    super.initState();
    widget._get(); // 🔹 Fetch coach data before building UI
  }

  FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  @override
  Widget build(BuildContext context) {
    log("$id");
    return Scaffold(
      backgroundColor: const Color(0xfff6f8fc),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          "Coach Dashboard",
          style: GoogleFonts.poppins(
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Profile Section
            _buildProfileCard(
              context,
              name: widget.name,
              id: widget.id,

              experience: widget.experience,
              expert: widget.specialty,
            ),
            const SizedBox(height: 20),

            // Progress Section
            _buildProgressCard(),
            const SizedBox(height: 20),

            // Training Programs Section
            _buildProgramsList(),
          ],
        ),
      ),
    );
  }

  // 🧑‍🏫 Profile Card
  Widget _buildProfileCard(
    BuildContext context, {
    required name,
    required String id,
    required String expert,
    required String experience,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 35,
                backgroundImage: AssetImage("assets/Images/Logo.jpg"),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      expert,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.blueAccent,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 16),
                        const SizedBox(width: 3),
                        Text("5.0", style: GoogleFonts.poppins(fontSize: 12)),
                        const SizedBox(width: 10),
                        const Icon(Icons.people, size: 16, color: Colors.grey),
                        const SizedBox(width: 3),
                        Text(
                          "14 Athletes",
                          style: GoogleFonts.poppins(fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CoachDashboard._infoItem(
                Icons.calendar_today,
                "${experience} years exp.",
              ),
              CoachDashboard._infoItem(Icons.location_on, "Los Angeles, CA"),
            ],
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              "Certifications",
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: const [
              Chip(label: Text("CSCS")),
              Chip(label: Text("NSCA-CPT")),
              Chip(label: Text("Sports Nutrition")),
              Chip(label: Text("PhD Kinesiology")),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              CoachDashboard._actionButton_message(
                icon: Icons.message,
                text: "Message",
                color: Color.fromARGB(255, 178, 242, 250),
                context: context,
                selectedUserId: id ?? "",
                currentUserId: _firebaseAuth.currentUser!.uid ?? "",
              ),
              CoachDashboard._actionButton_call(
                Icons.call,
                "Call",
                const Color.fromARGB(255, 170, 182, 249),
              ),
              CoachDashboard._actionButton_videocall(
                icon: Icons.videocam,
                text: "Video",
                color: const Color.fromARGB(255, 239, 174, 251),
                currentUserId: _firebaseAuth.currentUser!.uid ?? "",
                selectedUserId: id ?? "",
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 📊 Progress Section
  Widget _buildProgressCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4E3FFF), Color(0xFF6E8BFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Your Progress Under Coach",
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              CoachDashboard._progressBox(
                "Speed",
                "28.5 km/h",
                "from 26.2 km/h",
                "+8.8%",
                true,
              ),
              CoachDashboard._progressBox(
                "Endurance",
                "87/100",
                "from 79/100",
                "+10.1%",
                true,
              ),
              CoachDashboard._progressBox(
                "Strength",
                "92/100",
                "from 85/100",
                "+8.2%",
                true,
              ),
              CoachDashboard._progressBox(
                "Recovery Time",
                "18 hrs",
                "from 24 hrs",
                "-25%",
                false,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white12,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              "Training Duration\n3 months • 24 sessions completed",
              style: GoogleFonts.poppins(color: Colors.white, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  // 🏋️ Training Programs
  Widget _buildProgramsList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Active Training Programs",
          style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        Column(
          children: [
            CoachDashboard._programCard(
              "Speed & Agility Mastery",
              "Advanced",
              "Enhance explosive power and quick directional changes",
              0.65,
            ),
            CoachDashboard._programCard(
              "Strength Foundation",
              "Intermediate",
              "Build core strength and muscle endurance",
              0.42,
            ),
            CoachDashboard._programCard(
              "Recovery & Mobility",
              "Beginner",
              "Prevent injuries and optimize recovery time",
              0.88,
            ),
          ],
        ),
      ],
    );
  }
}
