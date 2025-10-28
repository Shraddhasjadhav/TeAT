import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class PlayerPerformancePage extends StatefulWidget {
  const PlayerPerformancePage({super.key});

  @override
  State<PlayerPerformancePage> createState() => _PlayerPerformancePageState();
}

class _PlayerPerformancePageState extends State<PlayerPerformancePage> {
  String selectedSport = 'All Sports';
  String selectedLevel = 'All Levels';
  final FirebaseFirestore _firebaseFirestore = FirebaseFirestore.instance;

  // --- State Variables ---
  List<Map<String, dynamic>> players_data = [];
  bool _isLoading = true; // To show a loading spinner

  final List<String> sports = [
    'All Sports',
    'Basketball',
    'Soccer',
    'Tennis',
    'Swimming',
  ];

  final List<String> levels = [
    'All Levels',
    'Beginner',
    'Intermediate',
    'Advanced',
  ];

  final List<Map<String, dynamic>> players = [
    {
      'name': 'Michael Chen',

      'sport': 'Basketball',

      'level': 'Advanced',

      'score': 92,

      'improvement': '+8%',

      'improved': true,
    },

    {
      'name': 'James Wilson',

      'sport': 'Tennis',

      'level': 'Advanced',

      'score': 85,

      'improvement': '-2%',

      'improved': false,
    },

    {
      'name': 'Emily Davis',

      'sport': 'Soccer',

      'level': 'Intermediate',

      'score': 88,

      'improvement': '+5%',

      'improved': true,
    },

    {
      'name': 'James Wilson',

      'sport': 'Tennis',

      'level': 'Advanced',

      'score': 85,

      'improvement': '-2%',

      'improved': false,
    },

    {
      'name': 'Sarah Johnson',

      'sport': 'Basketball',

      'level': 'Advanced',

      'score': 90,

      'improvement': '+12%',

      'improved': true,
    },
    {
      'name': 'James Wilson',

      'sport': 'Tennis',

      'level': 'Advanced',

      'score': 85,

      'improvement': '-2%',

      'improved': false,
    },

    {
      'name': 'Chris Martinez',

      'sport': 'Swimming',

      'level': 'Beginner',

      'score': 78,

      'improvement': '+6%',

      'improved': true,
    },

    {
      'name': 'Lisa Thompson',

      'sport': 'Soccer',

      'level': 'Intermediate',

      'score': 82,

      'improvement': '+4%',

      'improved': true,
    },
    {
      'name': 'James Wilson',

      'sport': 'Tennis',

      'level': 'Advanced',

      'score': 85,

      'improvement': '-2%',

      'improved': false,
    },
  ];

  @override
  void initState() {
    super.initState();
    _getPlayer();
  }

  // ✅ Fetch data and update state
  _getPlayer() async {
    try {
      QuerySnapshot<Map<String, dynamic>> coach =
          await _firebaseFirestore.collection("Player").get();

      // Clear list before adding (in case this is ever called again)
      players_data.clear();

      for (var ele in coach.docs) {
        players_data.add(ele.data());
      }
    } catch (e) {
      // Handle any errors (like no network)
      print("Error fetching player1 data: $e");
    } finally {
      // ✅ Trigger a rebuild AND stop the loading spinner
      //    even if an error occurred.
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Apply filtering based on dropdown selections
    final filteredPlayers_new =
        players_data.where((p) {
          final matchesSport =
              selectedSport == 'All Sports' || p['Name'] == selectedSport;
          final matchesLevel =
              selectedLevel == 'All Levels' || p['Email'] == selectedLevel;
          return matchesSport && matchesLevel;
        }).toList();
    final filteredPlayers =
        players.where((p) {
          final matchesSport =
              selectedSport == 'All Sports' || p['sport'] == selectedSport;
          final matchesLevel =
              selectedLevel == 'All Levels' || p['level'] == selectedLevel;
          return matchesSport && matchesLevel;
        }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF6B00F7),
      body: SafeArea(
        child: Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF6200EE), Color(0xFF9C27B0)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ===== PAGE TITLE =====
              const Text(
                "Player Performance",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),

              // ===== FILTER BAR =====
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Icon(
                      Icons.filter_list,
                      color: Colors.white.withOpacity(0.9),
                    ),
                    const SizedBox(width: 12),

                    // === Sport Dropdown ===
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: selectedSport,
                        dropdownColor: Colors.white,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        items:
                            sports
                                .map(
                                  (sport) => DropdownMenuItem(
                                    value: sport,
                                    child: Text(sport),
                                  ),
                                )
                                .toList(),
                        onChanged:
                            (value) => setState(() => selectedSport = value!),
                      ),
                    ),
                    const SizedBox(width: 10),

