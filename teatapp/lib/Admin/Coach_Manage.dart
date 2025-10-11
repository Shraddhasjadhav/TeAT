import 'package:flutter/material.dart';

class CoachManage extends StatefulWidget {
  const CoachManage({super.key});

  @override
  State<CoachManage> createState() => _CoachManageState();
}

class _CoachManageState extends State<CoachManage> {
  final List<Map<String, dynamic>> coaches = [
    {
      "name": "John Smith",
      "email": "john.s@email.com",
      "rating": 4.8,
      "sport": "Basketball",
      "assigned": 12,
      "avgScore": 88,
      "teamProgress": 88,
      "lastLogin": "2 hours ago",
    },
    {
      "name": "Lisa Wong",
      "email": "lisa.w@email.com",
      "rating": 4.9,
      "sport": "Soccer",
      "assigned": 15,
      "avgScore": 92,
      "teamProgress": 92,
      "lastLogin": "30 min ago",
    },
    {
      "name": "Mike Ross",
      "email": "mike.r@email.com",
      "rating": 4.7,
      "sport": "Tennis",
      "assigned": 10,
      "avgScore": 85,
      "teamProgress": 85,
      "lastLogin": "1 hour ago",
    },
    {
      "name": "Rachel Green",
      "email": "rachel.g@email.com",
      "rating": 4.6,
      "sport": "Swimming",
      "assigned": 8,
      "avgScore": 83,
      "teamProgress": 83,
      "lastLogin": "5 hours ago",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF6200EE),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Coach Management',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF6200EE), Color(0xFF9C27B0)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Total Coaches and Button
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 12,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Total Coaches: 4",
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF6200EE),
                    ),
                    child: const Text("Assign Coach to Team"),
                  ),
                ],
              ),
            ),

            // Coach Cards List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16.0),
                itemCount: coaches.length,
                itemBuilder: (context, index) {
                  final coach = coaches[index];
                  return CoachCard(coach: coach);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CoachCard extends StatelessWidget {
  final Map<String, dynamic> coach;

  const CoachCard({super.key, required this.coach});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row: Avatar, Name, Status
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.deepPurple,
                  child: Text(
                    coach["name"].split(" ").map((e) => e[0]).take(2).join(),
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        coach["name"],
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        coach["email"],
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 16),
                          const SizedBox(width: 4),
                          Text(coach["rating"].toString()),
                          const SizedBox(width: 8),
                          Chip(
                            label: Text(coach["sport"]),
                            backgroundColor: Colors.blue.shade50,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green[100],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    "Active",
                    style: TextStyle(color: Colors.green),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            const SizedBox(height: 12),

            // Stats row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStatItem(
                  Icons.person,
                  "Assigned",
                  coach["assigned"].toString(),
                ),
                _buildStatItem(
                  Icons.trending_up,
                  "Avg Score",
                  coach["avgScore"].toString(),
                ),
                _buildStatItem(
                  Icons.star_border,
                  "Rating",
                  coach["rating"].toString(),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Performance bar
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Performance Summary"),
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: coach["teamProgress"] / 100,
                  backgroundColor: Colors.grey[300],
                  color: Colors.deepPurple,
                  minHeight: 6,
                ),
                const SizedBox(height: 4),
                Text("Team Progress: ${coach["teamProgress"]}%"),
              ],
            ),

            const SizedBox(height: 12),

            // Last login and buttons
            Row(
              children: [
                const Text("Last login: "),
                const Spacer(), // pushes the next widget to the far right
                Text(coach["lastLogin"]),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                OutlinedButton(
                  onPressed: () {},
                  child: const Text("View Details"),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6200EE),
                  ),
                  child: const Text(
                    "Manage Players",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, size: 20, color: Colors.deepPurple),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}
