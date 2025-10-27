import 'dart:async';
import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:teatapp/Controller/Player_login.dart';
import 'package:teatapp/view/Additional/snackbar.dart';
import 'package:teatapp/view/Admin/BottomNavigation_Admin.dart';
import 'package:teatapp/view/Athelete/BottomNavigation.dart';
import 'package:teatapp/view/Athelete/SignUp.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:teatapp/view/Coach/Coach_SignUp.dart';
import 'package:teatapp/view/Coach/Coach_home.dart';
import 'package:teatapp/view/Coach/coach_BottomNavigationBar.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginscreenState();
  static get id => _LoginscreenState.id;
  static get email => _LoginscreenState.email;
}

bool vis = true;

class _LoginscreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  TextEditingController user = TextEditingController();
  TextEditingController pass = TextEditingController();
  final FirebaseAuth _firebaseAuthObj = FirebaseAuth.instance;
  final FirebaseFirestore _firebaseFirestore = FirebaseFirestore.instance;

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  bool _isButtonPressed = false;

  late Timer gradientTimer;

  int _selectedLogin = 0; // 0 = Player, 1 = Coach

  final List<Color> gradientColors = [
    const Color.fromRGBO(38, 1, 243, 1),
    const Color.fromRGBO(23, 1, 223, 1),
    const Color.fromRGBO(136, 2, 224, 1),
    const Color.fromRGBO(231, 3, 220, 0.702),
  ];
  int currentGradientIndex = 0;
  String? login;

  Icon _eye(bool close) {
    return Icon(close ? Icons.visibility_off : Icons.remove_red_eye);
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward();

    gradientTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      setState(() {
        currentGradientIndex =
            (currentGradientIndex + 1) % (gradientColors.length - 1);
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    gradientTimer.cancel();
    super.dispose();
  }

  static String? id;
  static String? email;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          AnimatedContainer(
            duration: const Duration(seconds: 2),
            curve: Curves.easeInOut,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  gradientColors[currentGradientIndex],
                  gradientColors[(currentGradientIndex + 1) %
                      gradientColors.length],
                ],
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(top: 150, right: 20, left: 20),
            child: Container(
              height: 700,
              width: 500,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(40),
              ),
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // 🌀 Header Section
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 800),
                            curve: Curves.easeInOut,
                            transform: Matrix4.translationValues(
                              0,
                              _isButtonPressed ? -5 : 0,
                              0,
                            ),
                            child: Column(
                              children: [
                                Container(
                                  height: 120,
                                  width: 120,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    gradient: const LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Color.fromRGBO(38, 1, 243, 1),
                                        Color.fromRGBO(136, 2, 224, 1),
                                      ],
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Color.fromRGBO(79, 70, 229, 0.3),
                                        blurRadius: 24,
                                        offset: const Offset(0, 8),
                                      ),
                                    ],
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.run_circle_outlined,
                                      size: 100,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 15),
                                Text(
                                  _selectedLogin == 0
                                      ? "Player Login"
                                      : "Coach Login",
                                  style: GoogleFonts.quicksand(
                                    fontSize: 35,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  "Sign in to track your performance",
                                  style: GoogleFonts.quicksand(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 40),

                          // Toggle Buttons for Player / Coach
                          Container(
                            height: 50,
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    onTap:
                                        () =>
                                            setState(() => _selectedLogin = 0),
                                    child: AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 300,
                                      ),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(30),
                                        gradient:
                                            _selectedLogin == 0
                                                ? const LinearGradient(
                                                  colors: [
                                                    Color.fromRGBO(
                                                      38,
                                                      1,
                                                      243,
                                                      1,
                                                    ),
                                                    Color.fromRGBO(
                                                      136,
                                                      2,
                                                      224,
                                                      1,
                                                    ),
                                                  ],
                                                )
                                                : null,
                                      ),
                                      child: Center(
                                        child: Text(
                                          "Player",
                                          style: TextStyle(
                                            color:
                                                _selectedLogin == 0
                                                    ? Colors.white
                                                    : Colors.black54,
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: GestureDetector(
                                    onTap:
                                        () =>
                                            setState(() => _selectedLogin = 1),
                                    child: AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 300,
                                      ),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(30),
                                        gradient:
                                            _selectedLogin == 1
                                                ? const LinearGradient(
                                                  colors: [
                                                    Color.fromRGBO(
                                                      38,
                                                      1,
                                                      243,
                                                      1,
                                                    ),
                                                    Color.fromRGBO(
                                                      136,
                                                      2,
                                                      224,
                                                      1,
                                                    ),
                                                  ],
                                                )
                                                : null,
                                      ),
                                      child: Center(
                                        child: Text(
                                          "Coach",
                                          style: TextStyle(
                                            color:
                                                _selectedLogin == 1
                                                    ? Colors.white
                                                    : Colors.black54,
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 40),

                          // Common Login Fields
                          _buildTextField(
                            "Email Address",
                            user,
                            Icons.email,
                            false,
                          ),
                          const SizedBox(height: 15),
                          _buildTextField(
                            "Password",
                            pass,
                            Icons.password,
                            true,
                          ),

                          const SizedBox(height: 20),
                          Row(
                            children: [
                              const Spacer(),
                              Text(
                                "Forget Password?",
                                style: GoogleFonts.quicksand(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 30),

                          // Login Button
                          GestureDetector(
                            onTapDown:
                                (_) => setState(() => _isButtonPressed = true),
                            onTapUp:
                                (_) => setState(() => _isButtonPressed = false),
                            onTapCancel:
                                () => setState(() => _isButtonPressed = false),
                            child: AnimatedScale(
                              scale: _isButtonPressed ? 0.95 : 1.0,
                              duration: const Duration(milliseconds: 150),
                              child: Container(
                                height: 50,
                                width: 350,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color.fromRGBO(38, 1, 243, 1),
                                      Color.fromRGBO(136, 2, 224, 1),
                                    ],
                                  ),
                                ),
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    foregroundColor: Colors.white,
                                  ),
                                  onPressed: () async {
                                    if (user.text == "admin" &&
                                        pass.text == "123456") {
                                      user.clear();
                                      pass.clear();
                                      Navigator.of(context).pushAndRemoveUntil(
                                        MaterialPageRoute(
                                          builder: (context) {
                                            return NavigationBarAdmin();
                                          },
                                        ),
                                        (Route) => true,
                                      );
                                    } else {
                                      if (user.text.trim().isNotEmpty &&
                                          pass.text.trim().isNotEmpty) {
                                        try {
                                          // Perform different login logic based on selected role
                                          if (_selectedLogin == 0) {
                                            // Player login
                                            UserCredential userCredential =
                                                await _firebaseAuthObj
                                                    .signInWithEmailAndPassword(
                                                      email: user.text.trim(),
                                                      password:
                                                          pass.text.trim(),
                                                    );
                                            QuerySnapshot<Map<String, dynamic>>
                                            UserData =
                                                await _firebaseFirestore
                                                    .collection("Player")
                                                    .get();
                                            id = userCredential.user!.uid;
                                            email = user.text.trim();
                                            Map<String, dynamic> data = {
                                              "email": user.text.trim(),
                                              "isUserLoggedIn": true,
                                              "userId":
                                                  userCredential.user!.uid,
                                              "login": "player",
                                            };
                                            PlayerLogin().setSharedPrefData(
                                              data,
                                            );
                                            Snackbarcls.showSnackBar(
                                              context,
                                              "SignUp Succesfully",
                                            );
                                            login = "player";
                                            user.clear();
                                            pass.clear();

                                            Navigator.of(
                                              context,
                                            ).pushReplacement(
                                              MaterialPageRoute(
                                                builder:
                                                    (context) =>
                                                        NavigationBarExample(),
                                              ),
                                            );
                                          } else {
                                            // Coach login page (you can change this)
                                            UserCredential userCredential =
                                                await _firebaseAuthObj
                                                    .signInWithEmailAndPassword(
                                                      email: user.text,
                                                      password: pass.text,
                                                    );
                                            Map<String, dynamic> data = {
                                              "email": user.text.trim(),
                                              "isUserLoggedIn": true,
                                              "userId":
                                                  userCredential.user!.uid,
                                              "login": "coach",
                                            };
                                            PlayerLogin().setSharedPrefData(
                                              data,
                                            );
                                            Snackbarcls.showSnackBar(
                                              context,
                                              "SignUp Succesfully",
                                            );
                                            login = "coach";
                                            user.clear();
                                            pass.clear();
                                            Navigator.of(
                                              context,
                                            ).pushAndRemoveUntil(
                                              MaterialPageRoute(
                                                builder:
                                                    (context) =>
                                                        CoachBottomnavigationbar(),
                                              ),
                                              (Route<dynamic> route) => true,
                                            );
                                          }
                                        } on FirebaseAuthException catch (
                                          error
                                        ) {
                                          log("code:${error.code}");
                                          log("error:${error.message}");
                                          Snackbarcls.showSnackBar(
                                            context,
                                            "Error Occur",
                                            bgcolor: Colors.red,
                                          );
                                        }

                                        setState() {}
                                      } else {
                                        Snackbarcls.showSnackBar(
                                          context,
                                          "error",
                                          bgcolor: Colors.red,
                                        );
                                      }
                                    }
                                  },
                                  child: Text(
                                    _selectedLogin == 0
                                        ? "Login as Player"
                                        : "Login as Coach",
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 10),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "Don't have an Account?",
                                style: GoogleFonts.quicksand(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  _selectedLogin == 0
                                      ? Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder:
                                              (context) => const SignupScreen(),
                                        ),
                                      )
                                      : Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder:
                                              (context) =>
                                                  const Coach_SignupScreen(),
                                        ),
                                      );
                                },
                                child: Text(
                                  "Sign up",
                                  style: GoogleFonts.quicksand(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(
    String hint,
    TextEditingController controller,
    IconData icon,
    bool isPassword,
  ) {
    return TextField(
      controller: controller,
      obscureText: isPassword ? vis : false,
      decoration: InputDecoration(
        prefixIcon: Icon(icon),
        suffixIcon:
            isPassword
                ? GestureDetector(
                  onTap: () {
                    setState(() {
                      vis = !vis;
                    });
                  },
                  child: _eye(vis),
                )
                : null,
        hintText: hint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
}

// import 'dart:developer';
// import 'package:teatapp/HomeScreen.dart';
// import 'package:teatapp/SignUp.dart';
// import 'package:teatapp/snackbar.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';

// class LoginScreen extends StatefulWidget {
//   const LoginScreen({super.key});

//   @override
//   State<LoginScreen> createState() => _LoginscreenState();
// }

// bool vis = true;

// class _LoginscreenState extends State<LoginScreen> {
//   TextEditingController user = TextEditingController();
//   TextEditingController pass = TextEditingController();
//   final FirebaseAuth _firebaseAuthObj = FirebaseAuth.instance;

//   Icon _eye(bool close) {
//     if (close) {
//       return Icon(Icons.visibility_off);
//     } else {
//       return Icon(Icons.remove_red_eye);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(centerTitle: true),
//       body: Container(
//         child: Padding(
//           padding: EdgeInsets.all(20),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Column(
//                     children: [
//                       Container(
//                         height: 140,
//                         width: 140,
//                         decoration: BoxDecoration(
//                           shape: BoxShape.rectangle,
//                           borderRadius: BorderRadius.circular(20),
//                           gradient: LinearGradient(
//                             begin: Alignment.topLeft,
//                             end: Alignment.bottomRight,
//                             colors: [
//                               Color.fromRGBO(38, 1, 243, 1),
//                               Color.fromRGBO(23, 1, 223, 1),
//                               Color.fromRGBO(136, 2, 224, 1),
//                               Color.fromRGBO(231, 3, 220, 0.702),
//                             ],
//                           ),
//                           boxShadow: [
//                             BoxShadow(
//                               color: Color.fromRGBO(79, 70, 229, 0.3),
//                               blurRadius: 24,
//                               offset: Offset(0, 8),
//                             ),
//                           ],
//                         ),
//                         child: Center(
//                           child: Text("🏃‍♂️", style: TextStyle(fontSize: 50)),
//                         ),
//                       ),
//                       Text(
//                         "Welcome Back",
//                         style: GoogleFonts.quicksand(
//                           fontSize: 40,
//                           fontWeight: FontWeight.w800,
//                         ),
//                       ),
//                       Text(
//                         "Sign in to track your performance",
//                         style: GoogleFonts.quicksand(
//                           fontSize: 20,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//               SizedBox(height: 50),
//               TextField(
//                 controller: user,
//                 decoration: InputDecoration(
//                   prefixIcon: Icon(Icons.email),
//                   hintText: "Email Address",
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(20),
//                     borderSide: BorderSide(style: BorderStyle.solid),
//                   ),
//                 ),
//               ),
//               SizedBox(height: 10),
//               TextField(
//                 controller: pass,
//                 decoration: InputDecoration(
//                   prefixIcon: Icon(Icons.password),
//                   suffixIcon: GestureDetector(
//                     onTap: () {
//                       if (vis) {
//                         vis = false;
//                       } else {
//                         vis = true;
//                       }
//                       setState(() {});
//                     },
//                     child: _eye(vis),
//                   ),
//                   hintText: "Password",
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(20),
//                     borderSide: BorderSide(style: BorderStyle.solid),
//                   ),
//                 ),
//               ),
//               SizedBox(height: 30),
//               Row(
//                 children: [
//                   SizedBox(width: 250),
//                   Text(
//                     "Forget Password ?",
//                     style: GoogleFonts.quicksand(
//                       fontSize: 15,
//                       fontWeight: FontWeight.w700,
//                     ),
//                   ),
//                 ],
//               ),
//               SizedBox(height: 30),
//               Container(
//                 height: 50,
//                 width: 350,

//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(20),
//                   gradient: LinearGradient(
//                     colors: [
//                       Color.fromRGBO(38, 1, 243, 1),
//                       Color.fromRGBO(23, 1, 223, 1),
//                       Color.fromRGBO(136, 2, 224, 1),
//                       Color.fromRGBO(231, 3, 220, 0.702),
//                     ],
//                   ),
//                 ),
//                 child: ElevatedButton(
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.transparent,
//                     shadowColor: Colors.transparent,
//                     foregroundColor: Colors.white,
//                   ),
//                   onPressed: () async {
//                     if (user.text.trim().isNotEmpty &&
//                         pass.text.trim().isNotEmpty) {
//                       try {
//                         UserCredential userCredential = await _firebaseAuthObj
//                             .signInWithEmailAndPassword(
//                               email: user.text,
//                               password: pass.text,
//                             );
//                         Snackbarcls().showSnackBar(
//                           context,
//                           "SignUp Succesfully",
//                         );
//                         user.clear();
//                         pass.clear();
//                         Navigator.of(context).pushReplacement(
//                           MaterialPageRoute(
//                             builder: (context) {
//                               return HomeScreen();
//                             },
//                           ),
//                         );
//                       } on FirebaseAuthException catch (error) {
//                         log("code:${error.code}");
//                         log("error:${error.message}");
//                       }
//                     }
//                   },

//                   child: Text(
//                     "Log In",
//                     style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//                   ),
//                 ),
//               ),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Text(
//                     "Don't have an Account?",
//                     style: GoogleFonts.quicksand(
//                       fontSize: 16,
//                       fontWeight: FontWeight.w700,
//                     ),
//                   ),

//                   TextButton(
//                     onPressed: () {
//                       Navigator.of(context).push(
//                         MaterialPageRoute(
//                           builder: (context) {
//                             return SignupScreen();
//                           },
//                         ),
//                       );
//                     },
//                     child: Text(
//                       "  Sign up",
//                       style: GoogleFonts.quicksand(
//                         fontSize: 17,
//                         fontWeight: FontWeight.w700,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }


//                       try {
//                         UserCredential userCredential = await _firebaseAuthObj
//                             .signInWithEmailAndPassword(
//                               email: user.text,
//                               password: pass.text,
//                             );
//                         Snackbarcls().showSnackBar(
//                           context,
//                           "SignUp Succesfully",
//                         );
//                         user.clear();
//                         pass.clear();
// //                       }
// on FirebaseAuthException catch (error) {
// //                         log("code:${error.code}");
// //                         log("error:${error.message}");
// //                       }