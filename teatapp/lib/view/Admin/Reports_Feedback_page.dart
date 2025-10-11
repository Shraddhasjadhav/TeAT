import 'package:flutter/material.dart';

class ReportsFeedbackPage extends StatefulWidget {
  const ReportsFeedbackPage({super.key});

  @override
  _ReportsFeedbackPageState createState() => _ReportsFeedbackPageState();
}

class _ReportsFeedbackPageState extends State<ReportsFeedbackPage> {
  String selectedCategory = 'All Categories';
  final List<String> categories = [
    'All Categories',
    'Performance',
    'App Issues',
    'Suggestions',
  ];

  final List<Map<String, dynamic>> reports = [
    {
      'name': 'Michael Chen',
      'role': 'Player',
      'date': '2024-10-07',
      'category': 'Performance',
      'status': 'Pending',
      'message':
          'The assessment was very thorough. Would love more detailed feedback on technique.',
    },
    {
      'name': 'John Smith',
      'role': 'Coach',
      'date': '2024-10-06',
      'category': 'App Issues',
      'status': 'Pending',
      'message':
          'Sometimes the app lags when uploading video assessments. Please fix.',
    },
    {
      'name': 'Emily Davis',
      'role': 'Player',
      'date': '2024-10-05',
      'category': 'Suggestions',
      'status': 'Resolved',
      'message':
          'It would be great to have a comparison feature to see progress over time.',
    },
    {
      'name': 'Lisa Wong',
      'role': 'Coach',
      'date': '2024-10-04',
      'category': 'Performance',
      'status': 'Resolved',
      'message':
          'Love the new analytics dashboard! Very helpful for tracking player progress.',
    },
    {
      'name': 'Sarah Johnson',
      'role': 'Player',
      'date': '2024-10-03',
      'category': 'Suggestions',
      'status': 'Pending',
      'message':
          'Can we get notifications when our coach reviews our assessment?',
    },
    {
      'name': 'Mike Ross',
      'role': 'Coach',
      'date': '2024-10-02',
      'category': 'App Issues',
      'status': 'Archived',
      'message':
          'The export PDF feature is not working properly on mobile devices.',
    },
  ];

  @override
  Widget build(BuildContext context) {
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
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Reports & Feedback",
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),

                // Summary Cards Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    buildSummaryCard(
                      Icons.chat,
                      "Pending",
                      "3",
                      Colors.amberAccent,
                    ),
                    buildSummaryCard(
                      Icons.check_circle,
                      "Resolved",
                      "2",
                      Colors.greenAccent,
                    ),
                    buildSummaryCard(
                      Icons.archive,
                      "Archived",
                      "1",
                      Colors.grey.shade300,
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Filter Dropdown
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: DropdownButton<String>(
                    value: selectedCategory,
                    isExpanded: true,
                    underline: const SizedBox(),
                    icon: const Icon(Icons.arrow_drop_down),
                    onChanged: (String? newValue) {
                      setState(() {
                        selectedCategory = newValue!;
                      });
                    },
                    items:
                        categories
                            .map(
                              (String category) => DropdownMenuItem<String>(
                                value: category,
                                child: Text(category),
                              ),
                            )
                            .toList(),
                  ),
                ),
                const SizedBox(height: 20),

                // Scrollable Feedback Section
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children:
                          reports
                              .where(
                                (r) =>
                                    selectedCategory == 'All Categories' ||
                                    r['category'] == selectedCategory,
                              )
                              .map((r) => buildFeedbackCard(r))
                              .toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildSummaryCard(
    IconData icon,
    String title,
    String count,
    Color color,
  ) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
            Text(
              count,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildFeedbackCard(Map<String, dynamic> report) {
    Color statusColor;
    switch (report['status']) {
      case 'Resolved':
        statusColor = Colors.green.shade200;
        break;
      case 'Pending':
        statusColor = Colors.amber.shade200;
        break;
      case 'Archived':
        statusColor = Colors.grey.shade300;
        break;
      default:
        statusColor = Colors.grey.shade100;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar
              CircleAvatar(
                radius: 22,
                backgroundColor: Colors.deepPurple.shade100,
                child: Text(
                  report['name'].split(' ').map((e) => e[0]).take(2).join(),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple,
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Main Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      report['name'],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      "${report['role']}  •  ${report['date']}",
                      style: TextStyle(color: Colors.grey[600], fontSize: 13),
                    ),
                    const SizedBox(height: 6),

                    // Tags
                    Row(
                      children: [
                        buildTag(report['category'], Colors.purple.shade100),
                        const SizedBox(width: 8),
                        buildTag(report['status'], statusColor),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Message
          Text(
            report['message'],
            style: const TextStyle(color: Colors.black87),
          ),

          const SizedBox(height: 12),

          // Buttons Row (below feedback)
          Row(
            children: [
              if (report['status'] == 'Pending')
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    onPressed: () {},
                    child: const Text(
                      "Respond",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              if (report['status'] == 'Pending') const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  onPressed: () {},
                  child: Text(
                    report['status'] == 'Archived'
                        ? "Restore"
                        : report['status'] == 'Resolved'
                        ? "Archive"
                        : "Mark Resolved",
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildTag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
      ),
    );
  }
}
