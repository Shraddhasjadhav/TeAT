import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:teatapp/view/Coach/player_profile_screen.dart';

class Player extends StatefulWidget {
  const Player({super.key});

  @override
  State<Player> createState() => _PlayerState();
}

class _PlayerState extends State<Player> {
  final FirebaseFirestore _firebaseFirestore = FirebaseFirestore.instance;
  List<Map<String, dynamic>> player = [];

  final List<String> _sportOptions = [
    "All",
    "BasketBall",
    "Soccer",
    "Tennis",
    "Swimming",
  ];

  String _selectedSport = "All";
  final TextEditingController _controller = TextEditingController();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _getData();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _getData() async {
    try {
      QuerySnapshot<Map<String, dynamic>> snapshot =
          await _firebaseFirestore.collection("Player").get();

      setState(() {
        player =
            snapshot.docs.map((doc) {
              final data = doc.data();
              data["id"] = doc.id;
              return data;
            }).toList();
        _isLoading = false;
      });
      if (player.isNotEmpty) log("First player ID: ${player[0]["id"]}");
    } catch (e) {
      log("Error fetching player data: $e");
    }
  }

  // --- Search + Filter Logic ---
  List<Map<String, dynamic>> get filteredPlayers {
    var list = player;

    if (_selectedSport != "All") {
      list = list.where((p) => p["Sport"] == _selectedSport).toList();
    }

    if (_controller.text.isNotEmpty) {
      list =
          list
              .where(
                (p) => p["Name"].toString().toLowerCase().contains(
                  _controller.text.toLowerCase(),
                ),
              )
              .toList();
    }

    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // --- Gradient Header Background ---
          Container(
            height: 300,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color.fromRGBO(38, 1, 243, 1),
                  Color.fromRGBO(23, 1, 223, 1),
                  Color.fromRGBO(136, 2, 224, 1),
                  Color.fromRGBO(231, 3, 220, 0.7),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(top: 60, left: 20, right: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- Header ---
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(width: 40),
                    Text(
                      "Player Management",
                      style: GoogleFonts.quicksand(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Container(
                      height: 40,
                      width: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.2),
                      ),
                      child: const Icon(Icons.add, color: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // --- Search Bar ---
                TextField(
                  controller: _controller,
                  onChanged: (value) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: "Search Player",
                    filled: true,
                    fillColor: Colors.white,
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // --- Filter Dropdown ---
                Row(children: [_buildFilterDropdown()]),
                const SizedBox(height: 20),

                // --- Player List Section ---
                Expanded(
                  child:
                      _isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : filteredPlayers.isEmpty
                          ? const Center(
                            child: Text(
                              "No players found",
                              style: TextStyle(color: Colors.white),
                            ),
                          )
                          : RefreshIndicator(
                            onRefresh: _getData,
                            child: AnimationLimiter(
                              child: ListView.builder(
                                physics: const BouncingScrollPhysics(
                                  parent: AlwaysScrollableScrollPhysics(),
                                ),
                                itemCount: filteredPlayers.length,
                                itemBuilder: (context, index) {
                                  final data = filteredPlayers[index];
                                  return AnimationConfiguration.staggeredList(
                                    position: index,
                                    duration: const Duration(milliseconds: 375),
                                    child: SlideAnimation(
                                      verticalOffset: 50.0,
                                      child: FadeInAnimation(
                                        child: _buildPlayerCard(data),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- Dropdown Filter Widget ---
  Widget _buildFilterDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: DropdownButton<String>(
        value: _selectedSport,
        underline: const SizedBox(),
        items:
            _sportOptions.map((value) {
              return DropdownMenuItem<String>(value: value, child: Text(value));
            }).toList(),
        onChanged: (newValue) {
          setState(() {
            _selectedSport = newValue!;
          });
        },
      ),
    );
  }

  // --- Player Card Widget ---
  Widget _buildPlayerCard(Map<String, dynamic> data) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
        height: 250,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 2,
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Player Image ---
            ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child:
                  data["ProfileImageURL"] != null
                      ? Image.network(
                        data["ProfileImageURL"],
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                        errorBuilder:
                            (context, error, stackTrace) => const Icon(
                              Icons.person_outline,
                              color: Colors.purple,
                              size: 100,
                            ),
                      )
                      : const Icon(
                        Icons.person_outline,
                        color: Colors.purple,
                        size: 40,
                      ),
            ),
            const SizedBox(width: 15),

            // --- Player Info ---
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name + Status
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        data["Name"] ?? "Unknown",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green.shade100,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          data["status"] ?? 'Loading...',
                          style: TextStyle(
                            color: Colors.green.shade800,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    data["Sport"] ?? "Not Provided",
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const Spacer(),
                  const Text(
                    'Performance',
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 5),

                  // --- Progress Bar ---
                  LinearProgressIndicator(
                    value: 0.88,
                    backgroundColor: Colors.grey.shade300,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Colors.indigo,
                    ),
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  const SizedBox(height: 5),
                  const Align(
                    alignment: Alignment.centerRight,
                    child: Text("88%"),
                  ),
                  const Spacer(),

                  // --- Buttons ---
                  Row(
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder:
                                  (context) =>
                                      PlayerProfileScreen(playerData: data),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurple.shade600,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text('View Profile'),
                      ),
                      const Spacer(),
                      Icon(Icons.crop_square, color: Colors.grey.shade600),
                      const SizedBox(width: 10),
                      Icon(Icons.people_alt, color: Colors.grey.shade600),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
