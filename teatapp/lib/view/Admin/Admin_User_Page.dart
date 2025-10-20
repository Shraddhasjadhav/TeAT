import 'package:flutter/material.dart';

class AdminUserPage extends StatefulWidget {
  const AdminUserPage({super.key});

  @override
  State<AdminUserPage> createState() => _AdminUserPageState();
}

class _AdminUserPageState extends State<AdminUserPage> {
  final TextEditingController _searchController = TextEditingController();
  String searchQuery = '';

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
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() {
                        searchQuery = value.toLowerCase();
                      });
                    },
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
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 45,
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7F00FF),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        "Add New User",
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(20),
                          bottom: Radius.circular(20),
                        ),
                      ),
                      child: TabBarView(
                        children: [
                          ClientList(searchQuery: searchQuery),
                          CoachList(searchQuery: searchQuery),
                        ],
                      ),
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

// --------------------- Clients ---------------------
class ClientList extends StatelessWidget {
  final String searchQuery;
  ClientList({super.key, required this.searchQuery});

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

  @override
  Widget build(BuildContext context) {
    final filtered =
        clients.where((c) {
          final name = c['name']!.toLowerCase();
          final email = c['email']!.toLowerCase();
          return name.contains(searchQuery) || email.contains(searchQuery);
        }).toList();

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: filtered.length + 2,
      itemBuilder: (context, index) {
        if (index == 0) {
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
          final client = filtered[index - 2];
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
                          _highlightedText(client['name']!, searchQuery),
                          _highlightedText(
                            client['email']!,
                            searchQuery,
                            isEmail: true,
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
                    onPressed: () {},
                  ),
                ),
              ],
            ),
          );
        }
      },
    );
  }

  Widget _highlightedText(String text, String query, {bool isEmail = false}) {
    if (query.isEmpty || !text.toLowerCase().contains(query)) {
      return Text(
        text,
        style: TextStyle(
          fontSize: isEmail ? 12 : 14,
          color: isEmail ? Colors.grey : Colors.black,
        ),
      );
    }

    final start = text.toLowerCase().indexOf(query);
    final end = start + query.length;

    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: text.substring(0, start),
            style: TextStyle(
              fontSize: isEmail ? 12 : 14,
              color: isEmail ? Colors.grey : Colors.black,
            ),
          ),
          TextSpan(
            text: text.substring(start, end),
            style: TextStyle(
              backgroundColor: Colors.yellowAccent,
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: isEmail ? 12 : 14,
            ),
          ),
          TextSpan(
            text: text.substring(end),
            style: TextStyle(
              fontSize: isEmail ? 12 : 14,
              color: isEmail ? Colors.grey : Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------- Coaches ---------------------
class CoachList extends StatelessWidget {
  final String searchQuery;
  CoachList({super.key, required this.searchQuery});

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

  @override
  Widget build(BuildContext context) {
    final filtered =
        coaches.where((c) {
          final name = c['name'].toLowerCase();
          final email = c['email'].toLowerCase();
          return name.contains(searchQuery) || email.contains(searchQuery);
        }).toList();

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: filtered.length + 2,
      itemBuilder: (context, index) {
        if (index == 0) {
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
          final coach = filtered[index - 2];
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
                          _highlightedText(coach['name'], searchQuery),
                          _highlightedText(
                            coach['email'],
                            searchQuery,
                            isEmail: true,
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
                    onPressed: () {},
                  ),
                ),
              ],
            ),
          );
        }
      },
    );
  }

  Widget _highlightedText(String text, String query, {bool isEmail = false}) {
    if (query.isEmpty || !text.toLowerCase().contains(query)) {
      return Text(
        text,
        style: TextStyle(
          fontSize: isEmail ? 12 : 14,
          color: isEmail ? Colors.grey : Colors.black,
        ),
      );
    }

    final start = text.toLowerCase().indexOf(query);
    final end = start + query.length;

    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: text.substring(0, start),
            style: TextStyle(
              fontSize: isEmail ? 12 : 14,
              color: isEmail ? Colors.grey : Colors.black,
            ),
          ),
          TextSpan(
            text: text.substring(start, end),
            style: TextStyle(
              backgroundColor: Colors.yellowAccent,
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: isEmail ? 12 : 14,
            ),
          ),
          TextSpan(
            text: text.substring(end),
            style: TextStyle(
              fontSize: isEmail ? 12 : 14,
              color: isEmail ? Colors.grey : Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}

// --------------------- Status Badge ---------------------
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
