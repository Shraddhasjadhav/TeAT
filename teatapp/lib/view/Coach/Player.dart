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
  final List<String?> _sportOptions = [
    "All",
    "BasketBall",
    "Soccer",
    "Tennis",
    "Swimmimg",
  ];
  String? _selectiveIndex;
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    setState(() {
      _getData();
      _selectiveIndex = _sportOptions[0];
    });

    _getData(); // Set an initial value
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  _getData() async {
    QuerySnapshot<Map<String, dynamic>> playerData =
        await _firebaseFirestore.collection("Player").get();
    int index = 0;
    setState(() {
      for (var ele in playerData.docs) {
        player.add(ele.data());
        player[index]["id"] = ele.id;
        index++;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    log("${player[0]["id"]}");
    return Scaffold(
      body: Stack(
        children: [
          Container(
            height: 300,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color.fromRGBO(38, 1, 243, 1),
                  Color.fromRGBO(23, 1, 223, 1),
                  Color.fromRGBO(136, 2, 224, 1),
                  Color.fromRGBO(231, 3, 220, 0.702),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 60.0, left: 20, right: 20),
            child: Column(
              children: [
                // --- Header ---
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(width: 40),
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
                      child: const Icon(
                        Icons.add,
                        size: 20,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // --- Search Bar ---
                TextField(
                  controller: _controller,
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
                // --- Filter Dropdowns ---
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildFilterDropdown(),
                    // Duplicated for example
                  ],
                ),
                const SizedBox(height: 20),
                // --- Animated Player List ---
                Expanded(
                  child: AnimationLimiter(
                    // 2. Wrap ListView with AnimationLimiter
                    child: ListView.builder(
                      itemCount: player.length,
                      itemBuilder: (context, index) {
                        // 3. Wrap each item with animation widgets
                        return AnimationConfiguration.staggeredList(
                          position: index,
                          duration: const Duration(milliseconds: 375),
                          child: SlideAnimation(
                            verticalOffset: 50.0,
                            child: FadeInAnimation(
                              child: _buildPlayerCard(
                                index,
                              ), // Your card widget
                            ),
                          ),
                        );
                      },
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

  // Helper widget for the filter dropdowns to reduce code duplication
  Widget _buildFilterDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: DropdownButton<String>(
        value: _selectiveIndex,
        underline: const SizedBox(),
        items:
            _sportOptions.map<DropdownMenuItem<String>>((String? value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(value!),
              );
            }).toList(),
        onChanged: (String? newValue) {
          setState(() {
            _selectiveIndex = newValue!;
          });
        },
      ),
    );
  }

  // Extracted your player card into its own method for clarity
  Widget _buildPlayerCard(int index) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 5),
      child: Container(
        height: 250,
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15.0),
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
            // Left Side: Avatar
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: Colors.deepPurple.shade400,
                borderRadius: BorderRadius.circular(15.0),
              ),
              child: const Center(
                child: Icon(
                  Icons.person_outline,
                  color: Colors.white,
                  size: 40,
                ),
              ),
            ),
            const SizedBox(width: 15),
            // Right Side: Details Column
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ... (Rest of your player card content)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        player[index]["Name"] ?? "Loading",
                        style: TextStyle(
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
                          'Active',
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
                    player[index]["Sport"] ?? "Not Provided",
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const Spacer(),
                  const Text(
                    'Performance',
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 5),
                  LinearProgressIndicator(
                    value: 0.88,
                    backgroundColor: Colors.grey.shade300,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Colors.black,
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
                  Row(
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder:
                                  (context) => PlayerProfileScreen(
                                    playerData: player[index],
                                  ),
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
                        child: Text('View Profile'),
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
        // ... (The rest of your container's child Row)
      ),
    );
  }
}

// import 'package:ffi/ffi.dart';

// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:google_fonts/google_fonts.dart';

// class Player extends StatefulWidget {
//   const Player({super.key});

//   @override
//   State<Player> createState() => _PlayerState();
// }

// class _PlayerState extends State<Player> {
//   final List<String?> _sportOptions = [
//     "All",
//     "BasketBall",
//     "Soccer",
//     "Tennis",
//     "Swimmimg",
//   ];
//   String? _selectiveIndex;

//   TextEditingController _controller = TextEditingController();
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Stack(
//         children: [
//           Container(
//             height: 300,
//             width: 500,
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 colors: [
//                   Color.fromRGBO(38, 1, 243, 1),
//                   Color.fromRGBO(23, 1, 223, 1),
//                   Color.fromRGBO(136, 2, 224, 1),
//                   Color.fromRGBO(231, 3, 220, 0.702),
//                 ],
//               ),
//             ),
//           ),
//           Container(
//             height: double.infinity,
//             width: double.infinity,

//             child: Padding(
//               padding: const EdgeInsets.only(top: 80.0, left: 20, right: 10),
//               child: Column(
//                 children: [
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.start,
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Container(
//                         height: 40,
//                         width: 40,
//                         decoration: BoxDecoration(
//                           shape: BoxShape.circle,
//                           color: Colors.grey,
//                         ),
//                         child: Icon(Icons.arrow_back, size: 20),
//                       ),
//                       SizedBox(width: 20),
//                       Text(
//                         "Player Manegement",
//                         style: GoogleFonts.quicksand(
//                           color: Colors.white,
//                           fontSize: 30,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       SizedBox(width: 20),
//                       Container(
//                         height: 40,
//                         width: 40,
//                         decoration: BoxDecoration(
//                           shape: BoxShape.circle,
//                           color: Colors.grey,
//                         ),
//                         child: Icon(Icons.add, size: 20, color: Colors.white),
//                       ),
//                     ],
//                   ),
//                   SizedBox(height: 20),
//                   Container(
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(20),
//                     ),
//                     child: TextField(
//                       controller: _controller,

//                       decoration: InputDecoration(
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                         label: Text("Search Player"),
//                         prefixIcon: Icon(Icons.search),
//                       ),
//                     ),
//                   ),
//                   SizedBox(height: 10),
//                   Row(
//                     children: [
//                       Container(
//                         height: 45,
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 15,
//                           vertical: 1,
//                         ),

//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           borderRadius: BorderRadius.circular(20),
//                         ),

//                         child: DropdownButton<String>(
//                           value: _selectiveIndex,
//                           underline: const SizedBox(),
//                           items:
//                               _sportOptions.map<DropdownMenuItem<String>>((
//                                 String? value,
//                               ) {
//                                 return DropdownMenuItem<String>(
//                                   value: value,
//                                   child: Text(value!),
//                                 );
//                               }).toList(),
//                           onChanged: (String? newValue) {
//                             setState(() {
//                               _selectiveIndex = newValue!;
//                             });
//                           },
//                         ),
//                       ),
//                       SizedBox(width: 40),
//                       Container(
//                         height: 45,
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 15,
//                           vertical: 1,
//                         ),

//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           borderRadius: BorderRadius.circular(20),
//                         ),

//                         child: DropdownButton<String>(
//                           value: _selectiveIndex,
//                           underline: const SizedBox(),
//                           items:
//                               _sportOptions.map<DropdownMenuItem<String>>((
//                                 String? value,
//                               ) {
//                                 return DropdownMenuItem<String>(
//                                   value: value,
//                                   child: Text(value!),
//                                 );
//                               }).toList(),
//                           onChanged: (String? newValue) {
//                             setState(() {
//                               _selectiveIndex = newValue!;
//                             });
//                           },
//                         ),
//                       ),
//                     ],
//                   ),
//                   SizedBox(height: 40),
//                   Container(
//                     height: 600,
//                     width: 500,
//                     decoration: BoxDecoration(
//                       borderRadius: BorderRadius.circular(20),
//                     ),
//                     child: ListView.builder(
//                       itemCount: 2,
//                       itemBuilder: (context, index) {
//                         return Padding(
//                           padding: const EdgeInsets.only(top: 10, bottom: 5),
//                           child: Container(
//                             height: 250,
//                             width: 500,
//                             // Or Card for elevation and default rounding
//                             padding: const EdgeInsets.all(16.0),
//                             decoration: BoxDecoration(
//                               color: Colors.white,
//                               borderRadius: BorderRadius.circular(15.0),
//                               boxShadow: [
//                                 BoxShadow(
//                                   color: Colors.grey.withOpacity(0.2),
//                                   spreadRadius: 2,
//                                   blurRadius: 5,
//                                   offset: const Offset(
//                                     0,
//                                     3,
//                                   ), // changes position of shadow
//                                 ),
//                               ],
//                             ),
//                             child: Row(
//                               crossAxisAlignment:
//                                   CrossAxisAlignment
//                                       .start, // Align content to the top
//                               children: [
//                                 // 1. Left Side: Avatar
//                                 Container(
//                                   width: 70,
//                                   height: 70,
//                                   decoration: BoxDecoration(
//                                     color:
//                                         Colors
//                                             .deepPurple
//                                             .shade400, // Background color for the avatar
//                                     borderRadius: BorderRadius.circular(15.0),
//                                   ),
//                                   child: const Center(
//                                     child: Icon(Icons.abc_outlined),
//                                   ),
//                                 ),
//                                 const SizedBox(
//                                   width: 15,
//                                 ), // Space between avatar and details
//                                 // 2. Right Side: Details Column
//                                 Expanded(
//                                   // Allows the column to take remaining width
//                                   child: Column(
//                                     crossAxisAlignment:
//                                         CrossAxisAlignment.start,
//                                     mainAxisSize:
//                                         MainAxisSize
//                                             .min, // To keep the column from taking too much height
//                                     children: [
//                                       // Name and Active status
//                                       Row(
//                                         children: [
//                                           const Text(
//                                             'Alex Johnson',
//                                             style: TextStyle(
//                                               fontSize: 18,
//                                               fontWeight: FontWeight.bold,
//                                               color: Colors.black87,
//                                             ),
//                                           ),
//                                           const Spacer(), // Pushes "Active" to the right
//                                           Container(
//                                             padding: const EdgeInsets.symmetric(
//                                               horizontal: 8,
//                                               vertical: 4,
//                                             ),
//                                             decoration: BoxDecoration(
//                                               color: Colors.green.shade100,
//                                               borderRadius:
//                                                   BorderRadius.circular(5),
//                                             ),
//                                             child: const Text(
//                                               'Active',
//                                               style: TextStyle(
//                                                 fontSize: 12,
//                                                 color: Colors.green,
//                                                 fontWeight: FontWeight.bold,
//                                               ),
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                       const SizedBox(height: 4),

//                                       // Sport and Position
//                                       Text(
//                                         'Basketball • Point Guard',
//                                         style: TextStyle(
//                                           fontSize: 14,
//                                           color: Colors.grey.shade600,
//                                         ),
//                                       ),
//                                       const SizedBox(height: 10),

//                                       // Performance Label
//                                       const Text(
//                                         'Performance',
//                                         style: TextStyle(
//                                           fontSize: 13,
//                                           color: Colors.black87,
//                                           fontWeight: FontWeight.w500,
//                                         ),
//                                       ),
//                                       const SizedBox(height: 5),

//                                       // Performance Bar
//                                       LinearProgressIndicator(
//                                         value: 0.88, // 88%
//                                         backgroundColor: Colors.grey.shade300,
//                                         valueColor:
//                                             AlwaysStoppedAnimation<Color>(
//                                               Colors.black,
//                                             ),
//                                         minHeight: 8,
//                                         borderRadius: BorderRadius.circular(5),
//                                       ),
//                                       // The 88% text next to the progress bar (adjust positioning as needed)
//                                       Align(
//                                         alignment: Alignment.centerRight,
//                                         child: Text(
//                                           '88%',
//                                           style: TextStyle(
//                                             fontSize: 13,
//                                             color: Colors.black87,
//                                             fontWeight: FontWeight.w500,
//                                           ),
//                                         ),
//                                       ),
//                                       const SizedBox(height: 15),

//                                       // View Profile Button and Icons
//                                       Row(
//                                         children: [
//                                           ElevatedButton(
//                                             onPressed: () {
//                                               // Handle button tap
//                                             },
//                                             style: ElevatedButton.styleFrom(
//                                               backgroundColor:
//                                                   Colors
//                                                       .deepPurple
//                                                       .shade600, // Button background color
//                                               foregroundColor:
//                                                   Colors.white, // Text color
//                                               padding:
//                                                   const EdgeInsets.symmetric(
//                                                     horizontal: 20,
//                                                     vertical: 12,
//                                                   ),
//                                               shape: RoundedRectangleBorder(
//                                                 borderRadius:
//                                                     BorderRadius.circular(10),
//                                               ),
//                                             ),
//                                             child: const Text('View Profile'),
//                                           ),
//                                           const Spacer(), // Pushes icons to the right
//                                           Icon(
//                                             Icons.crop_square,
//                                             color: Colors.grey.shade600,
//                                           ),
//                                           const SizedBox(width: 10),
//                                           Icon(
//                                             Icons.people_alt,
//                                             color: Colors.grey.shade600,
//                                           ),
//                                         ],
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         );
//                       },
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
