// // import 'dart:developer';
// // import 'dart:io';
// // import 'package:flutter/material.dart';
// // import 'package:google_fonts/google_fonts.dart';
// // import 'package:firebase_auth/firebase_auth.dart';
// // import 'package:cloud_firestore/cloud_firestore.dart';
// // import 'package:image_picker/image_picker.dart';
// // import 'package:teatapp/view/Athelete/LoginScreen.dart';
// // import 'package:teatapp/view/Athelete/Setting_Page.dart';
// // import 'package:teatapp/view/Coach/coach_BottomNavigationBar.dart';

// // class PlayerProfile extends StatefulWidget {
// //   const PlayerProfile({super.key});

// //   @override
// //   State<PlayerProfile> createState() => _PlayerProfileState();
// // }

// // class _PlayerProfileState extends State<PlayerProfile>
// //     with SingleTickerProviderStateMixin {
// //   int _selectedTabIndex = 0;
// //   late AnimationController _animationController;
// //   late Animation<double> _fadeAnimation;
// //   late Animation<Offset> _slideAnimation;

// //   final ImagePicker _imagePicker = ImagePicker();
// //   XFile? selectedImgFile;

// //   // Player data variables
// //   String name = '';
// //   String email = '';
// //   String phone = '';
// //   String dob = '';
// //   String gender = '';

// //   bool isLoading = true;

// //   // Text controllers
// //   final TextEditingController nameController = TextEditingController();
// //   final TextEditingController emailController = TextEditingController();
// //   final TextEditingController phoneController = TextEditingController();
// //   final TextEditingController dobController = TextEditingController();
// //   final TextEditingController genderController = TextEditingController();

// //   Future<void> _pickAvatarImage() async {
// //     try {
// //       final pickedFile = await _imagePicker.pickImage(
// //         source: ImageSource.gallery,
// //       );

// //       if (pickedFile != null) {
// //         setState(() {
// //           selectedImgFile = pickedFile;
// //         });
// //         log("✅ Selected image path: ${pickedFile.path}");
// //       } else {
// //         log("⚠️ No image selected");
// //       }
// //     } catch (e) {
// //       log("⚠️ Error picking image: $e");
// //     }
// //   }

// //   @override
// //   void initState() {
// //     super.initState();
// //     _animationController = AnimationController(
// //       vsync: this,
// //       duration: const Duration(milliseconds: 700),
// //     );

// //     _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
// //       CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
// //     );

// //     _slideAnimation = Tween<Offset>(
// //       begin: const Offset(0, 0.3),
// //       end: Offset.zero,
// //     ).animate(
// //       CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
// //     );

// //     _animationController.forward();

// //     _loadPlayerData();
// //   }

// //   // ✅ Load player data from Firestore
// //   Future<void> _loadPlayerData() async {
// //     setState(() => isLoading = true);
// //     try {
// //       User? user = FirebaseAuth.instance.currentUser;
// //       if (user != null) {
// //         DocumentSnapshot<Map<String, dynamic>> doc =
// //             await FirebaseFirestore.instance
// //                 .collection("Player")
// //                 .doc(user.uid)
// //                 .get();

// //         if (doc.exists) {
// //           log("✅ Player data found");
// //           setState(() {
// //             name = doc.data()?["Name"] ?? "";
// //             email = doc.data()?["Email"] ?? "";
// //             phone = doc.data()?["Mobile"] ?? "";
// //             dob = doc.data()?["DateOfBirth"] ?? "";
// //             gender = doc.data()?["Gender"] ?? "";
// //           });
// //         } else {
// //           log("⚠️ No Player document found for this user");
// //         }
// //       }
// //     } catch (e) {
// //       log("⚠️ Error loading player data: $e");
// //     } finally {
// //       setState(() => isLoading = false);
// //     }
// //   }

// //   @override
// //   void dispose() {
// //     _animationController.dispose();
// //     nameController.dispose();
// //     emailController.dispose();
// //     phoneController.dispose();
// //     dobController.dispose();
// //     genderController.dispose();
// //     super.dispose();
// //   }

// //   // ─────────────── MAIN UI ───────────────
// //   @override
// //   Widget build(BuildContext context) {
// //     if (isLoading) {
// //       return const Scaffold(
// //         backgroundColor: Colors.white,
// //         body: Center(
// //           child: CircularProgressIndicator(color: Colors.deepPurple),
// //         ),
// //       );
// //     }

