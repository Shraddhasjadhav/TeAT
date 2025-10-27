import 'package:flutter/material.dart';

/// Model for representing a Sport
class SportModel {
  final IconData icon;
  final String title;
  final String subtitle;
  final String duration;
  final List<String> tags;
  final Color color;

  SportModel({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.duration,
    required this.tags,
    required this.color,
  });
}

/// Model for performance metrics returned from video analysis or sport selection
class PerformanceMetrics {
  final double speed;
  final int postureScore;
  final int injuryRisk;

  PerformanceMetrics({
    required this.speed,
    required this.postureScore,
    required this.injuryRisk,
  });
}

class ReportCard {
  final Color color;
  final IconData icon;
  final String title;
  final int score;
  final String time;
  final String duration;

  const ReportCard({
    required this.color,
    required this.icon,
    required this.title,
    required this.score,
    required this.time,
    required this.duration,
  });
}

// if (user.text.trim().isNotEmpty &&
//                                         pass.text.trim().isNotEmpty) {
//                                       try {
//                                         // Perform different login logic based on selected role
//                                         if (_selectedLogin == 0) {
//                                           // Player login
//                                           UserCredential userCredential =
//                                               await _firebaseAuthObj
//                                                   .signInWithEmailAndPassword(
//                                                     email: user.text,
//                                                     password: pass.text,
//                                                   );
//                                           Map<String, dynamic> data = {
//                                             "email": user.text.trim(),
//                                             "isUseroggedIn": true,
//                                             "userId": userCredential.user!.uid,
//                                             "login": "player",
//                                           };
//                                           PlayerLogin().setSharedPrefData(data);
//                                           Snackbarcls.showSnackBar(
//                                             context,
//                                             "SignUp Succesfully",
//                                           );
//                                           login = "player";
//                                           user.clear();
//                                           pass.clear();

//                                           Navigator.of(context).pushReplacement(
//                                             MaterialPageRoute(
//                                               builder:
//                                                   (context) =>
//                                                       NavigationBarExample(),
//                                             ),
//                                           );
//                                         } else {
//                                           // Coach login page (you can change this)
//                                           UserCredential userCredential =
//                                               await _firebaseAuthObj
//                                                   .signInWithEmailAndPassword(
//                                                     email: user.text,
//                                                     password: pass.text,
//                                                   );
//                                           Map<String, dynamic> data = {
//                                             "email": user.text.trim(),
//                                             "isUseroggedIn": true,
//                                             "userId": userCredential.user!.uid,
//                                             "login": "coach",
//                                           };
//                                           PlayerLogin().setSharedPrefData(data);
//                                           Snackbarcls.showSnackBar(
//                                             context,
//                                             "SignUp Succesfully",
//                                           );
//                                           login = "coach";
//                                           user.clear();
//                                           pass.clear();
//                                           Navigator.of(
//                                             context,
//                                           ).pushAndRemoveUntil(
//                                             MaterialPageRoute(
//                                               builder:
//                                                   (context) =>
//                                                       CoachBottomnavigationbar(),
//                                             ),
//                                             (Route<dynamic> route) => true,
//                                           );
//                                         }
//                                       } on FirebaseAuthException catch (error) {
//                                         log("code:${error.code}");
//                                         log("error:${error.message}");
//                                         Snackbarcls.showSnackBar(
//                                           context,
//                                           "Error Occur",
//                                           bgcolor: Colors.red,
//                                         );
//                                       }

//                                       setState() {}
//                                     } else {
//                                       Snackbarcls.showSnackBar(
//                                         context,
//                                         "error",
//                                         bgcolor: Colors.red,
//                                       );
//                                     }
