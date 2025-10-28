// import 'dart:developer';
// import 'dart:io';
// import 'dart:typed_data';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:teatapp/view/Athelete/Coach_profile_screen.dart';

// class FindCoachScreen extends StatefulWidget {
//   const FindCoachScreen({super.key});

//   @override
//   State<FindCoachScreen> createState() => _FindCoachScreenState();
// }

// class _FindCoachScreenState extends State<FindCoachScreen> {
//   final ImagePicker _imagePicker = ImagePicker();
//   XFile? selectedImgFile;
//   Uint8List? selectedImgBytes; // for Web

//   // Sample coach data (for UI demo)
//   final List<Map<String, dynamic>> coaches = [
//     {
//       "name": "Dr. Michael Torres",
//       "specialty": "Performance & Recovery",
//       "experience": "12 yrs",
//       "athletes": "147",
//       "rating": "96%",
//       "price": "\$85/session",
//       "available": true,
//     },
//     {
//       "name": "Marcus Johnson",
//       "specialty": "Speed & Agility",
//       "experience": "10 yrs",
//       "athletes": "124",
//       "rating": "92%",
//       "price": "\$80/session",
//       "available": true,
//     },
//     {
//       "name": "Sarah Chen",
//       "specialty": "Strength & Conditioning",
//       "experience": "8 yrs",
//       "athletes": "98",
//       "rating": "94%",
//       "price": "\$75/session",
//       "available": true,
//     },
//     {
//       "name": "Emma Rodriguez",
//       "specialty": "Endurance Training",
//       "experience": "7 yrs",
//       "athletes": "86",
//       "rating": "91%",
//       "price": "\$70/session",
//       "available": true,
//     },
//     {
//       "name": "David Kim",
//       "specialty": "Olympic Weightlifting",
//       "experience": "15 yrs",
//       "athletes": "203",
//       "rating": "97%",
//       "price": "\$95/session",
//       "available": false,
//     },
//   ];

//   Future<void> _pickAvatarImage() async {
//     selectedImgFile = await _imagePicker.pickImage(source: ImageSource.gallery);

//     if (selectedImgFile != null && kIsWeb) {
//       selectedImgBytes = await selectedImgFile!.readAsBytes();
//     }

//     log("Selected Image: ${selectedImgFile?.path}");
//     setState(() {});
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF7F8FC),
//       appBar: AppBar(
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//         centerTitle: true,
//         title: Text(
//           "Find Your Coach",
//           style: GoogleFonts.poppins(
//             color: Colors.black87,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//       ),
//       body: SingleChildScrollView(
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // 🔹 Header Section
//             Container(
//               width: double.infinity,
//               padding: const EdgeInsets.all(20),
//               decoration: const BoxDecoration(
//                 gradient: LinearGradient(
//                   colors: [Color(0xFF4E3FFF), Color(0xFF7A64FF)],
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                 ),
//                 borderRadius: BorderRadius.vertical(
//                   bottom: Radius.circular(30),
//                 ),
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     "Find Your Coach",
//                     style: GoogleFonts.poppins(
//                       color: Colors.white,
//                       fontSize: 20,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                   const SizedBox(height: 6),
//                   Text(
//                     "Choose from our elite professionals",
//                     style: GoogleFonts.poppins(
//                       color: Colors.white70,
//                       fontSize: 13,
//                     ),
//                   ),
//                   const SizedBox(height: 20),
//                   // 🔹 Search Bar
//                   Container(
//                     padding: const EdgeInsets.symmetric(horizontal: 16),
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(30),
//                     ),
//                     child: Row(
//                       children: [
//                         const Icon(Icons.search, color: Colors.grey),
//                         const SizedBox(width: 10),
//                         Expanded(
//                           child: TextField(
//                             decoration: InputDecoration(
//                               hintText: "Search by name or specialty",
//                               border: InputBorder.none,
//                               hintStyle: GoogleFonts.poppins(
//                                 color: Colors.grey,
//                               ),
//                             ),
//                           ),
//                         ),
//                         Container(
//                           padding: const EdgeInsets.all(8),
//                           decoration: const BoxDecoration(
//                             color: Color(0xFF7A64FF),
//                             shape: BoxShape.circle,
//                           ),
//                           child: const Icon(
//                             Icons.filter_list,
//                             color: Colors.white,
//                             size: 18,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),

//             const SizedBox(height: 20),