// //     return Scaffold(
// //       appBar: _buildAppBar(),
// //       body: SingleChildScrollView(
// //         child: Padding(
// //           padding: const EdgeInsets.all(16.0),
// //           child: Column(
// //             children: [
// //               _buildTabBar(),
// //               const SizedBox(height: 24),
// //               FadeTransition(
// //                 opacity: _fadeAnimation,
// //                 child: SlideTransition(
// //                   position: _slideAnimation,
// //                   child: _buildProfilePictureCard(),
// //                 ),
// //               ),
// //               const SizedBox(height: 24),
// //               FadeTransition(
// //                 opacity: _fadeAnimation,
// //                 child: SlideTransition(
// //                   position: _slideAnimation,
// //                   child: _buildProfileInfoCard(),
// //                 ),
// //               ),
// //               const SizedBox(height: 24),
// //               FadeTransition(
// //                 opacity: _fadeAnimation,
// //                 child: ElevatedButton(
// //                   onPressed: () async {
// //                     await FirebaseAuth.instance.signOut();
// //                     Navigator.of(context).pushAndRemoveUntil(
// //                       MaterialPageRoute(
// //                         builder: (context) => const LoginScreen(),
// //                       ),
// //                       (route) => false,
// //                     );
// //                   },
// //                   style: ElevatedButton.styleFrom(
// //                     backgroundColor: const Color.fromARGB(255, 253, 86, 147),
// //                     foregroundColor: Colors.black,
// //                     elevation: 0,
// //                     shape: RoundedRectangleBorder(
// //                       borderRadius: BorderRadius.circular(10),
// //                     ),
// //                     minimumSize: const Size(200, 50),
// //                   ),
// //                   child: const Text("Sign Out"),
// //                 ),
// //               ),
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   // ─────────────── APP BAR ───────────────
// //   PreferredSizeWidget _buildAppBar() {
// //     return AppBar(
// //       leading: GestureDetector(
// //         onTap: () {
// //           Navigator.of(context).pushReplacement(
// //             MaterialPageRoute(
// //               builder: (context) => const CoachBottomnavigationbar(),
// //             ),
// //           );
// //         },
// //         child: const Icon(Icons.arrow_back, color: Colors.white),
// //       ),
// //       title: const Text(
// //         'Settings',
// //         style: TextStyle(
// //           color: Colors.white,
// //           fontWeight: FontWeight.bold,
// //           fontSize: 22,
// //         ),
// //       ),
// //       actions: [
// //         IconButton(
// //           icon: const Icon(Icons.settings, color: Colors.white),
// //           tooltip: "Settings",
// //           onPressed: () {
// //             Navigator.of(context).push(
// //               MaterialPageRoute(builder: (context) => const SettingPage()),
// //             );
// //           },
// //         ),
// //       ],
// //       flexibleSpace: Container(
// //         decoration: const BoxDecoration(
// //           gradient: LinearGradient(
// //             colors: [
// //               Color.fromRGBO(38, 1, 243, 1),
// //               Color.fromRGBO(23, 1, 223, 1),
// //               Color.fromRGBO(136, 2, 224, 1),
// //               Color.fromRGBO(231, 3, 220, 0.702),
// //             ],
// //             begin: Alignment.topLeft,
// //             end: Alignment.bottomRight,
// //           ),
// //         ),
// //       ),
// //       elevation: 0,
// //       centerTitle: true,
// //     );
// //   }

