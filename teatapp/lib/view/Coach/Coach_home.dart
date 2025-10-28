import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:teatapp/view/Athelete/Sports_Page.dart';
import 'dart:math';

import 'package:teatapp/view/Athelete/result.dart';

class CoachHome extends StatefulWidget {
  const CoachHome({super.key});

  @override
  State<CoachHome> createState() => _CoachHomeState();
}

class _CoachHomeState extends State<CoachHome> with TickerProviderStateMixin {
  late AnimationController _controller;
  late AnimationController _bgController;
  late AnimationController _graphController;
  late Animation<double> _fadeAnim;
  late Animation<double> _scaleAnim;
  late Animation<double> _bgAnim;

  double speed = 0;
  int postureScore = 0;
  int injuryRisk = 0;

  final List<Color> cardColorsList = [
    const Color.fromARGB(255, 2, 210, 61),
    const Color.fromARGB(255, 7, 139, 166),
    const Color.fromARGB(255, 16, 178, 86),
  ];

  @override
  void initState() {
    super.initState();

    // 🌈 Gradient background animation
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat(reverse: true);

    _bgAnim = CurvedAnimation(parent: _bgController, curve: Curves.easeInOut);

    // 🌀 Fade + Scale for entrance
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _fadeAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic),
    );
    _scaleAnim = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));
    _controller.forward();

    // 📈 Graph animation
    _graphController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..forward();

    Future.delayed(const Duration(milliseconds: 800), () {
      setState(() {
        speed = 18.2;
        postureScore = 92;
        injuryRisk = 8;
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _bgController.dispose();
    _graphController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _bgAnim,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: const Color(0xFFF5F5FF),
          body: Stack(
            children: [
              // 🌈 Animated Gradient Background
              AnimatedContainer(
                duration: const Duration(seconds: 2),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.only(
                    bottomRight: Radius.circular(150),
                  ),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color.lerp(
                        const Color(0xFF2601F3),
                        const Color(0xFF8802E0),
                        _bgAnim.value,
                      )!,
                      Color.lerp(
                        const Color(0xFF1701DF),
                        const Color(0xFFE703DC),
                        _bgAnim.value,
                      )!,
                    ],
                  ),
                ),
              ),

              FadeTransition(
                opacity: _fadeAnim,
                child: ScaleTransition(
                  scale: _scaleAnim,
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
                          _buildHeader(),
                          const SizedBox(height: 30),
                          _buildSectionTitle("Performance Summary"),
                          const SizedBox(height: 20),
                          _buildSummaryCards(),
                          const SizedBox(height: 30),
                          _buildPerformanceChart(),
                          const SizedBox(height: 30),
                          _buildSectionTitle("Quick Actions"),
                          const SizedBox(height: 16),
                          _buildQuickActions(),
                          const SizedBox(height: 30),
                          _buildSectionTitle("Recent Activities"),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            heroTag: "coach_fab",
            backgroundColor: Colors.white70,
            onPressed: () {},
            child: const Icon(
              Icons.sports,
              color: Color.fromRGBO(136, 84, 208, 1),
            ),
          ),
        );
      },
    );
  }

  // 🧢 Header Section
  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  "Hey Coach!",
                  style: GoogleFonts.quicksand(
                    fontSize: 38,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.waving_hand, color: Colors.orangeAccent),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              "Ready to analyze your players?",
              style: GoogleFonts.quicksand(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
        const CircleAvatar(
          radius: 26,
          backgroundColor: Colors.white30,
          child: Icon(Icons.sports_soccer, color: Colors.white, size: 28),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String text) {
    return Text(
      text,
      style: GoogleFonts.quicksand(
        color: Colors.white,
        fontSize: 22,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  // 🟩 Animated Summary Cards
  Widget _buildSummaryCards() {
    return AnimatedOpacity(
      opacity: speed > 0 ? 1 : 0,
      duration: const Duration(milliseconds: 800),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildShimmerCard(
                  icon: Icons.people_alt_rounded,
                  label: "Active Players",
                  value: "${speed.toStringAsFixed(1)} km/h",
                  color: cardColorsList[0],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildShimmerCard(
                  icon: Icons.calendar_view_month_rounded,
                  label: "Pending Reports",
                  value: "$postureScore",
                  color: cardColorsList[1],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildShimmerCard(
                  icon: Icons.calendar_today,
                  label: "Upcoming Sessions",
                  value: "$injuryRisk",
                  color: cardColorsList[2],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildShimmerCard(
                  icon: Icons.insert_chart,
                  label: "Reports Pending",
                  value: "4",
                  color: Colors.deepPurple,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ✨ Shimmer-like Animated Card
  Widget _buildShimmerCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutBack,
      height: 140,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [
            Colors.white,
            Colors.white.withOpacity(0.9),
            Colors.white.withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          stops: [0, 0.5, 1],
          transform: GradientRotation(_bgAnim.value * 2 * pi),
        ),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.4),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 30),
          const SizedBox(height: 10),
          Text(
            label,
            style: GoogleFonts.quicksand(
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.quicksand(
              color: color,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // 📊 Graph Section
  Widget _buildPerformanceChart() {
    return Center(
      child: FadeTransition(
        opacity: _graphController,
        child: ScaleTransition(
          scale: CurvedAnimation(
            parent: _graphController,
            curve: Curves.elasticOut,
          ),
          child: Container(
            width: 370,
            height: 250,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.purple.withOpacity(0.2),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text(
                      "Team Performance Trends",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    Icon(Icons.trending_up, color: Colors.green),
                  ],
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: AnimatedBuilder(
                    animation: _graphController,
                    builder: (context, _) {
                      return LineChart(
                        _chartData(_graphController.value),
                        duration: const Duration(milliseconds: 800),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ⚡ Quick Actions Section
  Widget _buildQuickActions() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildActionButton(
              Icons.sports_volleyball,
              "Manage Players",
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SportsPage()),
              ),
            ),
            _buildActionButton(
              Icons.school,
              "Create Assessment",
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const Result_page()),
              ),
            ),
          ],
        ),
        SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildActionButton(
              Icons.calendar_month,
              "Schedule Session",
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SportsPage()),
              ),
            ),
            _buildActionButton(
              Icons.insights,
              "Analytics",
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const Result_page()),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButton(
    IconData icon,
    String label,
    VoidCallback onPressed,
  ) {
    return GestureDetector(
      onTapDown: (_) => setState(() {}),
      onTapUp: (_) => setState(() {}),
      onTap: onPressed,
      child: AnimatedScale(
        duration: const Duration(milliseconds: 250),
        scale: 1.05,
        child: Container(
          height: 140,
          width: 160,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.deepPurple.withOpacity(0.25),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.deepPurple, size: 35),
              const SizedBox(height: 8),
              Text(
                label,
                style: GoogleFonts.quicksand(
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 📈 Graph Data
  LineChartData _chartData(double progress) {
    final baseSpots = [
      const FlSpot(0, 3.2),
      const FlSpot(1, 3.5),
      const FlSpot(2, 3.1),
      const FlSpot(3, 3.8),
      const FlSpot(4, 4.0),
    ];

    final animatedSpots =
        baseSpots.map((e) => FlSpot(e.x, e.y * progress)).toList();

    return LineChartData(
      minX: 0,
      maxX: 4,
      minY: 0,
      maxY: 6,
      gridData: FlGridData(show: false),
      titlesData: FlTitlesData(
        leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (value, meta) {
              const months = ['Feb', 'Mar', 'Apr', 'May', 'Jun'];
              if (value.toInt() >= 0 && value.toInt() < months.length) {
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    months[value.toInt()],
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
      borderData: FlBorderData(show: false),
      lineBarsData: [
        LineChartBarData(
          spots: animatedSpots,
          isCurved: true,
          barWidth: 3,
          color: const Color.fromRGBO(136, 84, 208, 1),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              colors: [
                const Color.fromRGBO(136, 84, 208, 1).withOpacity(0.4),
                const Color.fromRGBO(136, 84, 208, 1).withOpacity(0.05),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          dotData: FlDotData(show: false),
        ),
      ],
    );
  }
}

// import 'package:TEATAPP/Model/sports_model.dart';
// import 'package:TEATAPP/view/Athelete/Sports_Page.dart';
// import 'package:TEATAPP/view/Athelete/result.dart';
// import 'package:TEATAPP/view/Athelete/upload.dart';
// import 'package:fl_chart/fl_chart.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';

// class CoachHome extends StatefulWidget {
//   const CoachHome({super.key});

//   @override
//   State<CoachHome> createState() => _HomePageState();
// }

// class _HomePageState extends State<CoachHome> with TickerProviderStateMixin {
//   late AnimationController _controllergraph;
//   late Animation<double> _animationgraph;
//   final List<Color> cardColorsList = [
//     const Color.fromARGB(255, 2, 210, 61),
//     const Color.fromARGB(255, 7, 139, 166),
//     const Color.fromARGB(255, 16, 178, 86),
//   ];

//   double speed = 0;
//   int postureScore = 0;
//   int injuryRisk = 0;

//   late AnimationController _controller;
//   late Animation<double> fadeIn;
//   late Animation<double> scaleAnim;

//   @override
//   void initState() {
//     super.initState();

//     _controller = AnimationController(
//       vsync: this,
//       duration: const Duration(seconds: 2),
//     );
//     fadeIn = Tween<double>(begin: 0, end: 1).animate(
//       CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic),
//     );
//     scaleAnim = Tween<double>(
//       begin: 0.8,
//       end: 1.0,
//     ).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));

//     _controller.forward();

//     Future.delayed(const Duration(milliseconds: 800), () {
//       setState(() {
//         speed = 18.2;
//         postureScore = 92;
//         injuryRisk = 8;
//       });
//     });
//     _controllergraph = AnimationController(
//       vsync: this,
//       duration: const Duration(seconds: 2),
//     );
//     _animationgraph = CurvedAnimation(
//       parent: _controllergraph,
//       curve: Curves.easeInOutCubic,
//     );
//     _controllergraph.forward();
//   }

//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF5F5FF),
//       body: Stack(
//         children: [
//           Container(
//             height: 4000,
//             width: 800,
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.only(
//                 bottomRight: Radius.circular(150),
//               ),
//               gradient: const LinearGradient(
//                 colors: [
//                   Color.fromRGBO(38, 1, 243, 1),
//                   Color.fromRGBO(23, 1, 223, 1),
//                   Color.fromRGBO(136, 2, 224, 1),
//                   Color.fromRGBO(231, 3, 220, 0.702),
//                 ],
//               ),
//             ),
//           ),
//           Container(
//             child: FadeTransition(
//               opacity: fadeIn,
//               child: ScaleTransition(
//                 scale: scaleAnim,
//                 child: Padding(
//                   padding: EdgeInsets.only(
//                     top: MediaQuery.of(context).padding.top + 20,
//                     left: 20,
//                     right: 20,
//                     bottom: 90,
//                   ),
//                   child: SingleChildScrollView(
//                     physics: const BouncingScrollPhysics(),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         // 👋 Header
//                         Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                           children: [
//                             Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Row(
//                                   children: [
//                                     Text(
//                                       "Hey Coach !",
//                                       style: GoogleFonts.quicksand(
//                                         fontSize: 40,
//                                         fontWeight: FontWeight.bold,
//                                         color: Colors.white,
//                                       ),
//                                     ),
//                                     const SizedBox(width: 8),
//                                     const Icon(
//                                       Icons.waving_hand,
//                                       color: Colors.orangeAccent,
//                                     ),
//                                   ],
//                                 ),
//                                 const SizedBox(height: 6),
//                                 Text(
//                                   "Ready to analyze your performance?",
//                                   style: GoogleFonts.quicksand(
//                                     fontSize: 15,
//                                     fontWeight: FontWeight.w600,
//                                     color: Colors.white,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             const CircleAvatar(
//                               radius: 24,
//                               backgroundColor: Colors.white24,
//                               child: Icon(
//                                 Icons.emoji_events,
//                                 color: Colors.white,
//                                 size: 26,
//                               ),
//                             ),
//                           ],
//                         ),
//                         const SizedBox(height: 30),

//                         Container(),
//                         const SizedBox(height: 30),

//                         Text(
//                           "Performance Summary",
//                           style: GoogleFonts.quicksand(
//                             color: Colors.white,
//                             fontSize: 20,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                         const SizedBox(height: 18),

//                         // Performance Summary Cards
//                         AnimatedOpacity(
//                           opacity: speed > 0 ? 1 : 0,
//                           duration: const Duration(milliseconds: 800),
//                           child: Column(
//                             children: [
//                               Row(
//                                 children: [
//                                   buildSummaryCard(
//                                     icon: Icons.person_2_sharp,
//                                     label: "Active Players",
//                                     value: "${speed.toStringAsFixed(1)} km/h",
//                                     color: cardColorsList[0],
//                                   ),
//                                   const SizedBox(width: 5),
//                                   buildSummaryCard(
//                                     icon: Icons.file_copy_outlined,
//                                     label: "Pending Reports",
//                                     value: "$postureScore/100",
//                                     color: cardColorsList[1],
//                                   ),
//                                 ],
//                               ),

//                               const SizedBox(height: 10),
//                               Row(
//                                 children: [
//                                   buildSummaryCard(
//                                     icon: Icons.shield,
//                                     label: "Injury Risk",
//                                     value: "$injuryRisk%",
//                                     color: cardColorsList[2],
//                                   ),
//                                   const SizedBox(width: 5),
//                                   buildSummaryCard(
//                                     icon: Icons.show_chart,
//                                     label: "Posture Score",
//                                     value: "$postureScore/100",
//                                     color: cardColorsList[1],
//                                   ),
//                                 ],
//                               ),
//                             ],
//                           ),
//                         ),
//                         SizedBox(height: 20),
//                         Container(
//                           child: Center(
//                             child: FadeTransition(
//                               opacity: _animationgraph,
//                               child: ScaleTransition(
//                                 scale: _animationgraph,
//                                 child: Container(
//                                   width: 370,
//                                   height: 254,
//                                   decoration: BoxDecoration(
//                                     borderRadius: BorderRadius.circular(20),
//                                     color: Colors.white,
//                                     boxShadow: [
//                                       BoxShadow(
//                                         color: Colors.purple.withOpacity(0.2),
//                                         blurRadius: 15,
//                                         offset: const Offset(0, 5),
//                                       ),
//                                     ],
//                                   ),
//                                   padding: const EdgeInsets.all(16),
//                                   child: Column(
//                                     crossAxisAlignment:
//                                         CrossAxisAlignment.start,
//                                     children: [
//                                       // Title Row
//                                       Row(
//                                         mainAxisAlignment:
//                                             MainAxisAlignment.spaceBetween,
//                                         children: const [
//                                           Text(
//                                             "Team Performance Trends",
//                                             style: TextStyle(
//                                               fontSize: 14,
//                                               fontWeight: FontWeight.w600,
//                                               color: Colors.black87,
//                                             ),
//                                           ),
//                                           Icon(
//                                             Icons.trending_up,
//                                             color: Colors.green,
//                                             size: 20,
//                                           ),
//                                         ],
//                                       ),
//                                       const SizedBox(height: 10),
//                                       Expanded(
//                                         child: AnimatedBuilder(
//                                           animation: _animationgraph,
//                                           builder: (context, _) {
//                                             return LineChart(
//                                               _chartData(_animationgraph.value),
//                                               duration: const Duration(
//                                                 milliseconds: 800,
//                                               ),
//                                             );
//                                           },
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),

//                         const SizedBox(height: 30),
//                         Text(
//                           "Quick Actions",
//                           style: GoogleFonts.quicksand(
//                             color: Colors.white,
//                             fontSize: 20,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                         const SizedBox(height: 14),

//                         // Quick Action Buttons
//                         Column(
//                           children: [
//                             Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                               children: [
//                                 Row(
//                                   children: [
//                                     buildActionButton(
//                                       icon: Icons.play_circle_outline,
//                                       label: "Sport Tests",
//                                       onPressed: () {
//                                         Navigator.of(context).push(
//                                           MaterialPageRoute(
//                                             builder:
//                                                 (context) => const SportsPage(),
//                                           ),
//                                         );
//                                       },
//                                     ),
//                                     SizedBox(width: 20),
//                                     buildActionButton(
//                                       icon: Icons.calendar_month,
//                                       label: "View Results",
//                                       onPressed: () {
//                                         Navigator.of(context).push(
//                                           MaterialPageRoute(
//                                             builder:
//                                                 (context) =>
//                                                     const Result_page(),
//                                           ),
//                                         );
//                                       },
//                                     ),
//                                   ],
//                                 ),
//                               ],
//                             ),
//                             SizedBox(height: 20),
//                             Row(
//                               mainAxisAlignment: MainAxisAlignment.center,
//                               children: [
//                                 buildActionButton(
//                                   icon: Icons.play_circle_outline,
//                                   label: "Sport Tests",
//                                   onPressed: () {
//                                     Navigator.of(context).push(
//                                       MaterialPageRoute(
//                                         builder:
//                                             (context) => const SportsPage(),
//                                       ),
//                                     );
//                                   },
//                                 ),
//                                 SizedBox(width: 20),
//                                 buildActionButton(
//                                   icon: Icons.play_circle_outline,
//                                   label: "Sport Tests",
//                                   onPressed: () {
//                                     Navigator.of(context).push(
//                                       MaterialPageRoute(
//                                         builder:
//                                             (context) => const SportsPage(),
//                                       ),
//                                     );
//                                   },
//                                 ),
//                               ],
//                             ),
//                           ],
//                         ),

//                         const SizedBox(height: 30),
//                         Text(
//                           "Recent Activities",
//                           style: GoogleFonts.quicksand(
//                             color: Colors.white,
//                             fontSize: 20,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),

//       // Floating Action Button (bottom-right) with unique tag
//       floatingActionButton: FloatingActionButton(
//         heroTag: "bottomFAB", // ✅ unique tag
//         backgroundColor: Colors.black,
//         onPressed: () {},
//         child: const Icon(Icons.android_outlined, color: Colors.deepPurple),
//       ),
//     );
//   }

//   /// 📊 Summary Card Widget
//   Widget buildSummaryCard({
//     required IconData icon,
//     required String label,
//     required String value,
//     required Color color,
//   }) {
//     return AnimatedContainer(
//       height: 150,
//       width: 200,
//       duration: const Duration(milliseconds: 700),
//       curve: Curves.easeOutCubic,
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: Colors.white24, width: 1),
//         boxShadow: [
//           BoxShadow(
//             color: color.withOpacity(0.4),
//             blurRadius: 10,
//             spreadRadius: 1,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           CircleAvatar(
//             backgroundColor: color.withOpacity(0.9),
//             child: Icon(icon, color: Colors.white),
//           ),
//           const SizedBox(width: 18),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Padding(
//                   padding: const EdgeInsets.only(top: 30),
//                   child: Center(
//                     child: Text(
//                       label,
//                       style: GoogleFonts.quicksand(
//                         fontSize: 15,
//                         color: Colors.black,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Center(
//                   child: Text(
//                     value,
//                     style: GoogleFonts.quicksand(
//                       color: Colors.blue,
//                       fontSize: 20,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   /// ⚡ Quick Action Button Widget
//   Widget buildActionButton({
//     required IconData icon,
//     required String label,
//     required VoidCallback onPressed,
//   }) {
//     return AnimatedScale(
//       duration: const Duration(milliseconds: 300),
//       scale: 1,
//       child: ElevatedButton(
//         onPressed: onPressed,
//         style: ElevatedButton.styleFrom(
//           backgroundColor: Colors.white,
//           minimumSize: const Size(180, 150),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(16),
//             side: const BorderSide(color: Colors.white, width: 1.5),
//           ),
//           elevation: 10,
//         ),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(icon, color: Colors.deepPurple, size: 30),
//             const SizedBox(height: 8),
//             Text(
//               label,
//               style: GoogleFonts.quicksand(
//                 color: Colors.deepPurple,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   LineChartData _chartData(double progress) {
//     final baseSpots = [
//       const FlSpot(0, 3.2),
//       const FlSpot(1, 3.5),
//       const FlSpot(2, 3.1),
//       const FlSpot(3, 3.8),
//       const FlSpot(4, 4.0),
//     ];

//     // Scale Y values based on animation progress
//     final animatedSpots =
//         baseSpots
//             .map((e) => FlSpot(e.x, e.y * progress.clamp(0.0, 1.0)))
//             .toList();

//     return LineChartData(
//       minX: 0,
//       maxX: 4,
//       minY: 0,
//       maxY: 6,
//       gridData: FlGridData(show: false),
//       titlesData: FlTitlesData(
//         leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
//         rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
//         topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
//         bottomTitles: AxisTitles(
//           sideTitles: SideTitles(
//             showTitles: true,
//             getTitlesWidget: (value, meta) {
//               const months = ['Feb', 'Mar', 'Apr', 'May', 'Jun'];
//               if (value.toInt() >= 0 && value.toInt() < months.length) {
//                 return Padding(
//                   padding: const EdgeInsets.only(top: 8),
//                   child: Text(
//                     months[value.toInt()],
//                     style: const TextStyle(color: Colors.grey, fontSize: 12),
//                   ),
//                 );
//               }
//               return const SizedBox.shrink();
//             },
//           ),
//         ),
//       ),
//       borderData: FlBorderData(show: false),
//       lineBarsData: [
//         LineChartBarData(
//           spots: animatedSpots,
//           isCurved: true,
//           barWidth: 3,
//           color: const Color.fromRGBO(136, 84, 208, 1),
//           belowBarData: BarAreaData(
//             show: true,
//             gradient: LinearGradient(
//               colors: [
//                 const Color.fromRGBO(136, 84, 208, 1).withOpacity(0.4),
//                 const Color.fromRGBO(136, 84, 208, 1).withOpacity(0.05),
//               ],
//               begin: Alignment.topCenter,
//               end: Alignment.bottomCenter,
//             ),
//           ),
//           dotData: FlDotData(show: false),
//         ),
//       ],
//     );
//   }
// }