                    // === Level Dropdown ===
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: selectedLevel,
                        dropdownColor: Colors.white,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        items:
                            levels
                                .map(
                                  (lvl) => DropdownMenuItem(
                                    value: lvl,
                                    child: Text(lvl),
                                  ),
                                )
                                .toList(),
                        onChanged:
                            (value) => setState(() => selectedLevel = value!),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // ===== FILTERED PLAYER CARDS =====
              Expanded(
                // ✅ Handle all 3 states: Loading, Empty, and Has Data
                child:
                    _isLoading
                        ? const Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        )
                        : filteredPlayers_new.isEmpty
                        ? const Center(
                          child: Text(
                            "No players found",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 16,
                            ),
                          ),
                        )
                        : ListView.builder(
                          itemCount: filteredPlayers_new.length,
                          itemBuilder: (context, index) {
                            final player1 = filteredPlayers_new[index];
                            final player2 = filteredPlayers[index];

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12.0),
                              child: PlayerCard(
                                name: player1['Name'] ?? 'No Name',
                                sport: player2['sport'] ?? 'Unknown',
                                level: player2['level'] ?? 'Unknown',
                                score: (player2['score'] ?? 0).toInt(),
                                improvement: player2['improvement'] ?? '0%',
                                improved: player1['improved'] ?? false,
                              ),
                            );
                          },
                        ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ===== PLAYER CARD WIDGET (Unchanged) =====
class PlayerCard extends StatelessWidget {
  final String name;
  final String sport;
  final String level;
  final int score;
  final String improvement;
  final bool improved;

  const PlayerCard({
    super.key,
    required this.name,
    required this.sport,
    required this.level,
    required this.score,
    required this.improvement,
    required this.improved,
  });

  Color getLevelColor() {
    switch (level) {
      case 'Advanced':
        return Colors.purpleAccent;
      case 'Intermediate':
        return Colors.lightBlueAccent;
      case 'Beginner':
        return Colors.greenAccent;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black12.withOpacity(0.15),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ===== HEADER ROW =====
          Row(
            children: [
              CircleAvatar(
                backgroundColor: Colors.deepPurpleAccent,
                child: Text(
                  name.split(' ').map((e) => e[0]).take(2).join(),
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(sport, style: const TextStyle(color: Colors.black54)),
                  ],
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: getLevelColor().withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Text(
                  level,
                  style: TextStyle(
                    color: getLevelColor(),
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // ===== SCORE BAR =====
          const Text("Current Score", style: TextStyle(color: Colors.black54)),
          const SizedBox(height: 4),
          Stack(
            children: [
              Container(
                height: 6,
                decoration: BoxDecoration(
                  color: Colors.black12,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              FractionallySizedBox(
                widthFactor: score / 100,
                child: Container(
                  height: 6,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // ===== SCORE + IMPROVEMENT =====
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                score.toString(),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              Row(
                children: [
                  Icon(
                    improved ? Icons.arrow_upward : Icons.arrow_downward,
                    size: 16,
                    color: improved ? Colors.green : Colors.red,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    improvement,
                    style: TextStyle(
                      color: improved ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
