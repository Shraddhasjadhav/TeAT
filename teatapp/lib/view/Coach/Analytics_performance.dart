import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:teatapp/view/Athelete/Sports_Page.dart';
import 'dart:math';

import 'package:teatapp/view/Athelete/result.dart';

class AnalyticsPerformance extends StatefulWidget {
  const AnalyticsPerformance({super.key});

  @override
  State<AnalyticsPerformance> createState() => _CoachHomeState();
}

class _CoachHomeState extends State<AnalyticsPerformance>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late AnimationController _bgController;
  late AnimationController _graphController;
  late Animation<double> _fadeAnim;
  late Animation<double> _scaleAnim;
  late Animation<double> _bgAnim;

  final List<String?> _sportOptions = [
    "All",
    "1 month",
    "2 month",
    "6 month",
    "1 year",
  ];
  String? _selectiveIndex;
  final List<String?> _sportOptions2 = [
    "All",
    "1 month",
    "2 month",
    "6 month",
    "1 year",
  ];
  String? _selectiveIndex2;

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
                          _buildButton(),
                          const SizedBox(height: 20),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                color: Colors.white,
                              ),
                              child: _buildBar(),
                            ),
                          ),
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
            backgroundColor: Colors.black,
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

  Widget _buildButton() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.all(2.0),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                foregroundColor: Colors.black,
              ),
              onPressed: () {},
              child: Text("Overview"),
            ),
          ),
          const SizedBox(width: 20),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,

              foregroundColor: Colors.black,
            ),
            onPressed: () {},
            child: Text("Performance"),
          ),
          const SizedBox(width: 20),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.grey,
              shadowColor: Colors.transparent,
              foregroundColor: Colors.black,
            ),
            onPressed: () {},
            child: Text("Comparison"),
          ),
        ],
      ),
    );
  }

  // 🧢 Header Section
  Widget _buildHeader() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.arrow_back, size: 30),
                    SizedBox(width: 20),
                    Text(
                      "Report & Analytics",
                      style: GoogleFonts.quicksand(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const CircleAvatar(
              radius: 26,
              backgroundColor: Colors.white30,
              child: Icon(Icons.sports_soccer, color: Colors.white, size: 28),
            ),
          ],
        ),
        SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [_buildFilterDropdown()],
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

  Widget _buildFilterDropdown() {
    return Container(
      height: 40,

      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: DropdownButton<String>(
        value: _selectiveIndex,
        underline: const SizedBox(),
        items:
            _sportOptions.map<DropdownMenuItem<String>>((String? value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(value!),
              );
            }).toList(),
        onChanged: (String? newValue) {
          setState(() {
            _selectiveIndex = newValue!;
          });
        },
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
                  icon: Icons.trending_up,
                  label: "Average Performance",
                  value: "${speed.toStringAsFixed(1)} km/h",
                  color: cardColorsList[0],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildShimmerCard(
                  icon: Icons.calendar_view_month_rounded,
                  label: "Improvement Rate",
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
                  icon: Icons.people_alt_rounded,
                  label: "Active Players",
                  value: "$injuryRisk",
                  color: cardColorsList[2],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildShimmerCard(
                  icon: Icons.emoji_events,
                  label: "Success Rate",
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
              "AnalyticsPerformance",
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

  Widget _buildBar() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: AspectRatio(
        aspectRatio: 1.6,
        child: BarChart(
          // 1. The main data for the chart
          BarChartData(
            backgroundColor: Colors.white,
            alignment: BarChartAlignment.spaceAround,
            maxY: 20, // The max value on the Y-axis
            // --- Styling and Titles ---
            titlesData: _buildTitles(),
            gridData: const FlGridData(show: false),
            borderData: FlBorderData(show: false),
            // --- Bar Data ---
            barGroups: _generateBarGroups(),
            // --- Touch Interaction ---
            barTouchData: BarTouchData(
              enabled: true,
              touchTooltipData: BarTouchTooltipData(
                getTooltipItem: (group, groupIndex, rod, rodIndex) {
                  String weekDay = _getWeekDay(group.x);
                  return BarTooltipItem(
                    '$weekDay\n',
                    const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                    children: <TextSpan>[
                      TextSpan(
                        text: (rod.toY - 1).toString(),
                        style: const TextStyle(
                          color: Colors.yellow,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<BarChartGroupData> _generateBarGroups() {
    return [
      _makeGroupData(0, 5), // Mon
      _makeGroupData(1, 12), // Tue
      _makeGroupData(2, 8), // Wed
      _makeGroupData(3, 11), // Thu
      _makeGroupData(4, 15), // Fri
      _makeGroupData(5, 6), // Sat
      _makeGroupData(6, 7), // Sun
    ];
  }

  // 3. Helper function to create a single bar group
  BarChartGroupData _makeGroupData(int x, double y) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y, // The value (height) of the bar
          color: Colors.deepPurple,
          width: 22,
          borderRadius: BorderRadius.circular(6),
        ),
      ],
    );
  }

  // 4. Function to configure the titles on the axes
  FlTitlesData _buildTitles() {
    return FlTitlesData(
      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          getTitlesWidget: (double value, TitleMeta meta) {
            return SideTitleWidget(
              axisSide: meta.axisSide,
              space: 4.0,
              child: Text(_getWeekDay(value.toInt())),
            );
          },
          reservedSize: 32,
        ),
      ),
      leftTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 40,
          getTitlesWidget: (double value, TitleMeta meta) {
            if (value % 5 == 0) {
              // Show titles at intervals of 5
              return Text(
                '${value.toInt()}',
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              );
            }
            return const Text('');
          },
        ),
      ),
    );
  }

  // Helper to get weekday string from index
  String _getWeekDay(int value) {
    switch (value) {
      case 0:
        return 'Mo';
      case 1:
        return 'Tu';
      case 2:
        return 'We';
      case 3:
        return 'Th';
      case 4:
        return 'Fr';
      case 5:
        return 'Sa';
      case 6:
        return 'Su';
      default:
        return '';
    }
  }
}