// //   // ─────────────── TAB BAR ───────────────
// //   Widget _buildTabBar() {
// //     return Container(
// //       padding: const EdgeInsets.all(4),
// //       decoration: BoxDecoration(
// //         color: Colors.white,
// //         borderRadius: BorderRadius.circular(30),
// //         boxShadow: [
// //           BoxShadow(
// //             color: Colors.grey.withOpacity(0.2),
// //             spreadRadius: 2,
// //             blurRadius: 8,
// //             offset: const Offset(0, 3),
// //           ),
// //         ],
// //       ),
// //       child: Row(
// //         children: [
// //           _buildTabItem(0, 'Profile'),
// //           _buildTabItem(1, 'Notifications'),
// //           _buildTabItem(2, 'Preferences'),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildTabItem(int index, String title) {
// //     final isSelected = _selectedTabIndex == index;
// //     return Expanded(
// //       child: GestureDetector(
// //         onTap: () => setState(() => _selectedTabIndex = index),
// //         child: AnimatedContainer(
// //           duration: const Duration(milliseconds: 300),
// //           padding: const EdgeInsets.symmetric(vertical: 12),
// //           decoration: BoxDecoration(
// //             color: isSelected ? Colors.deepPurple.shade50 : Colors.transparent,
// //             borderRadius: BorderRadius.circular(25),
// //           ),
// //           child: Text(
// //             title,
// //             textAlign: TextAlign.center,
// //             style: TextStyle(
// //               color:
// //                   isSelected ? const Color(0xFF6A11CB) : Colors.grey.shade600,
// //               fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
// //             ),
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   // ─────────────── PROFILE PICTURE CARD ───────────────
// //   Widget _buildProfilePictureCard() {
// //     return Card(
// //       elevation: 4,
// //       shadowColor: Colors.grey.withOpacity(0.2),
// //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
// //       child: Padding(
// //         padding: const EdgeInsets.all(20.0),
// //         child: Row(
// //           children: [
// //             GestureDetector(
// //               onTap: _pickAvatarImage,
// //               child: ClipRRect(
// //                 borderRadius: BorderRadius.circular(50),
// //                 child:
// //                     selectedImgFile == null
// //                         ? Image.network(
// //                           "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_960_720.png",
// //                           height: 70,
// //                           width: 70,
// //                           fit: BoxFit.cover,
// //                         )
// //                         : Image.file(
// //                           File(selectedImgFile!.path),
// //                           height: 70,
// //                           width: 70,
// //                           fit: BoxFit.cover,
// //                         ),
// //               ),
// //             ),
// //             const SizedBox(width: 20),
// //             const Expanded(
// //               child: Column(
// //                 crossAxisAlignment: CrossAxisAlignment.start,
// //                 children: [
// //                   Text(
// //                     'Profile Picture',
// //                     style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
// //                   ),
// //                   SizedBox(height: 4),
// //                   Text(
// //                     'Update your profile photo',
// //                     style: TextStyle(color: Colors.grey, fontSize: 14),
// //                   ),
// //                 ],
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   // ─────────────── PROFILE INFO CARD ───────────────
// //   Widget _buildProfileInfoCard() {
// //     return Card(
// //       elevation: 4,
// //       shadowColor: Colors.grey.withOpacity(0.2),
// //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
// //       child: Padding(
// //         padding: const EdgeInsets.all(20.0),
// //         child: Column(
// //           children: [
// //             Row(
// //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //               children: [
// //                 const Text(
// //                   'Profile Information',
// //                   style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
// //                 ),
// //                 TextButton.icon(
// //                   onPressed: _showEditBottomSheet,
// //                   icon: const Icon(Icons.edit, size: 16),
// //                   label: const Text('Edit'),
// //                   style: TextButton.styleFrom(
// //                     foregroundColor: const Color(0xFF6A11CB),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //             const SizedBox(height: 20),
// //             _buildInfoRow('Full Name', name),
// //             _buildInfoRow('Email', email),
// //             _buildInfoRow('Phone Number', phone),
// //             _buildInfoRow('Date Of Birth', dob),
// //             _buildInfoRow('Gender', gender, isLast: true),
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildInfoRow(String label, String value, {bool isLast = false}) {
// //     return Padding(
// //       padding: EdgeInsets.only(bottom: isLast ? 0 : 16.0),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Text(
// //             label,
// //             style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
// //           ),
// //           const SizedBox(height: 4),
// //           Container(
// //             width: double.infinity,
// //             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
// //             decoration: BoxDecoration(
// //               color: Colors.grey.shade100,
// //               borderRadius: BorderRadius.circular(10),
// //               border: Border.all(color: Colors.grey.shade200),
// //             ),
// //             child: Text(
// //               value.isNotEmpty ? value : "—",
// //               style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   // ─────────────── EDIT BOTTOM SHEET ───────────────
// //   void _showEditBottomSheet() {
// //     nameController.text = name;
// //     emailController.text = email;
// //     phoneController.text = phone;
// //     dobController.text = dob;
// //     genderController.text = gender;

// //     showModalBottomSheet(
// //       context: context,
// //       isScrollControlled: true,
// //       shape: const RoundedRectangleBorder(
// //         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
// //       ),
// //       builder: (context) {
// //         return Padding(
// //           padding: EdgeInsets.only(
// //             left: 16,
// //             right: 16,
// //             top: 20,
// //             bottom: MediaQuery.of(context).viewInsets.bottom + 20,
// //           ),
// //           child: SingleChildScrollView(
// //             child: Column(
// //               children: [
// //                 const Text(
// //                   "Edit Profile Information",
// //                   style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
// //                 ),
// //                 const SizedBox(height: 16),
// //                 _buildTextField('Full Name', nameController),
// //                 _buildTextField('Email', emailController),
// //                 _buildTextField('Phone Number', phoneController),
// //                 _buildTextField('Date Of Birth', dobController),
// //                 _buildTextField('Gender', genderController),
// //                 const SizedBox(height: 20),
// //                 ElevatedButton(
// //                   onPressed: () async {
// //                     try {
// //                       User? user = FirebaseAuth.instance.currentUser;
// //                       if (user != null) {
// //                         await FirebaseFirestore.instance
// //                             .collection("Player")
// //                             .doc(user.uid)
// //                             .update({
// //                               "Name": nameController.text,
// //                               "Email": emailController.text,
// //                               "Mobile": phoneController.text,
// //                               "DateOfBirth": dobController.text,
// //                               "Gender": genderController.text,
// //                             });
// //                       }
// //                       setState(() {
// //                         name = nameController.text;
// //                         email = emailController.text;
// //                         phone = phoneController.text;
// //                         dob = dobController.text;
// //                         gender = genderController.text;
// //                       });
// //                       Navigator.pop(context);
// //                     } catch (e) {
// //                       log("⚠️ Error updating player: $e");
// //                     }
// //                   },
// //                   style: ElevatedButton.styleFrom(
// //                     backgroundColor: const Color(0xFF6A11CB),
// //                     foregroundColor: Colors.white,
// //                     minimumSize: const Size(double.infinity, 50),
// //                     shape: RoundedRectangleBorder(
// //                       borderRadius: BorderRadius.circular(12),
// //                     ),
// //                   ),
// //                   child: const Text("Submit"),
// //                 ),
// //               ],
// //             ),
// //           ),
// //         );
// //       },
// //     );
// //   }

// //   Widget _buildTextField(String label, TextEditingController controller) {
// //     return Padding(
// //       padding: const EdgeInsets.only(bottom: 12),
// //       child: TextField(
// //         controller: controller,
// //         decoration: InputDecoration(
// //           labelText: label,
// //           border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
// //         ),
// //       ),
// //     );
// //   }
// // }
// import 'dart:developer';
// import 'dart:io';
// import 'dart:typed_data';
// import 'package:flutter/foundation.dart' show kIsWeb;
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:teatapp/view/Athelete/LoginScreen.dart';
// import 'package:teatapp/view/Athelete/Setting_Page.dart';
// import 'package:teatapp/view/Coach/coach_BottomNavigationBar.dart';

// class PlayerProfile extends StatefulWidget {
//   const PlayerProfile({super.key});

//   @override
//   State<PlayerProfile> createState() => _PlayerProfileState();
// }

// class _PlayerProfileState extends State<PlayerProfile>
//     with SingleTickerProviderStateMixin {
//   int _selectedTabIndex = 0;
//   late AnimationController _animationController;
//   late Animation<double> _fadeAnimation;
//   late Animation<Offset> _slideAnimation;

//   final ImagePicker _imagePicker = ImagePicker();
//   XFile? selectedImgFile;
//   Uint8List? webImage; // For web image bytes

//   // Player data variables
//   String name = '';
//   String email = '';
//   String phone = '';
//   String dob = '';
//   String gender = '';

//   bool isLoading = true;

//   // Text controllers
//   final TextEditingController nameController = TextEditingController();
//   final TextEditingController emailController = TextEditingController();
//   final TextEditingController phoneController = TextEditingController();
//   final TextEditingController dobController = TextEditingController();
//   final TextEditingController genderController = TextEditingController();

//   // ✅ Image Picker that works on both Web and Mobile
//   Future<void> _pickAvatarImage() async {
//     try {
//       final pickedFile = await _imagePicker.pickImage(
//         source: ImageSource.gallery,
//       );
//       if (pickedFile != null) {
//         if (kIsWeb) {
//           // For Web: read image as bytes
//           final bytes = await pickedFile.readAsBytes();
//           setState(() {
//             webImage = bytes;
//             selectedImgFile = pickedFile;
//           });
//           log("✅ Selected web image: ${pickedFile.name}");
//         } else {
//           // For Mobile: use File path
//           setState(() {
//             selectedImgFile = pickedFile;
//           });
//           log("✅ Selected image path: ${pickedFile.path}");
//         }
//       } else {
//         log("⚠️ No image selected");
//       }
//     } catch (e) {
//       log("⚠️ Error picking image: $e");
//     }
//   }

//   @override
//   void initState() {
//     super.initState();
//     _animationController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 700),
//     );

//     _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
//     );

//     _slideAnimation = Tween<Offset>(
//       begin: const Offset(0, 0.3),
//       end: Offset.zero,
//     ).animate(
//       CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
//     );

//     _animationController.forward();

//     _loadPlayerData();
//   }

//   // ✅ Load player data from Firestore
//   Future<void> _loadPlayerData() async {
//     setState(() => isLoading = true);
//     try {
//       User? user = FirebaseAuth.instance.currentUser;
//       if (user != null) {
//         DocumentSnapshot<Map<String, dynamic>> doc =
//             await FirebaseFirestore.instance
//                 .collection("Player")
//                 .doc(user.uid)
//                 .get();

//         if (doc.exists) {
//           log("✅ Player data found");
//           setState(() {
//             name = doc.data()?["Name"] ?? "";
//             email = doc.data()?["Email"] ?? "";
//             phone = doc.data()?["Mobile"] ?? "";
//             dob = doc.data()?["DateOfBirth"] ?? "";
//             gender = doc.data()?["Gender"] ?? "";
//           });
//         } else {
//           log("⚠️ No Player document found for this user");
//         }
//       }
//     } catch (e) {
//       log("⚠️ Error loading player data: $e");
//     } finally {
//       setState(() => isLoading = false);
//     }
//   }

//   @override
//   void dispose() {
//     _animationController.dispose();
//     nameController.dispose();
//     emailController.dispose();
//     phoneController.dispose();
//     dobController.dispose();
//     genderController.dispose();
//     super.dispose();
//   }

//   // ─────────────── MAIN UI ───────────────
//   @override
//   Widget build(BuildContext context) {
//     if (isLoading) {
//       return const Scaffold(
//         backgroundColor: Colors.white,
//         body: Center(
//           child: CircularProgressIndicator(color: Colors.deepPurple),
//         ),
//       );
//     }

//     return Scaffold(
//       appBar: _buildAppBar(),
//       body: SingleChildScrollView(
//         child: Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: Column(
//             children: [
//               _buildTabBar(),
//               const SizedBox(height: 24),
//               FadeTransition(
//                 opacity: _fadeAnimation,
//                 child: SlideTransition(
//                   position: _slideAnimation,
//                   child: _buildProfilePictureCard(),
//                 ),
//               ),
//               const SizedBox(height: 24),
//               FadeTransition(
//                 opacity: _fadeAnimation,
//                 child: SlideTransition(
//                   position: _slideAnimation,
//                   child: _buildProfileInfoCard(),
//                 ),
//               ),
//               const SizedBox(height: 24),
//               FadeTransition(
//                 opacity: _fadeAnimation,
//                 child: ElevatedButton(
//                   onPressed: () async {
//                     await FirebaseAuth.instance.signOut();
//                     Navigator.of(context).pushAndRemoveUntil(
//                       MaterialPageRoute(
//                         builder: (context) => const LoginScreen(),
//                       ),
//                       (route) => false,
//                     );
//                   },
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: const Color.fromARGB(255, 253, 86, 147),
//                     foregroundColor: Colors.black,
//                     elevation: 0,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     minimumSize: const Size(200, 50),
//                   ),
//                   child: const Text("Sign Out"),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   // ─────────────── APP BAR ───────────────
//   PreferredSizeWidget _buildAppBar() {
//     return AppBar(
//       leading: GestureDetector(
//         onTap: () {
//           Navigator.of(context).pushReplacement(
//             MaterialPageRoute(
//               builder: (context) => const CoachBottomnavigationbar(),
//             ),
//           );
//         },
//         child: const Icon(Icons.arrow_back, color: Colors.white),
//       ),
//       title: const Text(
//         'Settings',
//         style: TextStyle(
//           color: Colors.white,
//           fontWeight: FontWeight.bold,
//           fontSize: 22,
//         ),
//       ),
//       actions: [
//         IconButton(
//           icon: const Icon(Icons.settings, color: Colors.white),
//           tooltip: "Settings",
//           onPressed: () {
//             Navigator.of(context).push(
//               MaterialPageRoute(builder: (context) => const SettingPage()),
//             );
//           },
//         ),
//       ],
//       flexibleSpace: Container(
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             colors: [
//               Color.fromRGBO(38, 1, 243, 1),
//               Color.fromRGBO(23, 1, 223, 1),
//               Color.fromRGBO(136, 2, 224, 1),
//               Color.fromRGBO(231, 3, 220, 0.702),
//             ],
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//           ),
//         ),
//       ),
//       elevation: 0,
//       centerTitle: true,
//     );
//   }

//   // ─────────────── TAB BAR ───────────────
//   Widget _buildTabBar() {
//     return Container(
//       padding: const EdgeInsets.all(4),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(30),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.grey.withOpacity(0.2),
//             spreadRadius: 2,
//             blurRadius: 8,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           _buildTabItem(0, 'Profile'),
//           _buildTabItem(1, 'Notifications'),
//           _buildTabItem(2, 'Preferences'),
//         ],
//       ),
//     );
//   }

//   Widget _buildTabItem(int index, String title) {
//     final isSelected = _selectedTabIndex == index;
//     return Expanded(
//       child: GestureDetector(
//         onTap: () => setState(() => _selectedTabIndex = index),
//         child: AnimatedContainer(
//           duration: const Duration(milliseconds: 300),
//           padding: const EdgeInsets.symmetric(vertical: 12),
//           decoration: BoxDecoration(
//             color: isSelected ? Colors.deepPurple.shade50 : Colors.transparent,
//             borderRadius: BorderRadius.circular(25),
//           ),
//           child: Text(
//             title,
//             textAlign: TextAlign.center,
//             style: TextStyle(
//               color:
//                   isSelected ? const Color(0xFF6A11CB) : Colors.grey.shade600,
//               fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   // ─────────────── PROFILE PICTURE CARD ───────────────
//   Widget _buildProfilePictureCard() {
//     Widget imageWidget;
//     if (kIsWeb && webImage != null) {
//       imageWidget = Image.memory(
//         webImage!,
//         height: 70,
//         width: 70,
//         fit: BoxFit.cover,
//       );
//     } else if (!kIsWeb && selectedImgFile != null) {
//       imageWidget = Image.file(
//         File(selectedImgFile!.path),
//         height: 70,
//         width: 70,
//         fit: BoxFit.cover,
//       );
//     } else {
//       imageWidget = Image.network(
//         "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_960_720.png",
//         height: 70,
//         width: 70,
//         fit: BoxFit.cover,
//       );
//     }

//     return Card(
//       elevation: 4,
//       shadowColor: Colors.grey.withOpacity(0.2),
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//       child: Padding(
//         padding: const EdgeInsets.all(20.0),
//         child: Row(
//           children: [
//             GestureDetector(
//               onTap: _pickAvatarImage,
//               child: ClipRRect(
//                 borderRadius: BorderRadius.circular(50),
//                 child: imageWidget,
//               ),
//             ),
//             const SizedBox(width: 20),
//             const Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     'Profile Picture',
//                     style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
//                   ),
//                   SizedBox(height: 4),
//                   Text(
//                     'Update your profile photo',
//                     style: TextStyle(color: Colors.grey, fontSize: 14),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ─────────────── PROFILE INFO CARD ───────────────
//   Widget _buildProfileInfoCard() {
//     return Card(
//       elevation: 4,
//       shadowColor: Colors.grey.withOpacity(0.2),
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//       child: Padding(
//         padding: const EdgeInsets.all(20.0),
//         child: Column(
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 const Text(
//                   'Profile Information',
//                   style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
//                 ),
//                 TextButton.icon(
//                   onPressed: _showEditBottomSheet,
//                   icon: const Icon(Icons.edit, size: 16),
//                   label: const Text('Edit'),
//                   style: TextButton.styleFrom(
//                     foregroundColor: const Color(0xFF6A11CB),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 20),
//             _buildInfoRow('Full Name', name),
//             _buildInfoRow('Email', email),
//             _buildInfoRow('Phone Number', phone),
//             _buildInfoRow('Date Of Birth', dob),
//             _buildInfoRow('Gender', gender, isLast: true),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildInfoRow(String label, String value, {bool isLast = false}) {
//     return Padding(
//       padding: EdgeInsets.only(bottom: isLast ? 0 : 16.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             label,
//             style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
//           ),
//           const SizedBox(height: 4),
//           Container(
//             width: double.infinity,
//             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
//             decoration: BoxDecoration(
//               color: Colors.grey.shade100,
//               borderRadius: BorderRadius.circular(10),
//               border: Border.all(color: Colors.grey.shade200),
//             ),
//             child: Text(
//               value.isNotEmpty ? value : "—",
//               style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ─────────────── EDIT BOTTOM SHEET ───────────────
//   void _showEditBottomSheet() {
//     nameController.text = name;
//     emailController.text = email;
//     phoneController.text = phone;
//     dobController.text = dob;
//     genderController.text = gender;

//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       builder: (context) {
//         return Padding(
//           padding: EdgeInsets.only(
//             left: 16,
//             right: 16,
//             top: 20,
//             bottom: MediaQuery.of(context).viewInsets.bottom + 20,
//           ),
//           child: SingleChildScrollView(
//             child: Column(
//               children: [
//                 const Text(
//                   "Edit Profile Information",
//                   style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                 ),
//                 const SizedBox(height: 16),
//                 _buildTextField('Full Name', nameController),
//                 _buildTextField('Email', emailController),
//                 _buildTextField('Phone Number', phoneController),
//                 _buildTextField('Date Of Birth', dobController),
//                 _buildTextField('Gender', genderController),
//                 const SizedBox(height: 20),
//                 ElevatedButton(
//                   onPressed: () async {
//                     try {
//                       User? user = FirebaseAuth.instance.currentUser;
//                       if (user != null) {
//                         await FirebaseFirestore.instance
//                             .collection("Player")
//                             .doc(user.uid)
//                             .update({
//                               "Name": nameController.text,
//                               "Email": emailController.text,
//                               "Mobile": phoneController.text,
//                               "DateOfBirth": dobController.text,
//                               "Gender": genderController.text,
//                             });
//                       }
//                       setState(() {
//                         name = nameController.text;
//                         email = emailController.text;
//                         phone = phoneController.text;
//                         dob = dobController.text;
//                         gender = genderController.text;
//                       });
//                       Navigator.pop(context);
//                     } catch (e) {
//                       log("⚠️ Error updating player: $e");
//                     }
//                   },
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: const Color(0xFF6A11CB),
//                     foregroundColor: Colors.white,
//                     minimumSize: const Size(double.infinity, 50),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                   ),
//                   child: const Text("Submit"),
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildTextField(String label, TextEditingController controller) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 12),
//       child: TextField(
//         controller: controller,
//         decoration: InputDecoration(
//           labelText: label,
//           border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
//         ),
//       ),
//     );
//   }
// }

import 'dart:developer';
import 'dart:io';
import 'dart:typed_data';
import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:teatapp/view/Athelete/LoginScreen.dart';
import 'package:teatapp/view/Athelete/Setting_Page.dart';
import 'package:teatapp/view/Coach/coach_BottomNavigationBar.dart';

class PlayerProfile extends StatefulWidget {
  const PlayerProfile({super.key});

  @override
  State<PlayerProfile> createState() => _PlayerProfileState();
}

class _PlayerProfileState extends State<PlayerProfile>
    with SingleTickerProviderStateMixin {
  int _selectedTabIndex = 0;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final ImagePicker _imagePicker = ImagePicker();
  XFile? selectedImgFile;
  Uint8List? webImage; // For web image bytes

  // Player data
  String name = '';
  String email = '';
  String phone = '';
  String dob = '';
  String gender = '';

  bool isLoading = true;

  // Text controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController dobController = TextEditingController();
  final TextEditingController genderController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _animationController.forward();

    _loadPlayerData();
    _loadLocalImage(); // ✅ Load saved image from SharedPreferences
  }

  // ✅ Pick and save static image
  Future<void> _pickAvatarImage() async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
      );
      if (pickedFile != null) {
        final prefs = await SharedPreferences.getInstance();
        if (kIsWeb) {
          // Web: Save as Base64 string
          final bytes = await pickedFile.readAsBytes();
          String base64String = base64Encode(bytes);
          await prefs.setString('player_profile_image_web', base64String);
          setState(() {
            webImage = bytes;
            selectedImgFile = pickedFile;
          });
        } else {
          // Mobile: Save file path
          await prefs.setString('player_profile_image_path', pickedFile.path);
          setState(() {
            selectedImgFile = pickedFile;
          });
        }
        log("✅ Image saved locally");
      } else {
        log("⚠️ No image selected");
      }
    } catch (e) {
      log("⚠️ Error picking image: $e");
    }
  }

  // ✅ Load image from SharedPreferences
  Future<void> _loadLocalImage() async {
    final prefs = await SharedPreferences.getInstance();
    if (kIsWeb) {
      String? base64Image = prefs.getString('player_profile_image_web');
      if (base64Image != null) {
        setState(() {
          webImage = base64Decode(base64Image);
        });
      }
    } else {
      String? imagePath = prefs.getString('player_profile_image_path');
      if (imagePath != null && File(imagePath).existsSync()) {
        setState(() {
          selectedImgFile = XFile(imagePath);
        });
      }
    }
  }

  // ✅ Load player data (same as before)
  Future<void> _loadPlayerData() async {
    setState(() => isLoading = true);
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        DocumentSnapshot<Map<String, dynamic>> doc =
            await FirebaseFirestore.instance
                .collection("Player")
                .doc(user.uid)
                .get();

        if (doc.exists) {
          setState(() {
            name = doc.data()?["Name"] ?? "";
            email = doc.data()?["Email"] ?? "";
            phone = doc.data()?["Mobile"] ?? "";
            dob = doc.data()?["DateOfBirth"] ?? "";
            gender = doc.data()?["Gender"] ?? "";
          });
        }
      }
    } catch (e) {
      log("⚠️ Error loading player data: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    dobController.dispose();
    genderController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: CircularProgressIndicator(color: Colors.deepPurple),
        ),
      );
    }

    return Scaffold(
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              _buildTabBar(),
              const SizedBox(height: 24),
              FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: _buildProfilePictureCard(),
                ),
              ),
              const SizedBox(height: 24),
              FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: _buildProfileInfoCard(),
                ),
              ),
              const SizedBox(height: 24),
              FadeTransition(
                opacity: _fadeAnimation,
                child: ElevatedButton(
                  onPressed: () async {
                    await FirebaseAuth.instance.signOut();
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (context) => const LoginScreen(),
                      ),
                      (route) => false,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 253, 86, 147),
                    foregroundColor: Colors.black,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    minimumSize: const Size(200, 50),
                  ),
                  child: const Text("Sign Out"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      leading: GestureDetector(
        onTap: () {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => const CoachBottomnavigationbar(),
            ),
          );
        },
        child: const Icon(Icons.arrow_back, color: Colors.white),
      ),
      title: const Text(
        'Settings',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 22,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.settings, color: Colors.white),
          tooltip: "Settings",
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (context) => const SettingPage()),
            );
          },
        ),
      ],
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color.fromRGBO(38, 1, 243, 1),
              Color.fromRGBO(23, 1, 223, 1),
              Color.fromRGBO(136, 2, 224, 1),
              Color.fromRGBO(231, 3, 220, 0.702),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
      elevation: 0,
      centerTitle: true,
    );
  }

  Widget _buildTabBar() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          _buildTabItem(0, 'Profile'),
          _buildTabItem(1, 'Notifications'),
          _buildTabItem(2, 'Preferences'),
        ],
      ),
    );
  }

  Widget _buildTabItem(int index, String title) {
    final isSelected = _selectedTabIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTabIndex = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? Colors.deepPurple.shade50 : Colors.transparent,
            borderRadius: BorderRadius.circular(25),
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color:
                  isSelected ? const Color(0xFF6A11CB) : Colors.grey.shade600,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  // ✅ Profile Picture Card (UI unchanged)
  Widget _buildProfilePictureCard() {
    Widget imageWidget;
    if (kIsWeb && webImage != null) {
      imageWidget = Image.memory(
        webImage!,
        height: 70,
        width: 70,
        fit: BoxFit.cover,
      );
    } else if (!kIsWeb && selectedImgFile != null) {
      imageWidget = Image.file(
        File(selectedImgFile!.path),
        height: 70,
        width: 70,
        fit: BoxFit.cover,
      );
    } else {
      imageWidget = Image.network(
        "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_960_720.png",
        height: 70,
        width: 70,
        fit: BoxFit.cover,
      );
    }

    return Card(
      elevation: 4,
      shadowColor: Colors.grey.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          children: [
            GestureDetector(
              onTap: _pickAvatarImage,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(50),
                child: imageWidget,
              ),
            ),
            const SizedBox(width: 20),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Profile Picture',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Update your profile photo',
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileInfoCard() {
    return Card(
      elevation: 4,
      shadowColor: Colors.grey.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Profile Information',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                TextButton.icon(
                  onPressed: _showEditBottomSheet,
                  icon: const Icon(Icons.edit, size: 16),
                  label: const Text('Edit'),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF6A11CB),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildInfoRow('Full Name', name),
            _buildInfoRow('Email', email),
            _buildInfoRow('Phone Number', phone),
            _buildInfoRow('Date Of Birth', dob),
            _buildInfoRow('Gender', gender, isLast: true),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isLast = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),
          const SizedBox(height: 4),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Text(
              value.isNotEmpty ? value : "—",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditBottomSheet() {
    nameController.text = name;
    emailController.text = email;
    phoneController.text = phone;
    dobController.text = dob;
    genderController.text = gender;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              children: [
                const Text(
                  "Edit Profile Information",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                _buildTextField('Full Name', nameController),
                _buildTextField('Email', emailController),
                _buildTextField('Phone Number', phoneController),
                _buildTextField('Date Of Birth', dobController),
                _buildTextField('Gender', genderController),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () async {
                    try {
                      User? user = FirebaseAuth.instance.currentUser;
                      if (user != null) {
                        await FirebaseFirestore.instance
                            .collection("Player")
                            .doc(user.uid)
                            .update({
                              "Name": nameController.text,
                              "Email": emailController.text,
                              "Mobile": phoneController.text,
                              "DateOfBirth": dobController.text,
                              "Gender": genderController.text,
                            });
                      }
                      setState(() {
                        name = nameController.text;
                        email = emailController.text;
                        phone = phoneController.text;
                        dob = dobController.text;
                        gender = genderController.text;
                      });
                      Navigator.pop(context);
                    } catch (e) {
                      log("⚠️ Error updating player: $e");
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6A11CB),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text("Submit"),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTextField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }
}