//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 16),
//               child: Text(
//                 "All Coaches",
//                 style: GoogleFonts.poppins(
//                   fontWeight: FontWeight.w600,
//                   fontSize: 15,
//                 ),
//               ),
//             ),

//             const SizedBox(height: 10),

//             // 🔹 Coach Cards
//             for (var coach in coaches)
//               _buildCoachCard(
//                 context,
//                 name: coach["name"],
//                 specialty: coach["specialty"],
//                 experience: coach["experience"],
//                 athletes: coach["athletes"],
//                 rating: coach["rating"],
//                 price: coach["price"],
//                 available: coach["available"],
//               ),

//             const SizedBox(height: 30),
//           ],
//         ),
//       ),
//     );
//   }

//   // 🔹 Coach Card Widget
//   Widget _buildCoachCard(
//     BuildContext context, {
//     required String name,
//     required String specialty,
//     required String experience,
//     required String athletes,
//     required String rating,
//     required String price,
//     required bool available,
//   }) {
//     return Container(
//       margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: Colors.blue.withOpacity(0.1)),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black12.withOpacity(0.05),
//             blurRadius: 8,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           Row(
//             children: [
//               GestureDetector(
//                 onTap: _pickAvatarImage,
//                 child: ClipRRect(
//                   borderRadius: BorderRadius.circular(50),
//                   child:
//                       selectedImgFile == null
//                           ? Image.network(
//                             "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_960_720.png",
//                             height: 70,
//                             width: 70,
//                             fit: BoxFit.cover,
//                           )
//                           : kIsWeb
//                           ? Image.memory(
//                             selectedImgBytes!,
//                             height: 70,
//                             width: 70,
//                             fit: BoxFit.cover,
//                           )
//                           : Image.file(
//                             File(selectedImgFile!.path),
//                             height: 70,
//                             width: 70,
//                             fit: BoxFit.cover,
//                           ),
//                 ),
//               ),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       name,
//                       style: GoogleFonts.poppins(
//                         fontWeight: FontWeight.w600,
//                         fontSize: 14,
//                       ),
//                     ),
//                     Text(
//                       specialty,
//                       style: GoogleFonts.poppins(
//                         fontSize: 12,
//                         color: Colors.blueAccent,
//                       ),
//                     ),
//                     const SizedBox(height: 4),
//                     Row(
//                       children: [
//                         const Icon(Icons.star, color: Colors.amber, size: 14),
//                         Text(
//                           rating,
//                           style: GoogleFonts.poppins(
//                             fontSize: 12,
//                             color: Colors.black54,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 12),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 "Experience: $experience",
//                 style: GoogleFonts.poppins(fontSize: 12),
//               ),
//               Text(
//                 "Athletes: $athletes",
//                 style: GoogleFonts.poppins(fontSize: 12),
//               ),
//             ],
//           ),
//           const SizedBox(height: 12),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 "Starting from\n$price",
//                 style: GoogleFonts.poppins(fontSize: 12),
//               ),
//               ElevatedButton(
//                 onPressed:
//                     available
//                         ? () {
//                           Navigator.of(context).push(
//                             MaterialPageRoute(
//                               builder: (context) => CoachDashboard(),
//                             ),
//                           );
//                         }
//                         : null,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor:
//                       available ? const Color(0xFF4E3FFF) : Colors.grey[300],
//                   foregroundColor: available ? Colors.white : Colors.grey[700],
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 20,
//                     vertical: 8,
//                   ),
//                 ),
//                 child: Text(
//                   available ? "Choose Coach" : "Unavailable",
//                   style: GoogleFonts.poppins(fontSize: 12),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// }
import 'dart:developer';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:teatapp/view/Athelete/Coach_profile_screen.dart';

class FindCoachScreen extends StatefulWidget {
  const FindCoachScreen({super.key});

  @override
  State<FindCoachScreen> createState() => _FindCoachScreenState();
}

