import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ML & Analysis
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'package:permission_handler/permission_handler.dart';

// Video File Packages
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:teatapp/Model/result_player.dart';
import 'package:video_player/video_player.dart';
// --- FIX: Import with a prefix to avoid conflict ---
import 'package:video_thumbnail/video_thumbnail.dart' as video_thumb;

// Live Camera Packages
import 'package:camera/camera.dart';

/// Defines the type of analysis to be performed.
enum AnalysisType { general, squat, bicepCurl, cricketBowl }

class Result_page extends StatefulWidget {
  const Result_page({super.key});

  @override
  State<Result_page> createState() => _Result_pageState();
}

class _Result_pageState extends State<Result_page>
    with TickerProviderStateMixin {
  FirebaseFirestore _firebaseFirestore = FirebaseFirestore.instance;

  late AnimationController _chartController;
  late AnimationController _headerController;
  late AnimationController _metricsController;

  late Animation<double> _chartAnim;
  late Animation<double> _headerFade;
  late Animation<double> _metricsFade;

  List<Map<String, dynamic>> bicepCurl_Analyst_List = [];
  List<Map<String, dynamic>> cricket_Analyst_List = [];
  List<Map<String, dynamic>> general_Analyst_List = [];
  List<Map<String, dynamic>> squrt_Analyst_List = [];
  List<Map<String, dynamic>> bicepCurl_Type_List = [];
  List<Map<String, dynamic>> cricket_Type_List = [];
  List<Map<String, dynamic>> general_Type_List = [];
  List<Map<String, dynamic>> squrt_Type_List = [];

  @override
  void initState() {
    super.initState();
    _getData();
    // Chart animation
    _chartController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _chartAnim = CurvedAnimation(
      parent: _chartController,
      curve: Curves.elasticOut, // adds bounce effect
    );

    // Header fade-in & slide
    _headerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _headerFade = CurvedAnimation(
      parent: _headerController,
      curve: Curves.easeOut,
    );

    // Metrics fade-in
    _metricsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _metricsFade = CurvedAnimation(
      parent: _metricsController,
      curve: Curves.easeInOut,
    );

    // Sequential animation start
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
    QuerySnapshot<Map<String, dynamic>> bicepCurl_Analyst =
        await _firebaseFirestore
            .collection("Result")
            .doc("Analyst")
            .collection("bicepCurl")
            .get();
    QuerySnapshot<Map<String, dynamic>> cricket_Analyst =
        await _firebaseFirestore
            .collection("Result")
            .doc("Analyst")
            .collection("cricket")
            .get();
    QuerySnapshot<Map<String, dynamic>> general_Analyst =
        await _firebaseFirestore
            .collection("Result")
            .doc("Analyst")
            .collection("general")
            .get();
    QuerySnapshot<Map<String, dynamic>> squrt_Analyst =
        await _firebaseFirestore
            .collection("Result")
            .doc("Analyst")
            .collection("squrt")
            .get();
    QuerySnapshot<Map<String, dynamic>> bicepCurl_Type =
        await _firebaseFirestore
            .collection("Result")
            .doc("Type")
            .collection("bicepCurl")
            .get();
    QuerySnapshot<Map<String, dynamic>> cricket_Type =
        await _firebaseFirestore
            .collection("Result")
            .doc("Type")
            .collection("cricket")
            .get();
    QuerySnapshot<Map<String, dynamic>> general_Type =
        await _firebaseFirestore
            .collection("Result")
            .doc("Type")
            .collection("general")
            .get();
    QuerySnapshot<Map<String, dynamic>> squrt_Type =
        await _firebaseFirestore
            .collection("Result")
            .doc("Type")
            .collection("squrt")
            .get();

    setState(() {
      for (var ele in bicepCurl_Analyst.docs) {
        bicepCurl_Analyst_List.add(ele.data());
      }
      for (var ele in cricket_Analyst.docs) {
        cricket_Analyst_List.add(ele.data());
      }
      for (var ele in squrt_Analyst.docs) {
        squrt_Analyst_List.add(ele.data());
      }
      for (var ele in general_Analyst.docs) {
        general_Analyst_List.add(ele.data());
      }
      for (var ele in bicepCurl_Type.docs) {
        bicepCurl_Type_List.add(ele.data());
      }
      for (var ele in cricket_Type.docs) {
        cricket_Type_List.add(ele.data());
      }
      for (var ele in general_Type.docs) {
        general_Type_List.add(ele.data());
      }
      for (var ele in squrt_Type.docs) {
        squrt_Type_List.add(ele.data());
      }
    });
  }

  // Main UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.only(top: 60, left: 20, right: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
              const SizedBox(height: 40),
              FadeTransition(
                opacity: _metricsFade,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.2),
                    end: Offset.zero,
                  ).animate(_metricsFade),
                  child: _buildMetrics(),
                ),
              ),
              const SizedBox(height: 30),
              AnimatedBuilder(
                animation: _chartAnim,
                builder: (context, child) {
                  return Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Container(
                      height: 400,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        gradient: const LinearGradient(
                          colors: [
                            Color.fromRGBO(245, 245, 255, 1),
                            Color.fromRGBO(250, 250, 255, 1),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.indigo.withOpacity(
                              0.2 + 0.3 * _chartAnim.value,
                            ),
                            blurRadius: 15 * _chartAnim.value,
                            spreadRadius: 5 * _chartAnim.value,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: LineChart(_mainData(_chartAnim.value)),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> Icon_list = [
    Container(
      height: 50,
      width: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        color: Colors.blue,
      ),
      child: const Icon(Icons.directions_walk_sharp, color: Colors.white),
    ),
    Container(
      height: 50,
      width: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        color: Colors.blue,
      ),
      child: const Icon(Icons.personal_injury_outlined, color: Colors.white),
    ),
    Container(
      height: 50,
      width: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        color: Colors.blue,
      ),
      child: const Icon(Icons.directions_walk_sharp, color: Colors.white),
    ),
    Container(
      height: 50,
      width: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        color: Colors.blue,
      ),
      child: const Icon(Icons.directions_walk_sharp, color: Colors.white),
    ),
  ];

  // Header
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

  // List<String> data = [
  //   Result_player().pose_score,
  //   Result_player().risk_score,
  // ];
  // Icon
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

  // Metrics
  Widget _buildMetrics() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Key Metrics",
          style: GoogleFonts.quicksand(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 30),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: List.generate(
            2,
            (index) => AnimatedBuilder(
              animation: _metricsFade,
              builder: (context, child) {
                final slideOffset = 40.0 * (1 - _metricsFade.value);
                return Transform.translate(
                  offset: Offset(slideOffset, 0),
                  child: Opacity(
                    opacity: _metricsFade.value,
                    child: Container(
                      height: 80,
                      width: 180,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: Row(
                          children: [
                            Icon_list[index],
                            const SizedBox(width: 10),
                            squrt_Type_List.isEmpty
                                ? const CircularProgressIndicator()
                                : Text(
                                  index == 1
                                      ? squrt_Type_List[0]["Average_Posture_Score"]
                                          .toString()
                                      : squrt_Type_List[0]["Injury_Risk"]
                                          .toString(),
                                  style: GoogleFonts.quicksand(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  // Chart Data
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
        horizontalInterval: 2,
        verticalInterval: 1,
        getDrawingHorizontalLine:
            (value) =>
                FlLine(color: Colors.indigo.withOpacity(0.1), strokeWidth: 1),
        getDrawingVerticalLine:
            (value) =>
                FlLine(color: Colors.indigo.withOpacity(0.1), strokeWidth: 1),
      ),
      borderData: FlBorderData(
        show: true,
        border: Border.all(color: Colors.indigo.withOpacity(0.3)),
      ),
      titlesData: FlTitlesData(
        bottomTitles: AxisTitles(
          axisNameWidget: Text(
            "Days of Week",
            style: TextStyle(color: Colors.indigo, fontWeight: FontWeight.w600),
          ),
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 40,
            getTitlesWidget: (value, meta) {
              const labels = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
              if (value.toInt() < labels.length) {
                return Text(
                  labels[value.toInt()],
                  style: const TextStyle(color: Colors.indigo, fontSize: 12),
                );
              }
              return const Text('');
            },
          ),
        ),
        leftTitles: AxisTitles(
          axisNameWidget: const Padding(
            padding: EdgeInsets.only(right: 8),
            child: Text(
              "Score",
              style: TextStyle(
                color: Colors.indigo,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 40,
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
          gradient: const LinearGradient(
            colors: [
              Color.fromRGBO(79, 70, 229, 1),
              Color.fromRGBO(181, 93, 221, 1),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              colors: [
                const Color.fromRGBO(79, 70, 229, 1).withOpacity(0.25),
                const Color.fromRGBO(181, 93, 221, 1).withOpacity(0.05),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          dotData: FlDotData(
            show: true,
            getDotPainter:
                (spot, percent, barData, index) => FlDotCirclePainter(
                  radius: 4,
                  color: Colors.white,
                  strokeWidth: 3,
                  strokeColor: Colors.indigo,
                ),
          ),
        ),
      ],
    );
  }
}

// import 'package:fl_chart/fl_chart.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';

// class Result_page extends StatefulWidget {
//   const Result_page({super.key});

//   @override
//   State<Result_page> createState() => _Result_pageState();
// }

// class _Result_pageState extends State<Result_page> {
//   bool turn = false;
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: SingleChildScrollView(
//         child: Padding(
//           padding: EdgeInsets.only(top: 60, left: 20, right: 18),
//           child: Stack(
//             children: [
//               DecoratedBox(
//                 decoration: BoxDecoration(color: Colors.transparent),
//               ),
//               Column(
//                 children: [
//                   Container(
//                     decoration: BoxDecoration(color: Colors.transparent),
//                     child: Column(
//                       children: [
//                         Row(
//                           children: [
//                             Column(
//                               children: [
//                                 Text(
//                                   "Analysis Results",
//                                   style: GoogleFonts.quicksand(
//                                     fontSize: 35,
//                                     fontWeight: FontWeight.w700,
//                                   ),
//                                 ),
//                                 Text(
//                                   "Your performance breakdown",
//                                   style: GoogleFonts.quicksand(
//                                     fontSize: 15,
//                                     fontWeight: FontWeight.w600,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             SizedBox(width: 60),
//                             Container(
//                               height: 32,
//                               width: 32,
//                               decoration: BoxDecoration(
//                                 shape: BoxShape.circle,
//                                 color: Colors.blue.shade100,
//                               ),
//                               child: Icon(Icons.ios_share),
//                             ),
//                             SizedBox(width: 10),
//                             Container(
//                               height: 32,
//                               width: 32,
//                               decoration: BoxDecoration(
//                                 shape: BoxShape.circle,
//                                 color: Colors.blue.shade100,
//                               ),
//                               child: Icon(
//                                 Icons.download,
//                                 color: Colors.deepPurpleAccent,
//                               ),
//                             ),
//                           ],
//                         ),
//                         SizedBox(height: 40),
//                         Row(
//                           mainAxisAlignment: MainAxisAlignment.start,
//                           children: [
//                             Text(
//                               "Key Matrics",
//                               style: GoogleFonts.quicksand(
//                                 fontSize: 18,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                           ],
//                         ),
//                         SizedBox(height: 30),
//                         Row(
//                           children: [
//                             Container(
//                               height: 80,
//                               width: 200,
//                               decoration: BoxDecoration(
//                                 color: Colors.grey,
//                                 borderRadius: BorderRadius.circular(20),
//                               ),
//                               child: Padding(
//                                 padding: const EdgeInsets.all(10.0),
//                                 child: Row(
//                                   children: [
//                                     Container(
//                                       height: 50,
//                                       width: 50,
//                                       decoration: BoxDecoration(
//                                         borderRadius: BorderRadius.circular(15),
//                                         color: Colors.blue,
//                                       ),
//                                       child: Icon(
//                                         Icons.electric_bolt_sharp,
//                                         color: Colors.white,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                             SizedBox(width: 10),
//                             Container(
//                               height: 80,
//                               width: 200,
//                               decoration: BoxDecoration(
//                                 color: Colors.grey,
//                                 borderRadius: BorderRadius.circular(20),
//                               ),
//                               child: Padding(
//                                 padding: const EdgeInsets.all(10.0),
//                                 child: Row(
//                                   children: [
//                                     Container(
//                                       height: 50,
//                                       width: 50,
//                                       decoration: BoxDecoration(
//                                         borderRadius: BorderRadius.circular(15),
//                                         color: Colors.blue,
//                                       ),
//                                       child: Icon(
//                                         Icons.electric_bolt_sharp,
//                                         color: Colors.white,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                         SizedBox(height: 10),
//                         Row(
//                           children: [
//                             Container(
//                               height: 80,
//                               width: 200,
//                               decoration: BoxDecoration(
//                                 color: Colors.grey,
//                                 borderRadius: BorderRadius.circular(20),
//                               ),
//                               child: Padding(
//                                 padding: const EdgeInsets.all(10.0),
//                                 child: Row(
//                                   children: [
//                                     Container(
//                                       height: 50,
//                                       width: 50,
//                                       decoration: BoxDecoration(
//                                         borderRadius: BorderRadius.circular(15),
//                                         color: Colors.blue,
//                                       ),
//                                       child: Icon(
//                                         Icons.electric_bolt_sharp,
//                                         color: Colors.white,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                             SizedBox(width: 10),
//                             Container(
//                               height: 80,
//                               width: 200,
//                               decoration: BoxDecoration(
//                                 color: Colors.grey,
//                                 borderRadius: BorderRadius.circular(20),
//                               ),
//                               child: Padding(
//                                 padding: const EdgeInsets.all(10.0),
//                                 child: Row(
//                                   children: [
//                                     Container(
//                                       height: 50,
//                                       width: 50,
//                                       decoration: BoxDecoration(
//                                         borderRadius: BorderRadius.circular(15),
//                                         color: Colors.blue,
//                                       ),
//                                       child: Icon(
//                                         Icons.electric_bolt_sharp,
//                                         color: Colors.white,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                         Column(
//                           children: [
//                             SizedBox(
//                               height: 600,
//                               width: 600,
//                               child: Padding(
//                                 padding: const EdgeInsets.all(20.0),
//                                 child: Container(
//                                   decoration: BoxDecoration(
//                                     borderRadius: BorderRadius.circular(22),
//                                     gradient: const LinearGradient(
//                                       colors: [
//                                         Color.fromRGBO(245, 245, 255, 1),
//                                         Color.fromRGBO(250, 250, 255, 1),
//                                       ],
//                                       begin: Alignment.topLeft,
//                                       end: Alignment.bottomRight,
//                                     ),
//                                     boxShadow: [
//                                       BoxShadow(
//                                         color: Colors.indigo.withOpacity(0.15),
//                                         blurRadius: 10,
//                                         spreadRadius: 3,
//                                         offset: const Offset(0, 5),
//                                       ),
//                                     ],
//                                   ),
//                                   child: Padding(
//                                     padding: const EdgeInsets.all(16.0),
//                                     child: LineChart(_mainData()),
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   LineChartData _mainData() {
//     return LineChartData(
//       minX: 0,
//       maxX: 6,
//       minY: 0,
//       maxY: 10,
//       gridData: FlGridData(
//         show: true,
//         drawVerticalLine: true,
//         horizontalInterval: 2,
//         verticalInterval: 1,
//         getDrawingHorizontalLine: (value) {
//           return FlLine(color: Colors.indigo.withOpacity(0.1), strokeWidth: 1);
//         },
//         getDrawingVerticalLine: (value) {
//           return FlLine(color: Colors.indigo.withOpacity(0.1), strokeWidth: 1);
//         },
//       ),
//       borderData: FlBorderData(
//         show: true,
//         border: Border.all(color: Colors.indigo.withOpacity(0.3)),
//       ),
//       titlesData: FlTitlesData(
//         bottomTitles: AxisTitles(
//           axisNameWidget: const Padding(
//             padding: EdgeInsets.only(top: 8),
//             child: Text(
//               "Days of Week",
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
//               const labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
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
//           spots: const [
//             FlSpot(0, 3),
//             FlSpot(1, 4),
//             FlSpot(2, 6),
//             FlSpot(3, 5),
//             FlSpot(4, 7),
//             FlSpot(5, 6.5),
//             FlSpot(6, 8),
//           ],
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
//           belowBarData: BarAreaData(
//             show: true,
//             gradient: LinearGradient(
//               colors: [
//                 const Color.fromRGBO(79, 70, 229, 1).withOpacity(0.25),
//                 const Color.fromRGBO(181, 93, 221, 1).withOpacity(0.05),
//               ],
//               begin: Alignment.topCenter,
//               end: Alignment.bottomCenter,
//             ),
//           ),
//           dotData: FlDotData(
//             show: true,
//             getDotPainter:
//                 (spot, percent, barData, index) => FlDotCirclePainter(
//                   radius: 4,
//                   color: Colors.white,
//                   strokeWidth: 3,
//                   strokeColor: Colors.indigo,
//                 ),
//           ),
//         ),
//       ],
//     );
//   }
// }
