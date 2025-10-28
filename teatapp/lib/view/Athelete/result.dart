import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/services.dart';

// ML & Analysis
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'package:permission_handler/permission_handler.dart';

// Video File Packages
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
// Assuming 'teatapp' is your project name
import 'package:teatapp/Model/result_player.dart';
import 'package:teatapp/view/Athelete/Home_Page.dart';
import 'package:teatapp/view/Athelete/upload.dart';
import 'package:video_player/video_player.dart';
// --- FIX: Import with a prefix to avoid conflict ---
import 'package:video_thumbnail/video_thumbnail.dart' as video_thumb;

// Live Camera Packages
import 'package:camera/camera.dart';

// Note: This enum wasn't used in the logic, but it's good practice
enum AnalysisType { general, squat, bicepCurl, cricketBowl }

class Result_page extends StatefulWidget {
  const Result_page({super.key});

  @override
  State<Result_page> createState() => _Result_pageState();
}

class _Result_pageState extends State<Result_page>
    with TickerProviderStateMixin {
  final FirebaseFirestore _firebaseFirestore = FirebaseFirestore.instance;
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  late AnimationController _chartController;
  late AnimationController _headerController;
  late AnimationController _metricsController;

  late Animation<double> _chartAnim;
  late Animation<double> _headerFade;
  late Animation<double> _metricsFade;

  // Data lists
  List<Map<String, dynamic>> bicepCurl_Type_List = [];
  List<Map<String, dynamic>> cricket_Type_List = [];
  List<Map<String, dynamic>> general_Type_List = [];
  List<Map<String, dynamic>> squrt_Type_List = [];

  // This will hold the detected sport type
  // Default value

  @override
  void initState() {
    super.initState();
    _getData();

    _chartController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _chartAnim = CurvedAnimation(
      parent: _chartController,
      curve: Curves.elasticOut,
    );

    _headerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _headerFade = CurvedAnimation(
      parent: _headerController,
      curve: Curves.easeOut,
    );

    _metricsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _metricsFade = CurvedAnimation(
      parent: _metricsController,
      curve: Curves.easeInOut,
    );

    // Staggered animations
    Future.delayed(const Duration(milliseconds: 300), () {
      _headerController.forward();
      Future.delayed(const Duration(milliseconds: 300), () {
        _metricsController.forward();
        _chartController.forward();
      });
    });
  }

  @override
  void dispose() {
    _chartController.dispose();
    _headerController.dispose();
    _metricsController.dispose();
    super.dispose();
  }

  _getData() async {
    log("Fetching data...");
    final currentUserUid = _firebaseAuth.currentUser!.uid;

    // Fetch all data concurrently
    final results = await Future.wait([
      _firebaseFirestore
          .collection("Result")
          .doc("Type")
          .collection("bicep")
          .where("id", isEqualTo: currentUserUid)
          .get(),
      _firebaseFirestore
          .collection("Result")
          .doc("Type")
          .collection("Cricket")
          .where("id", isEqualTo: currentUserUid)
          .get(),
      _firebaseFirestore
          .collection("Result")
          .doc("Type")
          .collection("general")
          .where("id", isEqualTo: currentUserUid)
          .get(),
      _firebaseFirestore
          .collection("Result")
          .doc("Type")
          .collection("squrt")
          .where("id", isEqualTo: currentUserUid)
          .get(),
    ]);

    // Clear lists before adding new data
    bicepCurl_Type_List.clear();
    cricket_Type_List.clear();
    general_Type_List.clear();
    squrt_Type_List.clear();

    // Assign data
    final bicepData = results[0] as QuerySnapshot<Map<String, dynamic>>;
    final cricketData = results[1] as QuerySnapshot<Map<String, dynamic>>;
    final generalData = results[2] as QuerySnapshot<Map<String, dynamic>>;
    final squrtData = results[3] as QuerySnapshot<Map<String, dynamic>>;

    setState(() {
      for (var ele in bicepData.docs) {
        bicepCurl_Type_List.add(ele.data());
      }
      for (var ele in cricketData.docs) {
        cricket_Type_List.add(ele.data());
      }
      for (var ele in generalData.docs) {
        general_Type_List.add(ele.data());
      }
      for (var ele in squrtData.docs) {
        squrt_Type_List.add(ele.data());
      }
    });

    // Detect the sport type automatically (prioritizing squat)
  }

  // Header widget
  Widget _buildHeader() {
    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Analysis Results",
              style: GoogleFonts.quicksand(
                fontSize: 35,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              "Your performance breakdown",
              style: GoogleFonts.quicksand(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const Spacer(),
        _circleIcon(Icons.ios_share),
        const SizedBox(width: 10),
        _circleIcon(Icons.download, color: Colors.deepPurpleAccent),
      ],
    );
  }

  // Helper for icons in header
  Widget _circleIcon(IconData icon, {Color? color}) {
    return Container(
      height: 32,
      width: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.blue.shade100,
      ),
      child: Icon(icon, color: color ?? Colors.black),
    );
  }

  // --- REFACTORED: Dynamic Metrics Builder ---
  /// This widget dynamically builds the "Key Analysis" section
  /// based on the `detectedSportType`.
  Widget _buildDynamicMetrics() {
    // Show a loader if data is still being fetched

    // Wrap the dynamic content in the animation
    return FadeTransition(
      opacity: _metricsFade,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.2),
          end: Offset.zero,
        ).animate(_metricsFade),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Key Analysis",
              style: GoogleFonts.quicksand(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              "Squat",
              style: GoogleFonts.quicksand(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Colors.deepPurpleAccent,
              ),
            ),
            _buildSquatMetrics(),
            Text(
              "Bicep",
              style: GoogleFonts.quicksand(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Colors.deepPurpleAccent,
              ),
            ),
            _buildBicepMetrics(),
            Text(
              "Cricket",
              style: GoogleFonts.quicksand(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Colors.deepPurpleAccent,
              ),
            ),
            _buildCricketMetrics(),
            Text(
              "General",
              style: GoogleFonts.quicksand(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Colors.deepPurpleAccent,
              ),
            ),
            _buildGeneralMetrics(), // The dynamic content
          ],
        ),
      ),
    );
  }

  // --- Specific Metric Builders ---

  Widget _buildCricketMetrics() {
    if (cricket_Type_List.isEmpty) return const CircularProgressIndicator();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          _buildMetricCard(
            name: "Arm Straightness",
            icon: "💪",
            value: cricket_Type_List[0]["arm_straightness"].toString(),
          ),
          _buildMetricCard(
            name: "Elbow Angle",
            icon: "⤵️",
            value: cricket_Type_List[0]["elbowAngle"].toString(),
          ),
        ],
      ),
    );
  }

  Widget _buildSquatMetrics() {
    if (squrt_Type_List.isEmpty) return const CircularProgressIndicator();
    // Using your original _buildMetrics logic
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          _buildMetricCard(
            name: "Injury Risk",
            iconWidget: const Icon(
              Icons.directions_walk_sharp,
              color: Colors.white,
            ),
            value: squrt_Type_List[0]["Injury_Risk"].toString(),
          ),
          _buildMetricCard(
            name: "Posture Score",
            iconWidget: const Icon(
              Icons.personal_injury_outlined,
              color: Colors.white,
            ),
            value: squrt_Type_List[0]["Average_Posture_Score"].toString(),
          ),
          _buildMetricCard(
            name: "Depth Achieved",
            icon: "📏",
            value: squrt_Type_List[0]["depth_achieved"].toString(),
          ),
          _buildMetricCard(
            name: "Max Knee Angle",
            icon: "📐",
            value: squrt_Type_List[0]["max_knee_angle"].toString(),
          ),
        ],
      ),
    );
  }

  Widget _buildGeneralMetrics() {
    if (general_Type_List.isEmpty) return const CircularProgressIndicator();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          _buildMetricCard(
            name: "Left Elbow Angle",
            icon: "💪",
            value: general_Type_List[0]["leftElbowAngle"].toString(),
          ),
          _buildMetricCard(
            name: "Left Wrist Velocity",
            icon: "💨",
            value: general_Type_List[0]["leftWristVelocity"].toString(),
          ),
          _buildMetricCard(
            name: "Right Knee Angle",
            icon: "🦵",
            value: general_Type_List[0]["rightKneeAngle"].toString(),
          ),
        ],
      ),
    );
  }

  Widget _buildBicepMetrics() {
    if (bicepCurl_Type_List.isEmpty) return const CircularProgressIndicator();
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        _buildMetricCard(
          name: "Max Elbow Angle",
          icon: "↪️",
          value: bicepCurl_Type_List[0]["max_elbo_angle"].toString(),
        ),
        _buildMetricCard(
          name: "Min Elbow Angle",
          icon: "↩️",
          value: bicepCurl_Type_List[0]["min_elbo_angle"].toString(),
        ),
      ],
    );
  }

  /// --- REUSABLE: Generic Metric Card Builder ---
  /// A single, reusable widget to build a metric card.
  /// This replaces all the duplicated `_buildMetrics_...` functions.
  Widget _buildMetricCard({
    required String name,
    required String value,
    String? icon, // Emoji
    Widget? iconWidget, // Custom Icon
  }) {
    // Determine which icon to use
    Widget iconToShow;
    if (iconWidget != null) {
      iconToShow = Container(
        height: 40,
        width: 40,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.blue,
        ),
        child: iconWidget,
      );
    } else {
      iconToShow = Text(icon ?? "📊", style: const TextStyle(fontSize: 35));
    }

    return Container(
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: Colors.grey.shade200, // Slightly lighter grey
        borderRadius: BorderRadius.circular(20),
      ),
      // Use Flexible to allow text to wrap gracefully
      child: IntrinsicWidth(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                iconToShow,
                const SizedBox(width: 12),
                // Use Expanded to make sure long values don't overflow
                Expanded(
                  child: Text(
                    value,
                    style: GoogleFonts.quicksand(
                      fontSize: 18, // Larger value text
                      fontWeight: FontWeight.w700,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              name,
              style: GoogleFonts.quicksand(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.black.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Chart data and styling
  LineChartData _mainData(double progress) {
    final baseSpots = [
      FlSpot(0, 3),
      FlSpot(1, 4),
      FlSpot(2, 6),
      FlSpot(3, 5),
      FlSpot(4, 7),
      FlSpot(5, 6.5),
      FlSpot(6, 8),
    ];

    final animatedSpots =
        baseSpots.map((spot) => FlSpot(spot.x, spot.y * progress)).toList();

    return LineChartData(
      minX: 0,
      maxX: 6,
      minY: 0,
      maxY: 10,
      gridData: FlGridData(
        show: true,
        drawVerticalLine: true,
        getDrawingHorizontalLine: (value) {
          return FlLine(color: Colors.indigo.withOpacity(0.1), strokeWidth: 1);
        },
        getDrawingVerticalLine: (value) {
          return FlLine(color: Colors.indigo.withOpacity(0.1), strokeWidth: 1);
        },
      ),
      borderData: FlBorderData(
        show: true,
        border: Border.all(color: Colors.indigo.withOpacity(0.2)),
      ),
      titlesData: FlTitlesData(
        show: true,
        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(
          axisNameWidget: Text(
            "Days of Week",
            style: TextStyle(color: Colors.indigo, fontWeight: FontWeight.w600),
          ),
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 40,
            interval: 1,
            getTitlesWidget: (value, meta) {
              const labels = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
              if (value.toInt() < labels.length) {
                return Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    labels[value.toInt()],
                    style: const TextStyle(color: Colors.indigo, fontSize: 12),
                  ),
                );
              }
              return const Text('');
            },
          ),
        ),
        leftTitles: AxisTitles(
          axisNameWidget: const Text(
            "Score",
            style: TextStyle(color: Colors.indigo, fontWeight: FontWeight.w600),
          ),
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 40,
            interval: 2,
            getTitlesWidget: (value, meta) {
              return Text(
                value.toInt().toString(),
                style: const TextStyle(color: Colors.indigo, fontSize: 12),
              );
            },
          ),
        ),
      ),
      lineBarsData: [
        LineChartBarData(
          spots: animatedSpots,
          isCurved: true,
          barWidth: 4,
          isStrokeCapRound: true,
          dotData: FlDotData(show: false),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              colors: [
                Color.fromRGBO(79, 70, 229, 0.3),
                Color.fromRGBO(181, 93, 221, 0.0),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          gradient: const LinearGradient(
            colors: [
              Color.fromRGBO(79, 70, 229, 1),
              Color.fromRGBO(181, 93, 221, 1),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // Set a clean background
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.only(top: 60, left: 20, right: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- 1. Animated Header ---
              FadeTransition(
                opacity: _headerFade,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(-0.2, 0),
                    end: Offset.zero,
                  ).animate(_headerFade),
                  child: _buildHeader(),
                ),
              ),

              const SizedBox(height: 30),

              // --- 3. Animated Chart ---
              Text(
                "Your Progress",
                style: GoogleFonts.quicksand(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              AnimatedBuilder(
                animation: _chartAnim,
                builder: (context, child) {
                  return Container(
                    height: 350, // Slightly smaller height
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      gradient: const LinearGradient(
                        colors: [
                          Color.fromRGBO(248, 249, 255, 1),
                          Color.fromRGBO(252, 252, 255, 1),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.1),
                          blurRadius: 10,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: LineChart(_mainData(_chartAnim.value)),
                    ),
                  );
                },
              ),
              const SizedBox(height: 40),

              // --- 2. DYNAMIC Metrics Section ---
              // This now builds the correct metrics based on detectedSportType
              _buildDynamicMetrics(),
              // Added padding at the bottom
            ],
          ),
        ),
      ),
    );
  }
}

// import 'dart:developer';

// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:fl_chart/fl_chart.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'dart:async';
// import 'dart:io';
// import 'dart:math' as math;
// import 'package:flutter/services.dart';

// // ML & Analysis
// import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
// import 'package:permission_handler/permission_handler.dart';

// // Video File Packages
// import 'package:image_picker/image_picker.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:teatapp/Model/result_player.dart';
// import 'package:video_player/video_player.dart';
// // --- FIX: Import with a prefix to avoid conflict ---
// import 'package:video_thumbnail/video_thumbnail.dart' as video_thumb;

// // Live Camera Packages
// import 'package:camera/camera.dart';

// enum AnalysisType { general, squat, bicepCurl, cricketBowl }

// class Result_page extends StatefulWidget {
//   const Result_page({super.key});

//   @override
//   State<Result_page> createState() => _Result_pageState();
// }

// class _Result_pageState extends State<Result_page>
//     with TickerProviderStateMixin {
//   FirebaseFirestore _firebaseFirestore = FirebaseFirestore.instance;
//   FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

//   late AnimationController _chartController;
//   late AnimationController _headerController;
//   late AnimationController _metricsController;

//   late Animation<double> _chartAnim;
//   late Animation<double> _headerFade;
//   late Animation<double> _metricsFade;

//   List<Map<String, dynamic>> bicepCurl_Analyst_List = [];
//   List<Map<String, dynamic>> cricket_Analyst_List = [];
//   List<Map<String, dynamic>> general_Analyst_List = [];
//   List<Map<String, dynamic>> squrt_Analyst_List = [];
//   List<Map<String, dynamic>> bicepCurl_Type_List = [];
//   List<Map<String, dynamic>> cricket_Type_List = [];
//   List<Map<String, dynamic>> general_Type_List = [];
//   List<Map<String, dynamic>> squrt_Type_List = [];

//   String detectedSportType = "";

//   @override
//   void initState() {
//     super.initState();
//     _getData();

//     _chartController = AnimationController(
//       vsync: this,
//       duration: const Duration(seconds: 2),
//     );
//     _chartAnim = CurvedAnimation(
//       parent: _chartController,
//       curve: Curves.elasticOut,
//     );

//     _headerController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 800),
//     );
//     _headerFade = CurvedAnimation(
//       parent: _headerController,
//       curve: Curves.easeOut,
//     );

//     _metricsController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 1200),
//     );
//     _metricsFade = CurvedAnimation(
//       parent: _metricsController,
//       curve: Curves.easeInOut,
//     );

//     Future.delayed(const Duration(milliseconds: 300), () {
//       _headerController.forward();
//       Future.delayed(const Duration(milliseconds: 300), () {
//         _metricsController.forward();
//         _chartController.forward();
//       });
//     });
//   }

//   @override
//   void dispose() {
//     _chartController.dispose();
//     _headerController.dispose();
//     _metricsController.dispose();
//     super.dispose();
//   }

//   _getData() async {
//     log("message");
//     QuerySnapshot<Map<String, dynamic>> bicepCurl_Type =
//         await _firebaseFirestore
//             .collection("Result")
//             .doc("Type")
//             .collection("bicep")
//             .get();
//     QuerySnapshot<Map<String, dynamic>> cricket_Type =
//         await _firebaseFirestore
//             .collection("Result")
//             .doc("Type")
//             .collection("Cricket")
//             .get();
//     QuerySnapshot<Map<String, dynamic>> general_Type =
//         await _firebaseFirestore
//             .collection("Result")
//             .doc("Type")
//             .collection("general")
//             .get();
//     QuerySnapshot<Map<String, dynamic>> squrt_Type =
//         await _firebaseFirestore
//             .collection("Result")
//             .doc("Type")
//             .collection("squrt")
//             .get();

//     setState(() {
//       for (var ele in bicepCurl_Type.docs) {
//         if (ele.data()["id"] == _firebaseAuth.currentUser!.uid) {
//           bicepCurl_Type_List.add(ele.data());
//         }
//       }
//       for (var ele in cricket_Type.docs) {
//         if (ele.data()["id"] == _firebaseAuth.currentUser!.uid) {
//           cricket_Type_List.add(ele.data());
//         }
//       }
//       for (var ele in general_Type.docs) {
//         if (ele.data()["id"] == _firebaseAuth.currentUser!.uid)
//           general_Type_List.add(ele.data());
//       }
//       for (var ele in squrt_Type.docs) {
//         if (ele.data()["id"] == _firebaseAuth.currentUser!.uid)
//           squrt_Type_List.add(ele.data());
//       }

//       // ✅ Detect the sport type automatically
//       if (squrt_Type_List.isNotEmpty) {
//         detectedSportType = "Squat";
//       } else if (bicepCurl_Type_List.isNotEmpty) {
//         detectedSportType = "Bicep Curl";
//       } else if (cricket_Type_List.isNotEmpty) {
//         detectedSportType = "Cricket";
//       } else if (general_Type_List.isNotEmpty) {
//         detectedSportType = "General";
//       } else {
//         detectedSportType = "Not Detected";
//       }
//     });
//   }

//   List<Widget> Icon_list = [
//     Container(
//       height: 50,
//       width: 50,
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(15),
//         color: Colors.blue,
//       ),
//       child: const Icon(Icons.directions_walk_sharp, color: Colors.white),
//     ),
//     Container(
//       height: 50,
//       width: 50,
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(15),
//         color: Colors.blue,
//       ),
//       child: const Icon(Icons.personal_injury_outlined, color: Colors.white),
//     ),
//     Container(
//       height: 50,
//       width: 50,
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(15),
//         color: Colors.blue,
//       ),
//       child: const Icon(Icons.directions_walk_sharp, color: Colors.white),
//     ),
//     Container(
//       height: 50,
//       width: 50,
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(15),
//         color: Colors.blue,
//       ),
//       child: const Icon(Icons.directions_walk_sharp, color: Colors.white),
//     ),
//   ];

//   Widget _buildHeader() {
//     return Row(
//       children: [
//         Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               "Analysis Results",
//               style: GoogleFonts.quicksand(
//                 fontSize: 35,
//                 fontWeight: FontWeight.w700,
//               ),
//             ),
//             Text(
//               "Your performance breakdown",
//               style: GoogleFonts.quicksand(
//                 fontSize: 15,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ],
//         ),
//         const Spacer(),
//         _circleIcon(Icons.ios_share),
//         const SizedBox(width: 10),
//         _circleIcon(Icons.download, color: Colors.deepPurpleAccent),
//       ],
//     );
//   }

//   Widget _circleIcon(IconData icon, {Color? color}) {
//     return Container(
//       height: 32,
//       width: 32,
//       decoration: BoxDecoration(
//         shape: BoxShape.circle,
//         color: Colors.blue.shade100,
//       ),
//       child: Icon(icon, color: color ?? Colors.black),
//     );
//   }

//   Widget _buildMetrics() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           "Key Analysis",
//           style: GoogleFonts.quicksand(
//             fontSize: 18,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         const SizedBox(height: 30),
//         Wrap(
//           spacing: 10,
//           runSpacing: 10,
//           children: List.generate(
//             2,
//             (index) => AnimatedBuilder(
//               animation: _metricsFade,
//               builder: (context, child) {
//                 final slideOffset = 40.0 * (1 - _metricsFade.value);
//                 return Transform.translate(
//                   offset: Offset(slideOffset, 0),
//                   child: Opacity(
//                     opacity: _metricsFade.value,
//                     child: Container(
//                       height: 80,
//                       width: 180,
//                       decoration: BoxDecoration(
//                         color: Colors.grey.shade300,
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                       child: Padding(
//                         padding: const EdgeInsets.all(10.0),
//                         child: Row(
//                           children: [
//                             Icon_list[index],
//                             const SizedBox(width: 10),
//                             squrt_Type_List.isEmpty
//                                 ? const CircularProgressIndicator()
//                                 : Text(
//                                   index == 1
//                                       ? squrt_Type_List[0]["Average_Posture_Score"]
//                                           .toString()
//                                       : squrt_Type_List[0]["Injury_Risk"]
//                                           .toString(),
//                                   style: GoogleFonts.quicksand(
//                                     fontSize: 14,
//                                     fontWeight: FontWeight.w600,
//                                   ),
//                                 ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildMetrics_Cricket({
//     required String name,
//     required String icon,
//     required String key,
//   }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         AnimatedBuilder(
//           animation: _metricsFade,
//           builder: (context, child) {
//             final slideOffset = 40.0 * (1 - _metricsFade.value);
//             return Transform.translate(
//               offset: Offset(slideOffset, 0),
//               child: Opacity(
//                 opacity: _metricsFade.value,
//                 child: Container(
//                   decoration: BoxDecoration(
//                     color: Colors.grey.shade300,
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   child: Padding(
//                     padding: const EdgeInsets.all(10.0),
//                     child: Column(
//                       children: [
//                         Row(
//                           children: [
//                             Text(icon, style: TextStyle(fontSize: 35)),
//                             const SizedBox(width: 10),
//                             squrt_Type_List.isEmpty
//                                 ? const CircularProgressIndicator()
//                                 : Text(
//                                   cricket_Type_List[0][key].toString(),

//                                   style: GoogleFonts.quicksand(
//                                     fontSize: 14,
//                                     fontWeight: FontWeight.w600,
//                                   ),
//                                 ),
//                           ],
//                         ),
//                         SizedBox(height: 10),
//                         Text(name),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             );
//           },
//         ),
//       ],
//     );
//   }

//   Widget _buildMetrics_squrt({
//     required String name,
//     required String icon,
//     required String key,
//   }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         AnimatedBuilder(
//           animation: _metricsFade,
//           builder: (context, child) {
//             final slideOffset = 40.0 * (1 - _metricsFade.value);
//             return Transform.translate(
//               offset: Offset(slideOffset, 0),
//               child: Opacity(
//                 opacity: _metricsFade.value,
//                 child: Container(
//                   decoration: BoxDecoration(
//                     color: Colors.grey.shade300,
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   child: Padding(
//                     padding: const EdgeInsets.all(10.0),
//                     child: Column(
//                       children: [
//                         Row(
//                           children: [
//                             Text(icon, style: TextStyle(fontSize: 35)),
//                             const SizedBox(width: 10),
//                             squrt_Type_List.isEmpty
//                                 ? const CircularProgressIndicator()
//                                 : Text(
//                                   squrt_Analyst_List[0][key].toString(),

//                                   style: GoogleFonts.quicksand(
//                                     fontSize: 14,
//                                     fontWeight: FontWeight.w600,
//                                   ),
//                                 ),
//                           ],
//                         ),
//                         SizedBox(height: 10),
//                         Text(name),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             );
//           },
//         ),
//       ],
//     );
//   }

//   Widget _buildMetrics_General({
//     required String name,
//     required String icon,
//     required String key,
//   }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         AnimatedBuilder(
//           animation: _metricsFade,
//           builder: (context, child) {
//             final slideOffset = 40.0 * (1 - _metricsFade.value);
//             return Transform.translate(
//               offset: Offset(slideOffset, 0),
//               child: Opacity(
//                 opacity: _metricsFade.value,
//                 child: Container(
//                   decoration: BoxDecoration(
//                     color: Colors.grey.shade300,
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   child: Padding(
//                     padding: const EdgeInsets.all(10.0),
//                     child: Column(
//                       children: [
//                         Row(
//                           children: [
//                             Text(icon, style: TextStyle(fontSize: 35)),
//                             const SizedBox(width: 10),
//                             squrt_Type_List.isEmpty
//                                 ? const CircularProgressIndicator()
//                                 : Text(
//                                   general_Type_List[0][key].toString(),

//                                   style: GoogleFonts.quicksand(
//                                     fontSize: 14,
//                                     fontWeight: FontWeight.w600,
//                                   ),
//                                 ),
//                           ],
//                         ),
//                         SizedBox(height: 10),
//                         Text(name),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             );
//           },
//         ),
//       ],
//     );
//   }

//   Widget _buildMetrics_bicep({
//     required String name,
//     required String icon,
//     required String key,
//   }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         AnimatedBuilder(
//           animation: _metricsFade,
//           builder: (context, child) {
//             final slideOffset = 40.0 * (1 - _metricsFade.value);
//             return Transform.translate(
//               offset: Offset(slideOffset, 0),
//               child: Opacity(
//                 opacity: _metricsFade.value,
//                 child: Container(
//                   decoration: BoxDecoration(
//                     color: Colors.grey.shade300,
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   child: Padding(
//                     padding: const EdgeInsets.all(10.0),
//                     child: Column(
//                       children: [
//                         Row(
//                           children: [
//                             Text(icon, style: TextStyle(fontSize: 35)),
//                             const SizedBox(width: 10),
//                             squrt_Type_List.isEmpty
//                                 ? const CircularProgressIndicator()
//                                 : Text(
//                                   bicepCurl_Type_List[0][key].toString(),

//                                   style: GoogleFonts.quicksand(
//                                     fontSize: 14,
//                                     fontWeight: FontWeight.w600,
//                                   ),
//                                 ),
//                           ],
//                         ),
//                         SizedBox(height: 10),
//                         Text(name),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             );
//           },
//         ),
//       ],
//     );
//   }

//   LineChartData _mainData(double progress) {
//     final baseSpots = [
//       FlSpot(0, 3),
//       FlSpot(1, 4),
//       FlSpot(2, 6),
//       FlSpot(3, 5),
//       FlSpot(4, 7),
//       FlSpot(5, 6.5),
//       FlSpot(6, 8),
//     ];

//     final animatedSpots =
//         baseSpots.map((spot) => FlSpot(spot.x, spot.y * progress)).toList();

//     return LineChartData(
//       minX: 0,
//       maxX: 6,
//       minY: 0,
//       maxY: 10,
//       gridData: FlGridData(show: true),
//       borderData: FlBorderData(show: true),
//       titlesData: FlTitlesData(
//         bottomTitles: AxisTitles(
//           axisNameWidget: Text(
//             "Days of Week",
//             style: TextStyle(color: Colors.indigo, fontWeight: FontWeight.w600),
//           ),
//           sideTitles: SideTitles(
//             showTitles: true,
//             reservedSize: 40,
//             getTitlesWidget: (value, meta) {
//               const labels = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
//               if (value.toInt() < labels.length) {
//                 return Text(
//                   labels[value.toInt()],
//                   style: const TextStyle(color: Colors.indigo, fontSize: 12),
//                 );
//               }
//               return const Text('');
//             },
//           ),
//         ),
//         leftTitles: AxisTitles(
//           axisNameWidget: const Padding(
//             padding: EdgeInsets.only(right: 8),
//             child: Text(
//               "Score",
//               style: TextStyle(
//                 color: Colors.indigo,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ),
//           sideTitles: SideTitles(
//             showTitles: true,
//             reservedSize: 40,
//             getTitlesWidget: (value, meta) {
//               return Text(
//                 value.toInt().toString(),
//                 style: const TextStyle(color: Colors.indigo, fontSize: 12),
//               );
//             },
//           ),
//         ),
//       ),
//       lineBarsData: [
//         LineChartBarData(
//           spots: animatedSpots,
//           isCurved: true,
//           barWidth: 4,
//           gradient: const LinearGradient(
//             colors: [
//               Color.fromRGBO(79, 70, 229, 1),
//               Color.fromRGBO(181, 93, 221, 1),
//             ],
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//           ),
//         ),
//       ],
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: SingleChildScrollView(
//         child: Padding(
//           padding: const EdgeInsets.only(top: 60, left: 20, right: 18),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               FadeTransition(
//                 opacity: _headerFade,
//                 child: SlideTransition(
//                   position: Tween<Offset>(
//                     begin: const Offset(-0.2, 0),
//                     end: Offset.zero,
//                   ).animate(_headerFade),
//                   child: _buildHeader(),
//                 ),
//               ),
//               const SizedBox(height: 40),
//               FadeTransition(
//                 opacity: _metricsFade,
//                 child: SlideTransition(
//                   position: Tween<Offset>(
//                     begin: const Offset(0, 0.2),
//                     end: Offset.zero,
//                   ).animate(_metricsFade),
//                   child: _buildMetrics(),
//                 ),
//               ),
//               const SizedBox(height: 30),
//               AnimatedBuilder(
//                 animation: _chartAnim,
//                 builder: (context, child) {
//                   return Padding(
//                     padding: const EdgeInsets.all(20.0),
//                     child: Container(
//                       height: 400,
//                       width: double.infinity,
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(22),
//                         gradient: const LinearGradient(
//                           colors: [
//                             Color.fromRGBO(245, 245, 255, 1),
//                             Color.fromRGBO(250, 250, 255, 1),
//                           ],
//                           begin: Alignment.topLeft,
//                           end: Alignment.bottomRight,
//                         ),
//                       ),
//                       child: Padding(
//                         padding: const EdgeInsets.all(16.0),
//                         child: LineChart(_mainData(_chartAnim.value)),
//                       ),
//                     ),
//                   );
//                 },
//               ),

//               // ✅ Added section: Sport type display
//               Center(
//                 child: Column(
//                   children: [
//                     const Divider(thickness: 1.2, color: Colors.grey),
//                     const SizedBox(height: 10),
//                     Text(
//                       "Sport Type Detected:",
//                       style: GoogleFonts.quicksand(
//                         fontSize: 18,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                     const SizedBox(height: 6),
//                     ////////////////////////////////////
//                     Text(
//                       "Cricket",
//                       style: GoogleFonts.quicksand(
//                         fontSize: 20,
//                         fontWeight: FontWeight.w700,
//                         color: Colors.deepPurpleAccent,
//                       ),
//                     ),
//                     const SizedBox(height: 30),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         _buildMetrics_Cricket(
//                           name: "Arm Straightness",
//                           icon: "💪",
//                           key: "arm_straightness",
//                         ),
//                         SizedBox(width: 30),
//                         _buildMetrics_Cricket(
//                           name: "Elbow Angle",
//                           icon: "⤵️",
//                           key: "elbowAngle",
//                         ),
//                       ],
//                     ),
//                     /////////////////////////////
//                     Text(
//                       "Bicep",
//                       style: GoogleFonts.quicksand(
//                         fontSize: 20,
//                         fontWeight: FontWeight.w700,
//                         color: Colors.deepPurpleAccent,
//                       ),
//                     ),
//                     const SizedBox(height: 30),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         _buildMetrics_bicep(
//                           name: "leftElbowAngle Max",
//                           icon: "↪️",
//                           key: "max_elbo_angle",
//                         ),
//                         SizedBox(width: 30),
//                         _buildMetrics_bicep(
//                           name: "Elbow Angle",
//                           icon: "↩️",
//                           key: "min_elbo_angle",
//                         ),
//                       ],
//                     ),
//                     ///////////////////////////////////
//                     Text(
//                       "general",
//                       style: GoogleFonts.quicksand(
//                         fontSize: 20,
//                         fontWeight: FontWeight.w700,
//                         color: Colors.deepPurpleAccent,
//                       ),
//                     ),
//                     const SizedBox(height: 30),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         _buildMetrics_General(
//                           name: "Left Elbow Angle",
//                           icon: "💪",
//                           key: "leftElbowAngle",
//                         ),
//                         SizedBox(width: 30),
//                         _buildMetrics_General(
//                           name: "Left Wrist Velocity",
//                           icon: "⤵️",
//                           key: "leftWristVelocity",
//                         ),
//                       ],
//                     ),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         _buildMetrics_General(
//                           name: "Right Knee Angle",
//                           icon: "💪",
//                           key: "rightKneeAngle",
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 30),
//                     Text(
//                       "Squrts",
//                       style: GoogleFonts.quicksand(
//                         fontSize: 20,
//                         fontWeight: FontWeight.w700,
//                         color: Colors.deepPurpleAccent,
//                       ),
//                     ),
//                     const SizedBox(height: 30),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         _buildMetrics_General(
//                           name: "Depth Achieved",
//                           icon: "💪",
//                           key: "depth_achieved",
//                         ),
//                         SizedBox(width: 30),
//                         _buildMetrics_General(
//                           name: "Max Knee Angle",
//                           icon: "⤵️",
//                           key: "max_knee_angle",
//                         ),
//                       ],
//                     ),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         _buildMetrics_General(
//                           name: "Min Knee Angle",
//                           icon: "💪",
//                           key: "min_knee_angle",
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