class _FindCoachScreenState extends State<FindCoachScreen> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _getData();
  }

  final ImagePicker _imagePicker = ImagePicker();
  FirebaseFirestore _firebaseFirestore = FirebaseFirestore.instance;
  XFile? selectedImgFile;
  String searchQuery = "";

  _getData() async {
    QuerySnapshot<Map<String, dynamic>> data =
        await _firebaseFirestore.collection("Player").get();
    for (var ele in data.docs) {
      coach.add(ele.data());
    }
  }

  List<Map<String, dynamic>> coach = [];
  // Sample coach data (for UI demo)
  final List<Map<String, dynamic>> coaches = [
    {
      "name": "Dr. Michael Torres",
      "specialty": "Performance & Recovery",
      "experience": "12 yrs",
      "athletes": "147",
      "rating": "96%",
      "price": "\$85/session",
      "available": true,
    },
    {
      "name": "Marcus Johnson",
      "specialty": "Speed & Agility",
      "experience": "10 yrs",
      "athletes": "124",
      "rating": "92%",
      "price": "\$80/session",
      "available": true,
    },
    {
      "name": "Sarah Chen",
      "specialty": "Strength & Conditioning",
      "experience": "8 yrs",
      "athletes": "98",
      "rating": "94%",
      "price": "\$75/session",
      "available": true,
    },
    {
      "name": "Emma Rodriguez",
      "specialty": "Endurance Training",
      "experience": "7 yrs",
      "athletes": "86",
      "rating": "91%",
      "price": "\$70/session",
      "available": true,
    },
    {
      "name": "David Kim",
      "specialty": "Olympic Weightlifting",
      "experience": "15 yrs",
      "athletes": "203",
      "rating": "97%",
      "price": "\$95/session",
      "available": false,
    },
  ];

  // ✅ Works for Android/iOS emulator
  Future<void> _pickAvatarImage() async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
      );

      if (pickedFile != null) {
        setState(() {
          selectedImgFile = pickedFile;
        });
        log("Selected image path: ${pickedFile.path}");
      } else {
        log("No image selected");
      }
    } catch (e) {
      log("Error picking image: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    // 🔍 Filter coaches based on search
    final filteredCoaches =
        coaches.where((coach_map) {
          final name = coach_map["name"].toString().toLowerCase();
          final specialty = coach_map["specialty"].toString().toLowerCase();
          final query = searchQuery.toLowerCase();
          return name.contains(query) || specialty.contains(query);
        }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "Find Your Coach",
          style: GoogleFonts.poppins(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🔹 Header Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF4E3FFF), Color(0xFF7A64FF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(30),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Find Your Coach",
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Choose from our elite professionals",
                    style: GoogleFonts.poppins(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // 🔹 Search Bar
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.search, color: Colors.grey),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            onChanged: (value) {
                              setState(() {
                                searchQuery = value;
                              });
                            },
                            decoration: InputDecoration(
                              hintText: "Search by name or specialty",
                              border: InputBorder.none,
                              hintStyle: GoogleFonts.poppins(
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            color: Color(0xFF7A64FF),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.filter_list,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                "All Coaches",
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
            ),

            const SizedBox(height: 10),

            // 🔹 Coach Cards
            if (filteredCoaches.isEmpty)
              Padding(
                padding: const EdgeInsets.all(20),
                child: Center(
                  child: Text(
                    "No coaches found",
                    style: GoogleFonts.poppins(color: Colors.grey),
                  ),
                ),
              )
            else
              for (var coach in filteredCoaches)
                _buildCoachCard(
                  context,
                  name: coach["name"],
                  specialty: coach["specialty"],
                  experience: coach["experience"],
                  athletes: coach["athletes"],
                  rating: coach["rating"],
                  price: coach["price"],
                  available: coach["available"],
                ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // 🔹 Coach Card Widget
  Widget _buildCoachCard(
    BuildContext context, {
    required String name,
    required String specialty,
    required String experience,
    required String athletes,
    required String rating,
    required String price,
    required bool available,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.blue.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black12.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: _pickAvatarImage,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(50),
                  child:
                      selectedImgFile == null
                          ? Image.network(
                            "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_960_720.png",
                            height: 70,
                            width: 70,
                            fit: BoxFit.cover,
                          )
                          : Image.file(
                            File(selectedImgFile!.path),
                            height: 70,
                            width: 70,
                            fit: BoxFit.cover,
                          ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      specialty,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.blueAccent,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 14),
                        Text(
                          rating,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Experience: $experience",
                style: GoogleFonts.poppins(fontSize: 12),
              ),
              Text(
                "Athletes: $athletes",
                style: GoogleFonts.poppins(fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Starting from\n$price",
                style: GoogleFonts.poppins(fontSize: 12),
              ),
              ElevatedButton(
                onPressed:
                    available
                        ? () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const CoachDashboard(),
                            ),
                          );
                        }
                        : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      available ? const Color(0xFF4E3FFF) : Colors.grey[300],
                  foregroundColor: available ? Colors.white : Colors.grey[700],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                ),
                child: Text(
                  available ? "Choose Coach" : "Unavailable",
                  style: GoogleFonts.poppins(fontSize: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
