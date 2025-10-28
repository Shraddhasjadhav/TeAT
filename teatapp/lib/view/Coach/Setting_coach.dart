// // import 'package:flutter/material.dart';
// // import 'package:google_fonts/google_fonts.dart';
// // import 'package:teatapp/view/Athelete/LoginScreen.dart';
// // import 'package:teatapp/view/Coach/Coach_home.dart';
// // import 'package:teatapp/view/Coach/coach_BottomNavigationBar.dart';

// // class SettingsScreen extends StatefulWidget {
// //   const SettingsScreen({super.key});

// //   @override
// //   State<SettingsScreen> createState() => _SettingsScreenState();
// // }

// // class _SettingsScreenState extends State<SettingsScreen>
// //     with SingleTickerProviderStateMixin {
// //   int _selectedTabIndex = 0;
// //   late AnimationController _animationController;
// //   late Animation<double> _fadeAnimation;
// //   late Animation<Offset> _slideAnimation;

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
// //   }

// //   @override
// //   void dispose() {
// //     _animationController.dispose();
// //     super.dispose();
// //   }

// //   @override
// //   Widget build(BuildContext context) {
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
// //                 child: SlideTransition(
// //                   position: _slideAnimation,
// //                   child: ElevatedButton(
// //                     onPressed: () {
// //                       Navigator.of(context).pushAndRemoveUntil(
// //                         MaterialPageRoute(
// //                           builder: (context) {
// //                             return LoginScreen();
// //                           },
// //                         ),
// //                         (route) => false,
// //                       );
// //                     },
// //                     style: ElevatedButton.styleFrom(
// //                       backgroundColor: const Color.fromARGB(255, 253, 86, 147),
// //                       foregroundColor: Colors.black,
// //                       elevation: 0,
// //                       shape: RoundedRectangleBorder(
// //                         borderRadius: BorderRadius.circular(10),
// //                       ),
// //                       minimumSize: const Size(200, 50),
// //                     ),
// //                     child: const Text("Sign Out"),
// //                   ),
// //                 ),
// //               ),
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   PreferredSizeWidget _buildAppBar() {
// //     return AppBar(
// //       leading: GestureDetector(
// //         onTap: () {
// //           Navigator.of(context).pushReplacement(
// //             MaterialPageRoute(
// //               builder: (context) {
// //                 return CoachBottomnavigationbar();
// //               },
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
// //         mainAxisAlignment: MainAxisAlignment.center,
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
// //         onTap: () {
// //           setState(() {
// //             _selectedTabIndex = index;
// //           });
// //         },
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

// //   Widget _buildProfilePictureCard() {
// //     return Card(
// //       elevation: 4,
// //       shadowColor: Colors.grey.withOpacity(0.2),
// //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
// //       child: Padding(
// //         padding: const EdgeInsets.all(20.0),
// //         child: Row(
// //           children: [
// //             Stack(
// //               clipBehavior: Clip.none,
// //               children: [
// //                 const CircleAvatar(
// //                   radius: 35,
// //                   backgroundColor: Color(0xFFE8E0FF),
// //                   child: Icon(Icons.person, size: 40, color: Color(0xFF6A11CB)),
// //                 ),
// //                 Positioned(
// //                   bottom: -5,
// //                   right: -5,
// //                   child: Container(
// //                     decoration: BoxDecoration(
// //                       color: Colors.white,
// //                       shape: BoxShape.circle,
// //                       boxShadow: [
// //                         BoxShadow(
// //                           color: Colors.black.withOpacity(0.1),
// //                           blurRadius: 5,
// //                         ),
// //                       ],
// //                     ),
// //                     child: const CircleAvatar(
// //                       radius: 15,
// //                       backgroundColor: Colors.black87,
// //                       child: Icon(
// //                         Icons.camera_alt,
// //                         size: 16,
// //                         color: Colors.white,
// //                       ),
// //                     ),
// //                   ),
// //                 ),
// //               ],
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
// //                   onPressed: () {},
// //                   icon: const Icon(Icons.edit, size: 16),
// //                   label: const Text('Edit'),
// //                   style: TextButton.styleFrom(
// //                     foregroundColor: const Color(0xFF6A11CB),
// //                     shape: RoundedRectangleBorder(
// //                       borderRadius: BorderRadius.circular(20),
// //                     ),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //             const SizedBox(height: 20),
// //             _buildInfoRow('Full Name', 'Coach Mike Johnson'),
// //             _buildInfoRow('Email', 'mike.johnson@team.com'),
// //             _buildInfoRow('Phone Number', '+1 (555) 123-4567'),
// //             _buildInfoRow('Primary Sport', 'Basketball'),
// //             _buildInfoRow('Years of Experience', '8 years', isLast: true),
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
// //               value,
// //               style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:teatapp/view/Athelete/LoginScreen.dart';
// import 'package:teatapp/view/Coach/coach_BottomNavigationBar.dart';

// class SettingsScreen extends StatefulWidget {
//   const SettingsScreen({super.key});

//   @override
//   State<SettingsScreen> createState() => _SettingsScreenState();
// }

// class _SettingsScreenState extends State<SettingsScreen>
//     with SingleTickerProviderStateMixin {
//   int _selectedTabIndex = 0;
//   late AnimationController _animationController;
//   late Animation<double> _fadeAnimation;
//   late Animation<Offset> _slideAnimation;

//   // Profile info variables (initially empty, will load from Firestore)
//   String name = '';
//   String email = '';
//   String phone = '';
//   String sport = '';
//   String experience = '';

//   bool isLoading = true;

//   // Controllers
//   final TextEditingController nameController = TextEditingController();
//   final TextEditingController emailController = TextEditingController();
//   final TextEditingController phoneController = TextEditingController();
//   final TextEditingController sportController = TextEditingController();
//   final TextEditingController expController = TextEditingController();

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

//     _loadCoachData(); // 🔹 Load Firestore data
//   }

//   Future<void> _loadCoachData() async {
//     setState(() => isLoading = true);
//     try {
//       User? user = FirebaseAuth.instance.currentUser;
//       if (user != null) {
//         DocumentSnapshot<Map<String, dynamic>> doc =
//             await FirebaseFirestore.instance
//                 .collection("Coach")
//                 .doc(user.uid)
//                 .get();

//         if (doc.exists) {
//           setState(() {
//             name = doc.data()?["Name"] ?? "";
//             email = doc.data()?["Email"] ?? "";
//             phone = doc.data()?["Mobile Number"] ?? "";
//             sport = doc.data()?["expert"] ?? "";
//             experience = doc.data()?["Experience"] ?? "";
//           });
//         }
//       }
//     } catch (e) {
//       print("⚠️ Error loading coach data: $e");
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
//     sportController.dispose();
//     expController.dispose();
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
//     return Card(
//       elevation: 4,
//       shadowColor: Colors.grey.withOpacity(0.2),
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//       child: Padding(
//         padding: const EdgeInsets.all(20.0),
//         child: Row(
//           children: [
//             const CircleAvatar(
//               radius: 35,
//               backgroundColor: Color(0xFFE8E0FF),
//               child: Icon(Icons.person, size: 40, color: Color(0xFF6A11CB)),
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
//                   onPressed: () {
//                     _showEditBottomSheet();
//                   },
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
//             _buildInfoRow('Primary Sport', sport),
//             _buildInfoRow('Years of Experience', experience, isLast: true),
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
//     sportController.text = sport;
//     expController.text = experience;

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
//                 _buildTextField('Primary Sport', sportController),
//                 _buildTextField('Years of Experience', expController),
//                 const SizedBox(height: 20),
//                 ElevatedButton(
//                   onPressed: () async {
//                     try {
//                       User? user = FirebaseAuth.instance.currentUser;
//                       if (user != null) {
//                         await FirebaseFirestore.instance
//                             .collection("Coach")
//                             .doc(user.uid)
//                             .update({
//                               "Name": nameController.text,
//                               "Email": emailController.text,
//                               "Mobile Number": phoneController.text,
//                               "expert": sportController.text,
//                               "Experience": expController.text,
//                             });
//                       }
//                       setState(() {
//                         name = nameController.text;
//                         email = emailController.text;
//                         phone = phoneController.text;
//                         sport = sportController.text;
//                         experience = expController.text;
//                       });
//                       Navigator.pop(context);
//                     } catch (e) {
//                       print("⚠️ Error updating profile: $e");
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
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:teatapp/view/Athelete/LoginScreen.dart';
import 'package:teatapp/view/Coach/coach_BottomNavigationBar.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with SingleTickerProviderStateMixin {
  int _selectedTabIndex = 0;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // 🔹 Profile info variables
  String name = '';
  String email = '';
  String phone = '';
  String sport = '';
  String experience = '';

  bool isLoading = true;

  // 🔹 Controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController sportController = TextEditingController();
  final TextEditingController expController = TextEditingController();

  // 🔹 Local image variables
  File? localImageFile;
  Uint8List? localWebImageBytes;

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

    _loadSavedImage(); // load saved static image
    _loadCoachData(); // load firestore info (text only)
  }

  // 🔹 Load saved local image
  Future<void> _loadSavedImage() async {
    final prefs = await SharedPreferences.getInstance();
    final savedPath = prefs.getString('profile_image_path');

    if (savedPath != null && savedPath.isNotEmpty) {
      if (kIsWeb) {
        final bytes = Uint8List.fromList(savedPath.codeUnits);
        setState(() => localWebImageBytes = bytes);
      } else {
        setState(() => localImageFile = File(savedPath));
      }
    }
  }

  // 🔹 Pick image from gallery and store locally
  Future<void> _pickAvatarImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    final prefs = await SharedPreferences.getInstance();

    if (kIsWeb) {
      final bytes = await picked.readAsBytes();
      await prefs.setString('profile_image_path', String.fromCharCodes(bytes));
      setState(() => localWebImageBytes = bytes);
    } else {
      final appDir = await getApplicationDocumentsDirectory();
      final savedImage = await File(
        picked.path,
      ).copy('${appDir.path}/profile.jpg');
      await prefs.setString('profile_image_path', savedImage.path);
      setState(() => localImageFile = savedImage);
    }
  }

  Future<void> _loadCoachData() async {
    setState(() => isLoading = true);
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        DocumentSnapshot<Map<String, dynamic>> doc =
            await FirebaseFirestore.instance
                .collection("Coach")
                .doc(user.uid)
                .get();

        if (doc.exists) {
          setState(() {
            name = doc.data()?["Name"] ?? "";
            email = doc.data()?["Email"] ?? "";
            phone = doc.data()?["Mobile Number"] ?? "";
            sport = doc.data()?["expert"] ?? "";
            experience = doc.data()?["Experience"] ?? "";
          });
        }
      }
    } catch (e) {
      print("⚠️ Error loading coach data: $e");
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
    sportController.dispose();
    expController.dispose();
    super.dispose();
  }

  // ─────────────── MAIN UI ───────────────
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

  // ─────────────── APP BAR ───────────────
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

  // ─────────────── TAB BAR ───────────────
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

  // ─────────────── PROFILE PICTURE CARD ───────────────
  Widget _buildProfilePictureCard() {
    Widget imageWidget;

    if (kIsWeb && localWebImageBytes != null) {
      imageWidget = CircleAvatar(
        radius: 35,
        backgroundImage: MemoryImage(localWebImageBytes!),
      );
    } else if (!kIsWeb && localImageFile != null) {
      imageWidget = CircleAvatar(
        radius: 35,
        backgroundImage: FileImage(localImageFile!),
      );
    } else {
      imageWidget = const CircleAvatar(
        radius: 35,
        backgroundColor: Color(0xFFE8E0FF),
        child: Icon(Icons.person, size: 40, color: Color(0xFF6A11CB)),
      );
    }

    return GestureDetector(
      onTap: _pickAvatarImage,
      child: Card(
        elevation: 4,
        shadowColor: Colors.grey.withOpacity(0.2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              imageWidget,
              const SizedBox(width: 20),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Profile Picture',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Tap to update your profile photo',
                      style: TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────── PROFILE INFO CARD ───────────────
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
                  onPressed: () {
                    _showEditBottomSheet();
                  },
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
            _buildInfoRow('Primary Sport', sport),
            _buildInfoRow('Years of Experience', experience, isLast: true),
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

  // ─────────────── EDIT BOTTOM SHEET ───────────────
  void _showEditBottomSheet() {
    nameController.text = name;
    emailController.text = email;
    phoneController.text = phone;
    sportController.text = sport;
    expController.text = experience;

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
                _buildTextField('Primary Sport', sportController),
                _buildTextField('Years of Experience', expController),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () async {
                    try {
                      User? user = FirebaseAuth.instance.currentUser;
                      if (user != null) {
                        await FirebaseFirestore.instance
                            .collection("Coach")
                            .doc(user.uid)
                            .update({
                              "Name": nameController.text,
                              "Email": emailController.text,
                              "Mobile Number": phoneController.text,
                              "expert": sportController.text,
                              "Experience": expController.text,
                            });
                      }
                      setState(() {
                        name = nameController.text;
                        email = emailController.text;
                        phone = phoneController.text;
                        sport = sportController.text;
                        experience = expController.text;
                      });
                      Navigator.pop(context);
                    } catch (e) {
                      print("⚠️ Error updating profile: $e");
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
