import 'package:teatapp/Model/sports_model.dart';
import 'package:flutter/material.dart';

class SportsPage extends StatefulWidget {
  const SportsPage({super.key});

  @override
  State<SportsPage> createState() => _SportsPageState();
}

class _SportsPageState extends State<SportsPage> {
  final List<SportModel> sportsList = [
    SportModel(
      icon: Icons.directions_run,
      title: "Sprint",
      subtitle: "Speed and acceleration analysis",
      duration: "0 seconds",
      tags: ["Top Speed", "Acceleration", "Form"],
      color: Colors.blue,
    ),
    SportModel(
      icon: Icons.directions_walk,
      title: "Jump",
      subtitle: "Vertical and horizontal jump analysis",
      duration: "0 seconds",
      tags: ["Height", "Power", "Landing"],
      color: Colors.green,
    ),
    SportModel(
      icon: Icons.sports_soccer,
      title: "Football",
      subtitle: "Ball control and movement patterns",
      duration: "0 minutes",
      tags: ["Ball Control", "Agility", "Footwork"],
      color: Colors.orange,
    ),
    SportModel(
      icon: Icons.sports_cricket,
      title: "Cricket",
      subtitle: "Batting and bowling technique",
      duration: "0 minutes",
      tags: ["Technique", "Timing", "Balance"],
      color: Colors.purple,
    ),
  ];

  // Your card background colors list
  final List<Color> cardColorsList = [
    const Color.fromARGB(255, 198, 244, 247),
    const Color.fromARGB(255, 190, 241, 234),
    const Color.fromARGB(255, 245, 210, 224),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(
          top: 100,
          left: 20,
          right: 20,
          bottom: 20,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Column(
                children: [
                  Icon(Icons.emoji_events, size: 50, color: Colors.deepPurple),
                  SizedBox(height: 10),
                  Text(
                    "Select Sport",
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 5),
                  Text(
                    "Choose your sport for specialized analysis",
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  SizedBox(height: 20),
                ],
              ),
            ),

            // Cards with tap and custom cardColorsList backgrounds
            Column(
              children: [
                for (int i = 0; i < sportsList.length; i++)
                  InkWell(
                    onTap: () {},
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 20),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cardColorsList[i % cardColorsList.length],
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: sportsList[i].color,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              sportsList[i].icon,
                              color: Colors.white,
                              size: 30,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  sportsList[i].title,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  sportsList[i].subtitle,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.timer,
                                      size: 16,
                                      color: Colors.grey,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      sportsList[i].duration,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
