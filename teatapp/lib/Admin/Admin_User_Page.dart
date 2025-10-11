import 'package:flutter/material.dart';

class AdminUserPage extends StatefulWidget {
  const AdminUserPage({super.key});

  @override
  State<AdminUserPage> createState() => _AdminUserPageState();
}

class _AdminUserPageState extends State<AdminUserPage> {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        body: SafeArea(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF7F00FF), Color(0xFFE100FF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    'User Management',
                    style: TextStyle(
                      fontSize: 24,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                // Tab Bar with white background and gradient indicator
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const TabBar(
                    indicator: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF7F00FF), Color(0xFFE100FF)],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.all(Radius.circular(30)),
                    ),
                    labelColor: Colors.white,
                    unselectedLabelColor: Colors.black,
                    tabs: [Tab(text: 'Clients'), Tab(text: 'Coaches')],
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: "Search by name or email...",
                      fillColor: Colors.white,
                      filled: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Gradient Button aligned with table width
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 45,
                    child: ElevatedButton(
                      onPressed: () {
                        // TODO: Add user creation logic
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(
                          0xFF7F00FF,
                        ), // Single solid color
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ), // Allow gradient container to show

                        padding: EdgeInsets.zero,
                        elevation: 0,
                      ),
                      child: Ink(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Container(
                          alignment: Alignment.center,
                          constraints: const BoxConstraints(minHeight: 45),
                          child: const Text(
                            "Add New User",
                            style: TextStyle(fontSize: 16, color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    height: 350,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(20),
                        bottom: Radius.circular(20),
                      ),
                    ),
                    child: SizedBox(
                      height: 400, // Fixed height here
                      child: TabBarView(children: [ClientList(), CoachList()]),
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
}

// --------------------- Clients Tab ---------------------
class ClientList extends StatelessWidget {
  final List<Map<String, String>> clients = [
    {'name': 'Alex Thompson', 'email': 'alex.t@email.com', 'status': 'Active'},
    {
      'name': 'Sarah Martinez',
      'email': 'sarah.m@email.com',
      'status': 'Active',
    },
    {'name': 'David Chen', 'email': 'david.c@email.com', 'status': 'Active'},
    {'name': 'Emma Wilson', 'email': 'emma.w@email.com', 'status': 'Blocked'},
    {
      'name': 'Michael Brown',
      'email': 'michael.b@email.com',
      'status': 'Active',
    },
  ];

  ClientList({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: clients.length + 2, // +2 for header and divider
      itemBuilder: (context, index) {
        if (index == 0) {
          // Header Row
          return const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  flex: 4,
                  child: Text(
                    'User',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Status',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Text(
                    'Action',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          );
        } else if (index == 1) {
          return const Divider();
        } else {
          final client = clients[index - 2];
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                Expanded(
                  flex: 4,
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.purple,
                        child: Text(client['name']![0]),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            client['name']!,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            client['email']!,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: StatusBadge(status: client['status']!),
                ),
                Expanded(
                  flex: 1,
                  child: IconButton(
                    icon: const Icon(Icons.more_vert),
                    onPressed: () {
                      // TODO: Add actions like edit, block, etc.
                    },
                  ),
                ),
              ],
            ),
          );
        }
      },
    );
  }
}

// --------------------- Coaches Tab ---------------------
class CoachList extends StatelessWidget {
  final List<Map<String, dynamic>> coaches = [
    {
      'name': 'John Smith',
      'email': 'john.s@email.com',
      'players': 12,
      'status': 'Active',
    },
    {
      'name': 'Lisa Wong',
      'email': 'lisa.w@email.com',
      'players': 15,
      'status': 'Active',
    },
    {
      'name': 'Mike Ross',
      'email': 'mike.r@email.com',
      'players': 10,
      'status': 'Active',
    },
    {
      'name': 'Rachel Green',
      'email': 'rachel.g@email.com',
      'players': 8,
      'status': 'Active',
    },
    {
      'name': 'Tom Anderson',
      'email': 'tom.a@email.com',
      'players': 0,
      'status': 'Blocked',
    },
  ];

  CoachList({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: coaches.length + 2, // +2 for header and divider
      itemBuilder: (context, index) {
        if (index == 0) {
          // Header Row
          return const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text(
                    'Coach',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Assigned',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Status',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: Text(
                    'Actions',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          );
        } else if (index == 1) {
          return const Divider();
        } else {
          final coach = coaches[index - 2];
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.purple,
                        child: Text(coach['name'][0]),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            coach['name'],
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            coach['email'],
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    "${coach['players']} players",
                    style: const TextStyle(color: Colors.blue),
                  ),
                ),
                Expanded(flex: 2, child: StatusBadge(status: coach['status'])),
                Expanded(
                  flex: 1,
                  child: IconButton(
                    icon: const Icon(Icons.more_vert),
                    onPressed: () {
                      // TODO: Add actions like edit, block, etc.
                    },
                  ),
                ),
              ],
            ),
          );
        }
      },
    );
  }
}

// --------------------- Status Badge Widget ---------------------
class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color bgColor =
        status == "Active"
            ? Colors.green[100]!
            : status == "Blocked"
            ? Colors.red[100]!
            : Colors.grey[300]!;

    Color textColor =
        status == "Active"
            ? Colors.green[800]!
            : status == "Blocked"
            ? Colors.red[800]!
            : Colors.black;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}
