import 'package:flutter/material.dart';
import 'package:teatapp/Model/sports_model.dart';
import 'package:teatapp/view/Athelete/Home_Page.dart';
import 'package:teatapp/view/Athelete/upload.dart';

class SportsPage extends StatefulWidget {
  const SportsPage({super.key});

  @override
  State<SportsPage> createState() => _SportsPageState();
}

class _SportsPageState extends State<SportsPage>
    with SingleTickerProviderStateMixin {
  final List<SportModel> sportsList = [
    SportModel(
      icon: Icons.directions_run,
      title: "Sprint",
      subtitle: "Speed and acceleration analysis",
      duration: "0 seconds",
      tags: ["Top Speed", "Acceleration", "Form"],
      color: Colors.blueAccent,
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
      color: Colors.orangeAccent,
    ),
    SportModel(
      icon: Icons.sports_cricket,
      title: "Cricket",
      subtitle: "Batting and bowling technique",
      duration: "0 minutes",
      tags: ["Technique", "Timing", "Balance"],
      color: Colors.deepPurple,
    ),
  ];

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildAnimatedCard(int i) {
    return ScaleTransition(
      scale: Tween<double>(begin: 0.9, end: 1).animate(
        CurvedAnimation(
          parent: _controller,
          curve: Interval(i * 0.2, 1, curve: Curves.easeOutBack),
        ),
      ),
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) {
                return PoseDetectorApp();
              },
            ),
          );
        },
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          margin: const EdgeInsets.only(bottom: 20),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                sportsList[i].color.withOpacity(0.8),
                sportsList[i].color.withOpacity(0.4),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: sportsList[i].color.withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 600),
                transitionBuilder:
                    (child, anim) =>
                        RotationTransition(turns: anim, child: child),
                child: Icon(
                  sportsList[i].icon,
                  key: ValueKey(sportsList[i].icon),
                  color: Colors.white,
                  size: 40,
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sportsList[i].title,
                        style: const TextStyle(
                          fontSize: 20,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        sportsList[i].subtitle,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(
                            Icons.timer,
                            size: 16,
                            color: Colors.white70,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            sportsList[i].duration,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                color: Colors.white,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff9f9ff),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(
          top: 100,
          left: 20,
          right: 20,
          bottom: 30,
        ),
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.emoji_events,
                      size: 55,
                      color: Colors.deepPurple,
                    ),
                    SizedBox(height: 12),
                    Text(
                      "Select Sport",
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      "Choose your sport for specialized analysis",
                      style: TextStyle(fontSize: 15, color: Colors.grey),
                    ),
                    SizedBox(height: 25),
                  ],
                ),
              ),
              Column(
                children: List.generate(
                  sportsList.length,
                  (i) => _buildAnimatedCard(i),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// import 'package:teatapp/Model/sports_model.dart';
// import 'package:flutter/material.dart';

// class SportsPage extends StatefulWidget {
//   const SportsPage({super.key});

//   @override
//   State<SportsPage> createState() => _SportsPageState();
// }

// class _SportsPageState extends State<SportsPage> {
//   final List<SportModel> sportsList = [
//     SportModel(
//       icon: Icons.directions_run,
//       title: "Sprint",
//       subtitle: "Speed and acceleration analysis",
//       duration: "0 seconds",
//       tags: ["Top Speed", "Acceleration", "Form"],
//       color: Colors.blue,
//     ),
//     SportModel(
//       icon: Icons.directions_walk,
//       title: "Jump",
//       subtitle: "Vertical and horizontal jump analysis",
//       duration: "0 seconds",
//       tags: ["Height", "Power", "Landing"],
//       color: Colors.green,
//     ),
//     SportModel(
//       icon: Icons.sports_soccer,
//       title: "Football",
//       subtitle: "Ball control and movement patterns",
//       duration: "0 minutes",
//       tags: ["Ball Control", "Agility", "Footwork"],
//       color: Colors.orange,
//     ),
//     SportModel(
//       icon: Icons.sports_cricket,
//       title: "Cricket",
//       subtitle: "Batting and bowling technique",
//       duration: "0 minutes",
//       tags: ["Technique", "Timing", "Balance"],
//       color: Colors.purple,
//     ),
//   ];

//   // Your card background colors list
//   final List<Color> cardColorsList = [
//     const Color.fromARGB(255, 198, 244, 247),
//     const Color.fromARGB(255, 190, 241, 234),
//     const Color.fromARGB(255, 245, 210, 224),
//   ];

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.only(
//           top: 100,
//           left: 20,
//           right: 20,
//           bottom: 20,
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Center(
//               child: Column(
//                 children: [
//                   Icon(Icons.emoji_events, size: 50, color: Colors.deepPurple),
//                   SizedBox(height: 10),
//                   Text(
//                     "Select Sport",
//                     style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
//                   ),
//                   SizedBox(height: 5),
//                   Text(
//                     "Choose your sport for specialized analysis",
//                     style: TextStyle(fontSize: 16, color: Colors.grey),
//                   ),
//                   SizedBox(height: 20),
//                 ],
//               ),
//             ),

//             // Cards with tap and custom cardColorsList backgrounds
//             Column(
//               children: [
//                 for (int i = 0; i < sportsList.length; i++)
//                   InkWell(
//                     onTap: () {},
//                     borderRadius: BorderRadius.circular(16),
//                     child: Container(
//                       margin: const EdgeInsets.only(bottom: 20),
//                       padding: const EdgeInsets.all(16),
//                       decoration: BoxDecoration(
//                         color: cardColorsList[i % cardColorsList.length],
//                         borderRadius: BorderRadius.circular(16),
//                       ),
//                       child: Row(
//                         children: [
//                           Container(
//                             padding: const EdgeInsets.all(12),
//                             decoration: BoxDecoration(
//                               color: sportsList[i].color,
//                               borderRadius: BorderRadius.circular(12),
//                             ),
//                             child: Icon(
//                               sportsList[i].icon,
//                               color: Colors.white,
//                               size: 30,
//                             ),
//                           ),
//                           const SizedBox(width: 16),
//                           Expanded(
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   sportsList[i].title,
//                                   style: const TextStyle(
//                                     fontSize: 18,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                                 const SizedBox(height: 4),
//                                 Text(
//                                   sportsList[i].subtitle,
//                                   style: const TextStyle(
//                                     fontSize: 14,
//                                     color: Colors.black87,
//                                   ),
//                                 ),
//                                 const SizedBox(height: 8),
//                                 Row(
//                                   children: [
//                                     const Icon(
//                                       Icons.timer,
//                                       size: 16,
//                                       color: Colors.grey,
//                                     ),
//                                     const SizedBox(width: 4),
//                                     Text(
//                                       sportsList[i].duration,
//                                       style: const TextStyle(
//                                         fontSize: 13,
//                                         color: Colors.grey,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
