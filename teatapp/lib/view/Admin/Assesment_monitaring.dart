import 'package:flutter/material.dart';

class AssessmentMonitoringPage extends StatefulWidget {
  const AssessmentMonitoringPage({super.key});

  @override
  State<AssessmentMonitoringPage> createState() =>
      _AssessmentMonitoringPageState();
}

class _AssessmentMonitoringPageState extends State<AssessmentMonitoringPage> {
  String selectedFilter = 'All Assessments';

  // Demo Data
  final List<Map<String, dynamic>> assessments = [
    {
      'name': 'Suhas',
      'status': 'Completed',
      'coach': 'Mahesh',
      'sport': 'Basketball',
      'date': '2024-10-05',
      'score': '92',
      'statusColor': Colors.green,
    },
    {
      'name': 'Shraddha',
      'status': 'Completed',
      'coach': 'Rajnandini',
      'sport': 'Tennis',
      'date': '2024-10-07',
      'score': '85',
      'statusColor': Colors.green,
    },
    {
      'name': 'Shruti',
      'status': 'Ongoing',
      'coach': 'Sofiya',
      'sport': 'Soccer',
      'date': '2024-10-08',
      'progress': 0.65,
      'statusColor': Colors.blue,
    },
    {
      'name': 'Bob',
      'status': 'Ongoing',
      'coach': 'Rocky',
      'sport': 'Swimming',
      'date': '2024-10-08',
      'progress': 0.45,
      'statusColor': Colors.blue,
    },
    {
      'name': 'Rajesh',
      'status': 'Scheduled',
      'coach': 'John',
      'sport': 'Basketball',
      'date': '2024-10-10',
      'statusColor': Colors.amber,
    },
  ];

  @override
  Widget build(BuildContext context) {
    // Filter logic
    List<Map<String, dynamic>> filteredAssessments =
        selectedFilter == 'All Assessments'
            ? assessments
            : assessments.where((a) => a['status'] == selectedFilter).toList();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF6200EE), Color(0xFF9C27B0)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ================= HEADER =================
              const Padding(
                padding: EdgeInsets.all(20.0),
                child: Text(
                  'Assessment Monitoring',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),

              // ======== STATUS CARDS ========
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Row(
                  children: const [
                    Expanded(
                      child: StatusCard(
                        icon: Icons.check_circle,
                        title: 'Completed',
                        count: '2',
                        color: Colors.green,
                      ),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: StatusCard(
                        icon: Icons.access_time,
                        title: 'Ongoing',
                        count: '2',
                        color: Colors.purple,
                      ),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: StatusCard(
                        icon: Icons.schedule,
                        title: 'Scheduled',
                        count: '1',
                        color: Colors.amber,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // ======== FILTER BAR ========
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        for (var filter in [
                          'All Assessments',
                          'Completed',
                          'Ongoing',
                          'Scheduled',
                        ])
                          GestureDetector(
                            onTap:
                                () => setState(() => selectedFilter = filter),
                            child: FilterChipWidget(
                              label: filter,
                              selected: selectedFilter == filter,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // ============== SCROLLABLE CARD SECTION ==============
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children:
                        filteredAssessments
                            .map(
                              (data) => AssessmentCard(
                                name: data['name'],
                                status: data['status'],
                                coach: data['coach'],
                                sport: data['sport'],
                                date: data['date'],
                                score: data['score'],
                                progress: data['progress'],
                                showProgress: data['status'] == 'Ongoing',
                                showScore: data['status'] == 'Completed',
                                showNothing: data['status'] == 'Scheduled',
                                statusColor: data['statusColor'],
                              ),
                            )
                            .toList(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ================= STATUS CARD =================
class StatusCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String count;
  final Color color;

  const StatusCard({
    super.key,
    required this.icon,
    required this.title,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(2, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(height: 6),
          Text(title, style: const TextStyle(fontSize: 14)),
          Text(
            count,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

// ================= FILTER CHIP =================
class FilterChipWidget extends StatelessWidget {
  final String label;
  final bool selected;

  const FilterChipWidget({
    super.key,
    required this.label,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: selected ? Colors.white : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: selected ? Colors.deepPurple : Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// ================= ASSESSMENT CARD =================
class AssessmentCard extends StatelessWidget {
  final String name;
  final String status;
  final String coach;
  final String sport;
  final String date;
  final String? score;
  final double? progress;
  final bool showProgress;
  final bool showScore;
  final bool showNothing;
  final Color statusColor;

  const AssessmentCard({
    super.key,
    required this.name,
    required this.status,
    required this.coach,
    required this.sport,
    required this.date,
    this.score,
    this.progress,
    required this.showProgress,
    required this.showScore,
    required this.showNothing,
    required this.statusColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 6,
            offset: const Offset(2, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ======== Header ========
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                name,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),
          Text(
            'Coach: $coach   •   Sport: $sport   •   Date: $date',
            style: const TextStyle(fontSize: 13, color: Colors.black54),
          ),
          const SizedBox(height: 12),

          // ======== Conditional Sections ========
          if (showProgress) ...[
            const Text('Progress', style: TextStyle(fontSize: 13)),
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: progress ?? 0.0,
              color: Colors.black,
              backgroundColor: Colors.grey[300],
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                '${((progress ?? 0.0) * 100).toInt()}%',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ] else if (showScore) ...[
            Text.rich(
              TextSpan(
                children: [
                  const TextSpan(
                    text: 'Score: ',
                    style: TextStyle(fontSize: 14),
                  ),
                  TextSpan(
                    text: score ?? '-',
                    style: const TextStyle(
                      fontSize: 15,
                      color: Colors.deepPurple,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],

          if (!showNothing) const SizedBox(height: 12),

          // ======== Buttons ========
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(foregroundColor: Colors.black),
                child: const Text('View Details'),
              ),
              if (showScore) ...[
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.download, size: 16),
                  label: const Text('Download'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
