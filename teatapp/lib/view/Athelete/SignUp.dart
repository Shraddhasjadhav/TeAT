import 'dart:developer';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:teatapp/Model/Player_model.dart';
import 'package:teatapp/sqf_lite/Player_data.dart';
import 'package:teatapp/view/Athelete/LoginScreen.dart';
import 'package:teatapp/view/Additional/snackbar.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupscreenState();
}

bool vis = true;

class _SignupscreenState extends State<SignupScreen>
    with SingleTickerProviderStateMixin {
  TextEditingController user = TextEditingController();
  TextEditingController pass = TextEditingController();
  TextEditingController name = TextEditingController();
  TextEditingController dob = TextEditingController();
  TextEditingController sex = TextEditingController();
  TextEditingController mobile = TextEditingController();

  final ImagePicker _imagePicker = ImagePicker();

  XFile? selectedImgFile;
  List<Player_model> playerList = [];

  final FirebaseAuth _firebaseAuthObj = FirebaseAuth.instance;
  final FirebaseFirestore _firebaseFirestore = FirebaseFirestore.instance;

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  bool _isButtonPressed = false;
  Map<String, dynamic> playerData = {};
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
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(centerTitle: true),
      body: SingleChildScrollView(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // 🌀 Animated Header
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 800),
                    curve: Curves.easeInOut,
                    transform: Matrix4.translationValues(
                      0,
                      _isButtonPressed ? -10 : 0,
                      0,
                    ),
                    child: Column(
                      children: [
                        Container(
                          height: 140,
                          width: 140,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),

                            boxShadow: [
                              BoxShadow(
                                color: Color.fromRGBO(79, 70, 229, 0.3),
                                blurRadius: 24,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Center(
                            child: ClipOval(
                              child: Image.asset("assets/Images/Logo.jpg"),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          "Welcome",
                          style: GoogleFonts.quicksand(
                            fontSize: 40,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          "Sign up to track your performance",
                          style: GoogleFonts.quicksand(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                  _animatedField(_buildProfile(), 1),
                  // 📝 All TextFields with Animated Opacity
                  _animatedField(
                    _buildTextField("Name", name, Icons.person, "Full Name"),
                    1,
                  ),
                  _animatedField(
                    _buildDateTextField(
                      "Date Of Birth",
                      dob,
                      Icons.calendar_month,
                      "DOB",
                    ),
                    2,
                  ),
                  _animatedField(
                    _buildTextField("Gender", sex, Icons.people, "Sex"),
                    3,
                  ),
                  _animatedField(
                    _buildTextField(
                      "Mobile Number",
                      mobile,
                      Icons.phone,
                      "Mobile No",
                    ),
                    4,
                  ),
                  _animatedField(
                    _buildTextField(
                      "Email",
                      user,
                      Icons.email,
                      "Email Address",
                    ),
                    5,
                  ),
                  _animatedField(_buildPasswordField(), 6),

                  const SizedBox(height: 30),

                  // ⚡ Animated SignUp Button
                  _animatedField(
                    GestureDetector(
                      onTapDown: (_) => setState(() => _isButtonPressed = true),
                      onTapUp: (_) => setState(() => _isButtonPressed = false),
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
                                Color.fromRGBO(23, 1, 223, 1),
                                Color.fromRGBO(136, 2, 224, 1),
                                Color.fromRGBO(231, 3, 220, 0.702),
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
                              // 6. Add validation for all fields
                              if (name.text.trim().isEmpty ||
                                  dob.text.trim().isEmpty ||
                                  sex.text.trim().isEmpty ||
                                  mobile.text.trim().isEmpty ||
                                  user.text.trim().isEmpty ||
                                  pass.text.trim().isEmpty) {
                                Snackbarcls.showSnackBar(
                                  context,
                                  "Please fill all required fields",
                                  bgcolor: Colors.red,
                                );
                                return; // Stop execution
                              }

                              try {
                                // 3. Get the UserCredential to access the uid
                                UserCredential userCredential =
                                    await _firebaseAuthObj
                                        .createUserWithEmailAndPassword(
                                          email: user.text.trim(),
                                          password: pass.text.trim(),
                                        );

                                // Get the unique ID of the newly created user
                                String? uid = userCredential.user?.uid;
                                String filePath =
                                    'profile_pictures/${user.text}';
                                Reference storageRef = FirebaseStorage.instance
                                    .ref("images/")
                                    .child(filePath);

                                // Upload the file
                                File file = File(selectedImgFile!.path);
                                UploadTask uploadTask = storageRef.putFile(
                                  file,
                                );
                                TaskSnapshot snapshot = await uploadTask;

                                // Get the download URL
                                String downloadUrl =
                                    await snapshot.ref.getDownloadURL();

                                if (uid != null) {
                                  // 2. Populate data map INSIDE the callback
                                  Map<String, dynamic> newPlayerData = {
                                    "Name": name.text.trim(),
                                    "Date Of Birth": dob.text.trim(),
                                    "Gender": sex.text.trim(),
                                    "Mobile Number": mobile.text.trim(),
                                    "Email": user.text.trim(),
                                    "status": "active",
                                    "ProfileImageURL": downloadUrl,
                                    // 1. DO NOT store the password
                                  };

                                  // 3. Use .doc(uid).set() to link data to the auth user
                                  await _firebaseFirestore
                                      .collection("Player")
                                      .doc(uid)
                                      .set(newPlayerData);

                                  log("Store done");

                                  // 4. REMOVED the unnecessary .get() and for-loop

                                  await Snackbarcls.showSnackBar(
                                    context,
                                    "SignUp Successfully",
                                  );

                                  // Clear all controllers
                                  user.clear();
                                  pass.clear();
                                  name.clear();
                                  dob.clear();
                                  sex.clear();
                                  mobile.clear();

                                  if (mounted) {
                                    // Good practice to check before navigating
                                    Navigator.of(context).pushReplacement(
                                      MaterialPageRoute(
                                        builder: (context) => LoginScreen(),
                                      ),
                                    );
                                  }
                                }
                              } on FirebaseAuthException catch (error) {
                                log("code:${error.code}");
                                log("error:${error.message}");
                                Snackbarcls.showSnackBar(
                                  context,
                                  error.message ??
                                      "An error occurred", // Use the message, not the code
                                  bgcolor: Colors.red,
                                );
                              } catch (e) {
                                // Use 'catch (e)' for general errors
                                log("General error: ${e}");
                                Snackbarcls.showSnackBar(
                                  context,
                                  "An unexpected error occurred: $e",
                                  bgcolor: Colors.red,
                                );
                              }
                            },
                            child: const Text(
                              "Sign Up",
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    7,
                  ),

                  const SizedBox(height: 10),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Do you have an Account?",
                        style: GoogleFonts.quicksand(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(
                              builder: (context) => const LoginScreen(),
                            ),
                            (Route<dynamic> route) => false,
                          );
                        },
                        child: Text(
                          "  Sign In",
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
    );
  }

  // ✨ Animated Field Wrapper
  Widget _animatedField(Widget child, int index) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: Offset(0, 0.3 + index * 0.05),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut)),
        child: child,
      ),
    );
  }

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

  Widget _buildProfile() {
    return GestureDetector(
      onTap: _pickAvatarImage,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(50),
        child:
            selectedImgFile == null
                ? Image.network(
                  "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_960_720.png",
                  height: 150,
                  width: 150,
                  fit: BoxFit.cover,
                )
                : Image.file(
                  File(selectedImgFile!.path),
                  height: 150,
                  width: 150,
                  fit: BoxFit.cover,
                ),
      ),
    );
  }

  // 📦 Custom Widgets
  Widget _buildTextField(
    String label,
    TextEditingController controller,
    IconData icon,
    String hint,
  ) {
    switch (label) {
      case "Name":
        playerData["Name"] = controller.text;
      case "Date Of Birth":
        playerData["Date Of Birth"] = controller.text;
      case "Gender":
        playerData["Gender"] = controller.text;
      case "Mobile Number":
        playerData["Mobile Number"] = controller.text;
      case "Email":
        playerData["Email"] = controller.text;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.quicksand(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            decoration: InputDecoration(
              prefixIcon: Icon(icon),
              hintText: hint,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateTextField(
    String label,
    TextEditingController controller,
    IconData icon,
    String hint,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.quicksand(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            onTap: () async {
              DateTime? date = await showDatePicker(
                context: context,
                firstDate: DateTime(1980),
                lastDate: DateTime(2026),
              );
              String date1 = DateFormat.yMMMd().format(date!);
              controller.text = date1;
              setState(() {});
            },
            decoration: InputDecoration(
              prefixIcon: Icon(icon),
              hintText: hint,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordField() {
    playerData["password"] = pass.text;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Password",
            style: GoogleFonts.quicksand(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: pass,
            obscureText: vis,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.password),
              suffixIcon: GestureDetector(
                onTap: () {
                  setState(() {
                    vis = !vis;
                  });
                },
                child: _eye(vis),
              ),
              hintText: "Password",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// import 'dart:developer';
// import 'package:teatapp/HomeScreen.dart';
// import 'package:teatapp/LoginScreen.dart';
// import 'package:teatapp/SignUp.dart';
// import 'package:teatapp/snackbar.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';

// class SignupScreen extends StatefulWidget {
//   const SignupScreen({super.key});

//   @override
//   State<SignupScreen> createState() => _SignupscreenState();
// }

// bool vis = true;

// class _SignupscreenState extends State<SignupScreen> {
//   TextEditingController user = TextEditingController();
//   TextEditingController pass = TextEditingController();
//   TextEditingController name = TextEditingController();
//   TextEditingController dob = TextEditingController();
//   TextEditingController sex = TextEditingController();
//   TextEditingController mobile = TextEditingController();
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
//       body: SingleChildScrollView(
//         child: Container(
//           child: Padding(
//             padding: EdgeInsets.all(20),
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Column(
//                       children: [
//                         Container(
//                           height: 140,
//                           width: 140,
//                           decoration: BoxDecoration(
//                             shape: BoxShape.rectangle,
//                             borderRadius: BorderRadius.circular(20),
//                             gradient: LinearGradient(
//                               begin: Alignment.topLeft,
//                               end: Alignment.bottomRight,
//                               colors: [
//                                 Color.fromRGBO(38, 1, 243, 1),
//                                 Color.fromRGBO(23, 1, 223, 1),
//                                 Color.fromRGBO(136, 2, 224, 1),
//                                 Color.fromRGBO(231, 3, 220, 0.702),
//                               ],
//                             ),
//                             boxShadow: [
//                               BoxShadow(
//                                 color: Color.fromRGBO(79, 70, 229, 0.3),
//                                 blurRadius: 24,
//                                 offset: Offset(0, 8),
//                               ),
//                             ],
//                           ),
//                           child: Center(
//                             child: Text(
//                               "🏃‍♂️",
//                               style: TextStyle(fontSize: 50),
//                             ),
//                           ),
//                         ),
//                         Text(
//                           "Welcome ",
//                           style: GoogleFonts.quicksand(
//                             fontSize: 40,
//                             fontWeight: FontWeight.w800,
//                           ),
//                         ),
//                         Text(
//                           "Sign up to track your performance",
//                           style: GoogleFonts.quicksand(
//                             fontSize: 20,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//                 SizedBox(height: 50),
//                 Row(
//                   children: [
//                     Text(
//                       "Name",
//                       style: GoogleFonts.quicksand(
//                         fontSize: 20,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ],
//                 ),
//                 TextField(
//                   controller: name,
//                   decoration: InputDecoration(
//                     prefixIcon: Icon(Icons.email),
//                     hintText: "Full Name",
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(20),
//                       borderSide: BorderSide(style: BorderStyle.solid),
//                     ),
//                   ),
//                 ),
//                 SizedBox(height: 20),
//                 Row(
//                   children: [
//                     Text(
//                       "Date Of Birth",
//                       style: GoogleFonts.quicksand(
//                         fontSize: 20,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ],
//                 ),
//                 TextField(
//                   controller: dob,
//                   decoration: InputDecoration(
//                     prefixIcon: Icon(Icons.email),
//                     hintText: "Dob",
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(20),
//                       borderSide: BorderSide(style: BorderStyle.solid),
//                     ),
//                   ),
//                 ),
//                 SizedBox(height: 20),
//                 Row(
//                   children: [
//                     Text(
//                       "Gender",
//                       style: GoogleFonts.quicksand(
//                         fontSize: 20,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ],
//                 ),
//                 TextField(
//                   controller: sex,
//                   decoration: InputDecoration(
//                     prefixIcon: Icon(Icons.email),
//                     hintText: "Sex",
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(20),
//                       borderSide: BorderSide(style: BorderStyle.solid),
//                     ),
//                   ),
//                 ),
//                 SizedBox(height: 20),
//                 Row(
//                   children: [
//                     Text(
//                       "Mobile Number",
//                       style: GoogleFonts.quicksand(
//                         fontSize: 20,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ],
//                 ),
//                 TextField(
//                   controller: mobile,
//                   decoration: InputDecoration(
//                     prefixIcon: Icon(Icons.email),
//                     hintText: "Mobile No",
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(20),
//                       borderSide: BorderSide(style: BorderStyle.solid),
//                     ),
//                   ),
//                 ),
//                 SizedBox(height: 20),
//                 Row(
//                   children: [
//                     Text(
//                       "Email",
//                       style: GoogleFonts.quicksand(
//                         fontSize: 20,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ],
//                 ),
//                 TextField(
//                   controller: user,
//                   decoration: InputDecoration(
//                     prefixIcon: Icon(Icons.email),
//                     hintText: "Email Address",
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(20),
//                       borderSide: BorderSide(style: BorderStyle.solid),
//                     ),
//                   ),
//                 ),

//                 SizedBox(height: 20),
//                 Row(
//                   children: [
//                     Text(
//                       "Password",
//                       style: GoogleFonts.quicksand(
//                         fontSize: 20,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ],
//                 ),
//                 TextField(
//                   controller: pass,
//                   decoration: InputDecoration(
//                     prefixIcon: Icon(Icons.password),
//                     suffixIcon: GestureDetector(
//                       onTap: () {
//                         if (vis) {
//                           vis = false;
//                         } else {
//                           vis = true;
//                         }
//                         setState(() {});
//                       },
//                       child: _eye(vis),
//                     ),
//                     hintText: "Password",
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(20),
//                       borderSide: BorderSide(style: BorderStyle.solid),
//                     ),
//                   ),
//                 ),

//                 SizedBox(height: 30),
//                 Container(
//                   height: 50,
//                   width: 350,

//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(20),
//                     gradient: LinearGradient(
//                       colors: [
//                         Color.fromRGBO(38, 1, 243, 1),
//                         Color.fromRGBO(23, 1, 223, 1),
//                         Color.fromRGBO(136, 2, 224, 1),
//                         Color.fromRGBO(231, 3, 220, 0.702),
//                       ],
//                     ),
//                   ),
//                   child: ElevatedButton(
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.transparent,
//                       shadowColor: Colors.transparent,
//                       foregroundColor: Colors.white,
//                     ),
//                     onPressed: () async {
//                       if (user.text.trim().isNotEmpty &&
//                           pass.text.trim().isNotEmpty) {
//                         try {
//                           UserCredential userCredential = await _firebaseAuthObj
//                               .createUserWithEmailAndPassword(
//                                 email: user.text,
//                                 password: pass.text,
//                               );
//                           Snackbarcls().showSnackBar(
//                             context,
//                             "SignUp Succesfully",
//                           );
//                           user.clear();
//                           pass.clear();
//                           Navigator.of(context).pushReplacement(
//                             MaterialPageRoute(
//                               builder: (context) {
//                                 return LoginScreen();
//                               },
//                             ),
//                           );
//                         } on FirebaseAuthException catch (error) {
//                           log("code:${error.code}");
//                           log("error:${error.message}");
//                         }
//                       }
//                     },

//                     child: Text(
//                       "Sign Up",
//                       style: TextStyle(
//                         fontSize: 20,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ),
//                 ),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Text(
//                       "Do you have an Account?",
//                       style: GoogleFonts.quicksand(
//                         fontSize: 16,
//                         fontWeight: FontWeight.w700,
//                       ),
//                     ),

//                     TextButton(
//                       onPressed: () {
//                         Navigator.of(context).pushAndRemoveUntil(
//                           MaterialPageRoute(
//                             builder: (context) {
//                               return LoginScreen();
//                             },
//                           ),
//                           (Route<dynamic> route) => false,
//                         );
//                       },
//                       child: Text(
//                         "  Sign In",
//                         style: GoogleFonts.quicksand(
//                           fontSize: 17,
//                           fontWeight: FontWeight.w700,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
