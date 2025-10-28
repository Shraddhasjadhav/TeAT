import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

// AdminUserPage remains unchanged as its logic was correct.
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
// REFACTORED to use FutureBuilder
class ClientList extends StatefulWidget {
  final String searchQuery;
  const ClientList({super.key, required this.searchQuery});

  @override
  State<ClientList> createState() => _ClientListState();
}

class _ClientListState extends State<ClientList> {
  final FirebaseFirestore _firebaseFirestore = FirebaseFirestore.instance;
  // ADDED: Store the Future in a state variable to prevent re-fetching on every build
  late Future<QuerySnapshot<Map<String, dynamic>>> _playerFuture;

  @override
  void initState() {
    super.initState();
    // CHANGED: Initialize the future here instead of calling _getData
    _playerFuture = _firebaseFirestore.collection("Player").get();
    log("ClientList: initState - Fetching Players");
  }

  @override
  Widget build(BuildContext context) {
    log("ClientList: build");

    // CHANGED: Use FutureBuilder to handle loading, error, and data states
    return FutureBuilder<QuerySnapshot<Map<String, dynamic>>>(
      future: _playerFuture,
      builder: (context, snapshot) {
        // Handle loading state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        // Handle error state
        if (snapshot.hasError) {
          log("ClientList Error: ${snapshot.error}");
          return const Center(
            child: Text("An error occurred loading clients."),
          );
        }

        // Handle no data state
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text("No clients found."));
        }

        // --- Data successfully loaded ---
        // FIXED: Process the data directly from the snapshot.
        // This solves the logical error where you manually added "status: Active".
        // We now assume the 'status' field comes from the Firestore document.
        final allPlayers =
            snapshot.data!.docs.map((doc) => doc.data()).toList();

        final filtered =
            allPlayers.where((c) {
              // ADDED: Null-safety checks
              final name = (c['Name'] ?? '').toLowerCase();
              final email = (c['Email'] ?? '').toLowerCase();
              return name.contains(widget.searchQuery) ||
                  email.contains(widget.searchQuery);
            }).toList();

        // ADDED: Show a message if search yields no results
        if (filtered.isEmpty && widget.searchQuery.isNotEmpty) {
          return Center(
            child: Text("No clients match '${widget.searchQuery}'."),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: filtered.length + 2, // +2 for header and divider
          itemBuilder: (context, index) {
            if (index == 0) {
              // Header row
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
              // ADDED: Null safety checks for data access
              final String name = client['Name'] ?? 'No Name';
              final String email = client['Email'] ?? 'No Email';
              final String status = client['status'] ?? 'Unknown';

              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: Colors.purple,
                            child: Text(name.isNotEmpty ? name[0] : '?'),
                          ),
                          const SizedBox(width: 8),
                          // ADDED: Flexible to prevent text overflow
                          Flexible(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _highlightedText(name, widget.searchQuery),
                                _highlightedText(
                                  email,
                                  widget.searchQuery,
                                  isEmail: true,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(flex: 2, child: StatusBadge(status: status)),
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
      },
    );
  }

  // highlightedText method is unchanged
  Widget _highlightedText(String text, String query, {bool isEmail = false}) {
    if (query.isEmpty || !text.toLowerCase().contains(query)) {
      return Text(
        text,
        style: TextStyle(
          fontSize: isEmail ? 12 : 14,
          color: isEmail ? Colors.grey : Colors.black,
        ),
        overflow: TextOverflow.ellipsis, // ADDED: Prevent overflow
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
      overflow: TextOverflow.ellipsis, // ADDED: Prevent overflow
    );
  }
}

// --------------------- Coaches ---------------------
// REFACTORED: Converted from StatelessWidget to StatefulWidget to fetch data
class CoachList extends StatefulWidget {
  final String searchQuery;
  const CoachList({super.key, required this.searchQuery});

  @override
  State<CoachList> createState() => _CoachListState();
}

class _CoachListState extends State<CoachList> {
  // ADDED: Firestore instance and Future variable
  final FirebaseFirestore _firebaseFirestore = FirebaseFirestore.instance;
  late Future<QuerySnapshot<Map<String, dynamic>>> _coachFuture;

  @override
  void initState() {
    super.initState();
    // ADDED: Fetch data from "Coach" collection (adjust collection name if different)
    _coachFuture = _firebaseFirestore.collection("Coach").get();
    log("CoachList: initState - Fetching Coaches");
  }

  // REMOVED: The hardcoded 'coaches' list is no longer needed
  // final List<Map<String, dynamic>> coaches = [ ... ];

  @override
  Widget build(BuildContext context) {
    log("CoachList: build");

    // ADDED: FutureBuilder to fetch and display live data
    return FutureBuilder<QuerySnapshot<Map<String, dynamic>>>(
      future: _coachFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          log("CoachList Error: ${snapshot.error}");
          return const Center(
            child: Text("An error occurred loading coaches."),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text("No coaches found."));
        }

        // FIXED: Process data from snapshot, not hardcoded list
        final allCoaches =
            snapshot.data!.docs.map((doc) => doc.data()).toList();

        final filtered =
            allCoaches.where((c) {
              final name = (c['Name'] ?? '').toLowerCase();
              final email = (c['Email'] ?? '').toLowerCase();
              return name.contains(widget.searchQuery) ||
                  email.contains(widget.searchQuery);
            }).toList();

        if (filtered.isEmpty && widget.searchQuery.isNotEmpty) {
          return Center(
            child: Text("No coaches match '${widget.searchQuery}'."),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: filtered.length + 2,
          itemBuilder: (context, index) {
            if (index == 0) {
              // Header row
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
              // ADDED: Null safety checks
              final String name = coach['Name'] ?? 'No Name';
              final String email = coach['Email'] ?? 'No Email';
              final String status = coach['status'] ?? 'Unknown';
              final int players = coach['players'] ?? 0;

              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: Colors.purple,
                            child: Text(name.isNotEmpty ? name[0] : '?'),
                          ),
                          const SizedBox(width: 8),
                          // ADDED: Flexible to prevent text overflow
                          Flexible(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _highlightedText(name, widget.searchQuery),
                                _highlightedText(
                                  email,
                                  widget.searchQuery,
                                  isEmail: true,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        "$players players",
                        style: const TextStyle(color: Colors.blue),
                      ),
                    ),
                    Expanded(flex: 2, child: StatusBadge(status: status)),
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
      },
    );
  }

  // highlightedText method is unchanged, but copied here for completeness
  Widget _highlightedText(String text, String query, {bool isEmail = false}) {
    if (query.isEmpty || !text.toLowerCase().contains(query)) {
      return Text(
        text,
        style: TextStyle(
          fontSize: isEmail ? 12 : 14,
          color: isEmail ? Colors.grey : Colors.black,
        ),
        overflow: TextOverflow.ellipsis,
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
      overflow: TextOverflow.ellipsis,
    );
  }
}

// --------------------- Status Badge ---------------------
// StatusBadge remains unchanged as its logic was correct.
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
