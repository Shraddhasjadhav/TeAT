// import 'dart:async';
// import 'dart:io';
// import 'dart:math' as math;
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';

// // ML & Analysis
// import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
// import 'package:permission_handler/permission_handler.dart';

// // Video File Packages
// import 'package:image_picker/image_picker.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:teatapp/Model/Result_player.dart';
// import 'package:teatapp/view/Athelete/result.dart';
// import 'package:video_player/video_player.dart';
// // FIX: Import with a prefix to avoid conflict
// import 'package:video_thumbnail/video_thumbnail.dart' as video_thumb;

// // Live Camera (for CameraLensDirection enum)
// import 'package:camera/camera.dart';

// --- User's UI Packages ---
// import 'package:dotted_border/dotted_border.dart';
// import 'package:google_fonts/google_fonts.dart';

// /// Defines the type of analysis to be performed.
// enum AnalysisType { general, squat, bicepCurl, cricketBowl }

// class PoseDetectorApp extends StatelessWidget {
//   const PoseDetectorApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'Pose Detector (Video)',
//       theme: ThemeData(
//         primarySwatch: Colors.lightBlue,
//         visualDensity: VisualDensity.adaptivePlatformDensity,
//         // Set the default font to Quicksand
//         textTheme: GoogleFonts.quicksandTextTheme(Theme.of(context).textTheme),
//       ),
//       home: const upload_homepage(),
//     );
//   }
// }

// // --- NEW Home Page (Based on your Upload_video UI) ---
// class upload_homepage extends StatefulWidget {
//   const upload_homepage({super.key});

//   @override
//   State<upload_homepage> createState() => _HomePageState();
// }

// class _HomePageState extends State<upload_homepage> {
//   // --- From your UI code ---
//   late VideoPlayerController _controller;

//   // --- From my logic ---
//   AnalysisType _selectedType = AnalysisType.general;
//   final ImagePicker _picker = ImagePicker();

//   String _getAnalysisTypeDescription(AnalysisType type) {
//     switch (type) {
//       case AnalysisType.general:
//         return "Tracks all joints, positions, and velocities. Good for general movement.";
//       case AnalysisType.squat:
//         return "Focuses on knee/hip angles, squat depth, and detects knee valgus (caving).";
//       case AnalysisType.bicepCurl:
//         return "Focuses on elbow angle (range of motion) and wrist velocity.";
//       case AnalysisType.cricketBowl:
//         return "Focuses on elbow angle to check for a legal (straight) arm action.";
//     }
//   }

//   @override
//   void initState() {
//     super.initState();
//     // Your background video controller
//     // IMPORTANT: Make sure 'assets/videos/upload_video.mp4' exists and is declared in pubspec.yaml
//     _controller = VideoPlayerController.asset('assets/videos/upload_video.mp4')
//       ..initialize()
//           .then((_) {
//             _controller.setLooping(true);
//             // Check if mounted before playing to avoid errors if disposed quickly
//             if (mounted) {
//               _controller.play();
//               setState(() {}); // Update state after initialization
//             }
//           })
//           .catchError((error) {
//             print("Error initializing background video: $error");
//             // Handle error, maybe show a static background or message
//             if (mounted) {
//               ScaffoldMessenger.of(context).showSnackBar(
//                 const SnackBar(
//                   content: Text("Error loading background video."),
//                   backgroundColor: Colors.red,
//                 ),
//               );
//             }
//           });
//   }

//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }

//   // --- This function now handles picking the video AND navigating ---
//   // REFACTORED: This is the common navigation logic
//   Future<void> _navigateToAnalysis(XFile? pickedFile) async {
//     if (pickedFile != null && mounted) {
//       // Pause the background video when navigating away
//       _controller.pause();

//       // Navigate to the analysis page
//       await Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder:
//               (context) => PoseDetectorView(
//                 videoFile: File(pickedFile.path),
//                 analysisType: _selectedType,
//               ),
//         ),
//       );

//       // When returning from analysis, resume the background video if it was playing
//       // Check if controller is still valid and initialized
//       if (mounted && _controller.value.isInitialized) {
//         _controller.play();
//       }
//     }
//   }

//   // REFACTORED: Specific function for gallery
//   Future<void> _pickVideoFromGallery() async {
//     final XFile? pickedFile = await _picker.pickVideo(
//       source: ImageSource.gallery,
//     );
//     await _navigateToAnalysis(pickedFile);
//   }

//   // NEW: Function to record video
//   Future<void> _recordVideoWithCamera() async {
//     // Check permissions first
//     var cameraStatus = await Permission.camera.request();
//     var micStatus = await Permission.microphone.request();

//     if (cameraStatus.isGranted && micStatus.isGranted) {
//       final XFile? pickedFile = await _picker.pickVideo(
//         source: ImageSource.camera,
//       );
//       await _navigateToAnalysis(pickedFile);
//     } else {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text(
//               "Camera and microphone permissions are required to record video.",
//             ),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     }
//   }

//   // NEW: Function to show the choice sheet
//   void _showVideoSourceSheet() {
//     showModalBottomSheet(
//       context: context,
//       backgroundColor: Colors.grey[900], // Match theme
//       builder: (context) {
//         return SafeArea(
//           child: Wrap(
//             children: <Widget>[
//               ListTile(
//                 leading: const Icon(Icons.photo_library, color: Colors.white),
//                 title: Text(
//                   'Choose from Gallery',
//                   style: GoogleFonts.quicksand(color: Colors.white),
//                 ),
//                 onTap: () {
//                   Navigator.of(context).pop(); // Close the sheet
//                   _pickVideoFromGallery();
//                 },
//               ),
//               ListTile(
//                 leading: const Icon(Icons.videocam, color: Colors.white),
//                 title: Text(
//                   'Record with Camera',
//                   style: GoogleFonts.quicksand(color: Colors.white),
//                 ),
//                 onTap: () {
//                   Navigator.of(context).pop(); // Close the sheet
//                   _recordVideoWithCamera();
//                 },
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// ML & Analysis
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'package:permission_handler/permission_handler.dart';

// Video File Packages
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:teatapp/Controller/Player_login.dart';
import 'package:teatapp/Model/Result_player.dart';
import 'package:teatapp/view/Athelete/LoginScreen.dart';
import 'package:teatapp/view/Athelete/result.dart';
import 'package:video_player/video_player.dart';
// FIX: Import with a prefix to avoid conflict
import 'package:video_thumbnail/video_thumbnail.dart' as video_thumb;

// Live Camera (for CameraLensDirection enum)
import 'package:camera/camera.dart';

// --- User's UI Packages ---
import 'package:dotted_border/dotted_border.dart';
import 'package:google_fonts/google_fonts.dart';

// Firebase
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Defines the type of analysis to be performed.
enum AnalysisType { general, squat, bicepCurl, cricketBowl }

class PoseDetectorApp extends StatelessWidget {
  const PoseDetectorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pose Detector (Video)',
      theme: ThemeData(
        primarySwatch: Colors.lightBlue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        // Set the default font to Quicksand
        textTheme: GoogleFonts.quicksandTextTheme(Theme.of(context).textTheme),
      ),
      home: const upload_homepage(),
    );
  }
}

// --- NEW Home Page (Based on your Upload_video UI) ---
class upload_homepage extends StatefulWidget {
  const upload_homepage({super.key});
  static late String selectdoption;
  static set selectdoption_set(String ele) {
    selectdoption = ele;
  }

  @override
  State<upload_homepage> createState() => _HomePageState();
}

class _HomePageState extends State<upload_homepage> {
  // --- From your UI code ---
  late VideoPlayerController _controller;

  // --- From my logic ---
  AnalysisType _selectedType = AnalysisType.general;
  final ImagePicker _picker = ImagePicker();

  static late String selectdoption;
  FirebaseStorage firebaseStorage = FirebaseStorage.instance;
  FirebaseFirestore firebaseFirestore = FirebaseFirestore.instance;

  XFile? PickedFile;

  String _getAnalysisTypeDescription(AnalysisType type) {
    switch (type) {
      case AnalysisType.general:
        return "Tracks all joints, positions, and velocities. Good for general movement.";
      case AnalysisType.squat:
        return "Focuses on knee/hip angles, squat depth, and detects knee valgus (caving).";
      case AnalysisType.bicepCurl:
        return "Focuses on elbow angle (range of motion) and wrist velocity.";
      case AnalysisType.cricketBowl:
        return "Focuses on elbow angle to check for a legal (straight) arm action.";
    }
  }

  @override
  void initState() {
    super.initState();
    // Your background video controller
    _controller = VideoPlayerController.asset('assets/videos/upload_video.mp4')
      ..initialize()
          .then((_) {
            _controller.setLooping(true);
            if (mounted) {
              _controller.play();
              setState(() {});
            }
          })
          .catchError((error) {
            print("Error initializing background video: $error");
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Error loading background video."),
                  backgroundColor: Colors.red,
                ),
              );
            }
          });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _navigateToAnalysis(XFile? pickedFile) async {
    if (pickedFile != null && mounted) {
      _controller.pause();
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder:
              (context) => PoseDetectorView(
                videoFile: File(pickedFile.path),
                analysisType: _selectedType,
              ),
        ),
      );
      if (mounted && _controller.value.isInitialized) {
        _controller.play();
      }
    }
  }

  // --- !!! FIXED FUNCTION !!! ---
  Future<void> _pickVideoFromGallery() async {
    final XFile? pickedFile = await _picker.pickVideo(
      source: ImageSource.gallery,
    );

    if (pickedFile != null && mounted) {
      PickedFile = pickedFile; // Store the picked file

      // Call your upload function.
      // This happens in the background while the user analyzes.
      _uploadVideo(pickedFile);

      // Now, navigate to the analysis page
      await _navigateToAnalysis(pickedFile);
    }
  }

  // --- !!! FIXED FUNCTION !!! ---
  Future<void> _recordVideoWithCamera() async {
    var cameraStatus = await Permission.camera.request();
    var micStatus = await Permission.microphone.request();

    if (cameraStatus.isGranted && micStatus.isGranted) {
      final XFile? pickedFile = await _picker.pickVideo(
        source: ImageSource.camera,
      );

      if (pickedFile != null && mounted) {
        PickedFile = pickedFile; // Store the picked file

        // Call your upload function
        _uploadVideo(pickedFile);

        // Now, navigate to the analysis page
        await _navigateToAnalysis(pickedFile);
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Camera and microphone permissions are required to record video.",
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // This function will contain all your upload logic
  Future<void> _uploadVideo(XFile videoFile) async {
    // Use a better file name structure
    String extension = videoFile.path.split('.').last;
    String fileName = '${DateTime.now().millisecondsSinceEpoch}.$extension';

    File file = File(videoFile.path);

    try {
      print("Starting video upload: $fileName");

      TaskSnapshot uploadTask = await firebaseStorage
          .ref('videos/$fileName')
          .putFile(file);

      String downloadUrl = await uploadTask.ref.getDownloadURL();
      print("Video uploaded. URL: $downloadUrl");

      Map<String, dynamic> data = {
        "id": LoginScreen.id,
        "email": LoginScreen.email,
        "videoUrl": downloadUrl,
        "uploadedAt": FieldValue.serverTimestamp(),
      };

      await firebaseFirestore.collection('videos').add(data);
      print("Firestore entry created.");

      // Hide loading indicator and show success
      // (e.g., setState(() => _isUploading = false);)
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Video Uploaded Successfully!"),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      print("Error uploading video: $e");
      // Hide loading indicator
      // (e.g., setState(() => _isUploading = false);)
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error uploading video: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // --- !!! FIXED FUNCTION !!! ---
  void _showVideoSourceSheet() {
    showModalBottomSheet(
      context: context,
      clipBehavior: Clip.antiAliasWithSaveLayer,

      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            shape: BoxShape.rectangle,
            gradient: LinearGradient(
              transform: GradientRotation(100),
              colors: [
                const Color.fromRGBO(38, 1, 243, 1),
                const Color.fromRGBO(23, 1, 223, 1),
                const Color.fromRGBO(136, 2, 224, 1),
                const Color.fromRGBO(231, 3, 220, 0.702),
              ],
            ),
          ),
          child: SafeArea(
            child: Wrap(
              children: <Widget>[
                ListTile(
                  leading: const Icon(Icons.photo_library, color: Colors.white),
                  title: Text(
                    'Choose from Gallery',
                    style: GoogleFonts.quicksand(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onTap: () {
                    Navigator.of(context).pop(); // Close the sheet
                    _pickVideoFromGallery(); // This now handles picking, uploading, and navigation
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.videocam, color: Colors.white),
                  title: Text(
                    'Record with Camera',
                    style: GoogleFonts.quicksand(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onTap: () {
                    Navigator.of(context).pop(); // Close the sheet
                    _recordVideoWithCamera(); // This now handles recording, uploading, and navigation
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Get screen size for dynamic layout adjustments
    final screenSize = MediaQuery.of(context).size;

    return Scaffold(
      // Use a dark background
      backgroundColor: Colors.black,
      body: SingleChildScrollView(
        // Allows content to scroll if it overflows
        child: SizedBox(
          // Constrain the height to avoid unbounded height errors
          // Ensure minimum height matches screen height but allow scrolling if needed
          height: math.max(screenSize.height, 800), // Example minimum height
          width: screenSize.width,
          child: Stack(
            children: [
              // --- Your Background Video ---
              SizedBox(
                height: screenSize.height, // Cover screen height
                width: screenSize.width,
                child:
                    _controller.value.isInitialized
                        ? FittedBox(
                          // Use FittedBox for better scaling control
                          fit: BoxFit.cover, // Cover the entire area
                          child: SizedBox(
                            width: _controller.value.size.width,
                            height: _controller.value.size.height,
                            child: VideoPlayer(_controller),
                          ),
                        )
                        // Show a placeholder or different background if video fails
                        : Container(color: Colors.black),
              ),

              // --- UI Content with safe area and centering ---
              SafeArea(
                // Ensures content doesn't overlap status bar/notches
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20.0,
                  ), // Consistent padding
                  child: Column(
                    mainAxisAlignment:
                        MainAxisAlignment.center, // Center content vertically
                    children: [
                      const Spacer(flex: 1), // Push content down a bit
                      Text(
                        "Upload Video",
                        style: GoogleFonts.quicksand(
                          fontSize: 50,

                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          shadows: [
                            Shadow(
                              blurRadius: 5.0,
                              color: Colors.black.withOpacity(0.5),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(flex: 2), // More space before the box
                      Center(
                        child: DottedBorder(
                          options: RectDottedBorderOptions(
                            strokeWidth: 3,
                            dashPattern: const [5, 5], // Dash, gap
                            padding: const EdgeInsets.all(6),
                            color: Colors.white.withOpacity(0.4),
                            // borderType: BorderType.RRect,
                            // radius: const Radius.circular(20),
                          ),
                          child: Container(
                            // Added Container for padding inside border
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 30,
                            ),
                            decoration: BoxDecoration(
                              // Add a semi-transparent background
                              color: Colors.white.withOpacity(
                                0.4,
                              ), // Slightly more opaque
                              borderRadius: BorderRadius.circular(
                                14,
                              ), // Match border radius
                            ),
                            child: Column(
                              mainAxisSize:
                                  MainAxisSize.min, // Fit content height
                              children: [
                                Container(
                                  height: 120, // Smaller circle
                                  width: 120,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(
                                      colors: [
                                        Color.fromRGBO(38, 1, 243, 0.7),
                                        Color.fromRGBO(23, 1, 223, 0.7),
                                        Color.fromRGBO(136, 2, 224, 0.7),
                                        Color.fromRGBO(231, 3, 220, 0.7),
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons
                                        .cloud_upload_outlined, // More relevant icon
                                    size: 50,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                Text(
                                  "Select Video File",
                                  style: GoogleFonts.quicksand(
                                    fontSize: 22, // Adjusted size
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  "Choose a video file to analyze your performance",
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.quicksand(
                                    fontSize: 14, // Adjusted size
                                    fontWeight: FontWeight.w600,
                                    color:
                                        Colors.white70, // Slightly dimmer text
                                  ),
                                ),
                                const SizedBox(height: 25),

                                // --- MY LOGIC (Analysis Dropdown) ---
                                DropdownButtonFormField<AnalysisType>(
                                  value: _selectedType,
                                  items:
                                      AnalysisType.values.map((type) {
                                        return DropdownMenuItem(
                                          value: type,
                                          child: Text(
                                            type.toString().split('.').last,
                                            style: GoogleFonts.quicksand(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                  onChanged: (type) {
                                    if (type != null) {
                                      setState(() {
                                        _selectedType = type;
                                        upload_homepage.selectdoption =
                                            type.toString();
                                      });
                                    }
                                  },
                                  decoration: InputDecoration(
                                    labelText: "Analysis Type",
                                    labelStyle: GoogleFonts.quicksand(
                                      color: Colors.white70,
                                    ),
                                    filled: true,
                                    fillColor: Colors.white.withOpacity(0.1),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide.none,
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),
                                  ),
                                  dropdownColor:
                                      Colors.grey[900], // Darker dropdown
                                  style: GoogleFonts.quicksand(
                                    color: Colors.white,
                                  ),
                                  iconEnabledColor: Colors.white70,
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8.0,
                                  ),
                                  child: Text(
                                    _getAnalysisTypeDescription(_selectedType),
                                    style: GoogleFonts.quicksand(
                                      fontSize: 12,
                                      color: Colors.white70,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),

                                // --------------------------------
                                const SizedBox(height: 25),
                                Container(
                                  height: 50,
                                  width: 180,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color.fromRGBO(38, 1, 243, 1),
                                        Color.fromRGBO(23, 1, 223, 1),
                                        Color.fromRGBO(136, 2, 224, 1),
                                        Color.fromRGBO(231, 3, 220, 0.8),
                                      ],
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight,
                                    ),
                                    boxShadow: [
                                      // Add subtle shadow
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.3),
                                        blurRadius: 5,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.transparent,
                                      shadowColor: Colors.transparent,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      padding:
                                          EdgeInsets
                                              .zero, // Remove default padding
                                    ),
                                    // *** CHANGED ***
                                    onPressed: _showVideoSourceSheet,
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        const Icon(
                                          Icons.ios_share,
                                          size: 22, // Adjusted size
                                          color: Colors.white,
                                        ),
                                        const SizedBox(width: 10),
                                        Text(
                                          "Choose File",
                                          style: GoogleFonts.quicksand(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w800,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const Spacer(
                        flex: 1,
                      ), // Push content up a bit from bottom
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- Video Analysis Page ---
/// This view is now only for Video File analysis
class PoseDetectorView extends StatefulWidget {
  final File videoFile;
  final AnalysisType analysisType;

  const PoseDetectorView({
    super.key,
    required this.videoFile,
    required this.analysisType,
  });

  @override
  State<PoseDetectorView> createState() => _PoseDetectorViewState();
}

class _PoseDetectorViewState extends State<PoseDetectorView> {
  // Video player
  VideoPlayerController? _videoController;
  FirebaseFirestore firebaseFirestore = FirebaseFirestore.instance;
  // Pose detection
  late PoseDetector _poseDetector;
  final AnalysisService _analysisService = AnalysisService();
  bool _isBusy = false;
  CustomPainter? _customPainter;
  Size _videoSize = Size.zero;
  Timer? _videoProcessingTimer;
  Pose? _previousPose;

  // Analysis Data
  final List<Map<String, dynamic>> _analysisResults = [];
  bool _isAnalysisComplete = false;
  String _message = "Loading video...";

  @override
  void initState() {
    super.initState();
    _poseDetector = PoseDetector(options: PoseDetectorOptions());
    _initializeVideo(widget.videoFile);
  }

  @override
  void dispose() {
    _videoProcessingTimer?.cancel();
    // Ensure controller is disposed only if initialized
    if (_videoController != null && _videoController!.value.isInitialized) {
      _videoController!.removeListener(_videoListener); // Remove listener
      _videoController!.dispose();
    }
    _poseDetector.close();
    super.dispose();
  }

  Future<void> _initializeVideo(File videoFile) async {
    _videoController = VideoPlayerController.file(videoFile);

    try {
      await _videoController!.initialize();
      // Use mounted check before accessing controller or setting state
      if (!mounted) return;

      _videoSize = _videoController!.value.size;
      _videoController!.setLooping(false); // Play once
      _videoController!.addListener(
        _videoListener,
      ); // Add listener AFTER initialize
      await _videoController!.play(); // Start playing

      setState(() {
        _isAnalysisComplete = false;
        _message = "Analyzing video...";
      });
      _startVideoProcessing();
    } catch (e) {
      print("Error initializing video: $e");
      if (mounted) {
        setState(() {
          _message = "Error: Could not load video.";
        });
      }
    }
  }

  void _videoListener() {
    // Check if video finished *and* we are not busy with the last frame
    // Add null checks and mounted check
    if (_videoController != null &&
        _videoController!.value.isInitialized &&
        _videoController!.value.position >= _videoController!.value.duration &&
        !_videoController!.value.isPlaying &&
        !_isAnalysisComplete &&
        !_isBusy &&
        mounted) {
      // Check mounted before setState
      _videoProcessingTimer?.cancel();
      _previousPose = null;
      setState(() {
        _isAnalysisComplete = true;
        _message = "Analysis Complete! Click 'View Results'.";
      });
    }
  }

  void _startVideoProcessing() {
    _videoProcessingTimer?.cancel();
    // Process slightly faster for potentially smoother updates, but ensure system can keep up
    const int frameIntervalMs = 400; // ~2.5 frames per second
    _videoProcessingTimer = Timer.periodic(
      const Duration(milliseconds: frameIntervalMs),
      (timer) {
        // Check if controller is initialized before accessing value
        if (!_isBusy &&
            _videoController != null &&
            _videoController!.value.isInitialized) {
          _processVideoFrame(frameIntervalMs / 1000.0);
        }
      },
    );
  }

  Future<void> _processVideoFrame(double timeDelta) async {
    // Add more safety checks
    if (_isBusy ||
        !mounted ||
        _videoController == null ||
        !_videoController!.value.isInitialized ||
        _videoController!.value.position >= _videoController!.value.duration) {
      _videoListener(); // Check completion status again
      return;
    }
    _isBusy = true;

    final int timeMs = _videoController!.value.position.inMilliseconds;
    final String tempPath = (await getTemporaryDirectory()).path;
    // Ensure unique frame path even if processing is fast
    final String framePath =
        '$tempPath/frame_${DateTime.now().millisecondsSinceEpoch}.jpg';

    File? frameFile; // Keep track of the file
    try {
      // Extract frame using video_thumb
      final String? generatedPath = await video_thumb
          .VideoThumbnail.thumbnailFile(
        video: widget.videoFile.path,
        thumbnailPath: tempPath, // Directory to save in
        // Let library name the file initially if specific naming causes issues
        // Specify timeMs for the frame extraction time
        timeMs: timeMs,
        imageFormat: video_thumb.ImageFormat.JPEG,
        quality: 90, // Keep quality high for detection
        // Optional: Reduce size for faster processing, but may lose accuracy
        // maxWidth: 640,
        // maxHeight: 480,
      );

      if (generatedPath == null || !await File(generatedPath).exists()) {
        throw Exception("Failed to generate thumbnail file at ${timeMs}ms.");
      }
      frameFile = File(generatedPath); // Use the actual path returned

      final InputImage inputImage = InputImage.fromFilePath(
        frameFile.path,
      ); // Use the generated path
      final List<Pose> poses = await _poseDetector.processImage(inputImage);

      if (poses.isNotEmpty) {
        final Pose currentPose =
            poses.first; // Analyze the first detected person
        final analysis = _analysisService.analyzeFrame(
          currentPose,
          _previousPose,
          widget.analysisType,
          timeDelta, // Pass time delta for velocity
        );
        _analysisResults.add(analysis);
        _previousPose =
            currentPose; // Update for next frame's velocity calculation
      }

      // Update the painter only if mounted
      if (mounted) {
        setState(() {
          // Determine video size for painter if not already set, using InputImage metadata if available
          if (_videoSize == Size.zero && inputImage.metadata?.size != null) {
            _videoSize = inputImage.metadata!.size;
          } else if (_videoSize == Size.zero) {
            _videoSize =
                _videoController!.value.size; // Fallback to controller size
          }
          _customPainter = PosePainter(
            poses,
            _videoSize,
            CameraLensDirection.back,
          );
        });
      }
    } catch (e) {
      print("Error processing frame at ${timeMs}ms: $e");
    } finally {
      _isBusy = false;
      // Clean up the temporary frame file if it exists
      try {
        if (frameFile != null && await frameFile.exists()) {
          await frameFile.delete();
        }
      } catch (e) {
        print("Error deleting temp frame file: $e");
      }
    }
  }

  void _navigateToResults() {
    if (_analysisResults.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("No analysis data found!")));
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => ResultPage(
              analysisData: List<Map<String, dynamic>>.from(_analysisResults),
              analysisType: widget.analysisType,
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Analysis: ${widget.analysisType.toString().split(".").last}',
        ),
        backgroundColor: Colors.black, // Match background
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      backgroundColor: Colors.black, // Match background
      body: Center(
        child:
            _videoController != null && _videoController!.value.isInitialized
                ? AspectRatio(
                  aspectRatio: _videoController!.value.aspectRatio,
                  child: Stack(
                    fit: StackFit.expand,
                    alignment: Alignment.center, // Center the children
                    children: [
                      VideoPlayer(_videoController!),
                      // Make sure painter covers the video
                      Positioned.fill(
                        child:
                            _customPainter != null
                                ? CustomPaint(painter: _customPainter)
                                : Container(), // Empty container if no painter yet
                      ),
                    ],
                  ),
                )
                // Show message centered with white text
                : Text(
                  _message,
                  style: GoogleFonts.quicksand(
                    fontSize: 18,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
      ),
      floatingActionButtonLocation:
          FloatingActionButtonLocation.centerFloat, // Center FAB
      floatingActionButton:
          _isAnalysisComplete
              ? FloatingActionButton.extended(
                onPressed: _navigateToResults,
                icon: const Icon(Icons.analytics_outlined),
                label: Text(
                  "View Results",
                  style: GoogleFonts.quicksand(fontWeight: FontWeight.bold),
                ),
                backgroundColor: Colors.deepPurpleAccent, // Use a theme color
                foregroundColor: Colors.white, // Ensure text is white
              )
              : FloatingActionButton.extended(
                onPressed: () {}, // Disable button while processing
                backgroundColor: Colors.grey.shade700, // Dimmed color
                label: Row(
                  mainAxisSize: MainAxisSize.min, // Prevent excessive width
                  children: [
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      _message,
                      style: GoogleFonts.quicksand(color: Colors.white),
                    ),
                  ],
                ),
              ),
    );
  }
}

// --- Analysis Service Class (Keep as is from previous version) ---
class AnalysisService {
  final FirebaseFirestore firebaseFirestore = FirebaseFirestore.instance;
  PlayerLogin login = PlayerLogin();
  double _calculateAngle(PoseLandmark? p1, PoseLandmark? p2, PoseLandmark? p3) {
    if (p1 == null || p2 == null || p3 == null) return 0.0;
    final v1 = (p1.x - p2.x, p1.y - p2.y, p1.z - p2.z);
    final v2 = (p3.x - p2.x, p3.y - p2.y, p3.z - p2.z);
    final dotProduct = (v1.$1 * v2.$1) + (v1.$2 * v2.$2) + (v1.$3 * v2.$3);
    final mag1 = math.sqrt(v1.$1 * v1.$1 + v1.$2 * v1.$2 + v1.$3 * v1.$3);
    final mag2 = math.sqrt(v2.$1 * v2.$1 + v2.$2 * v2.$2 + v2.$3 * v2.$3);
    if (mag1 == 0 || mag2 == 0) return 0.0;
    final cosTheta = math.max(-1.0, math.min(1.0, dotProduct / (mag1 * mag2)));
    return math.acos(cosTheta) * (180.0 / math.pi);
  }

  double _calculateDistance(PoseLandmark? p1, PoseLandmark? p2) {
    if (p1 == null || p2 == null) return 0.0;
    final dx = p1.x - p2.x;
    final dy = p1.y - p2.y;
    final dz = p1.z - p2.z;
    return math.sqrt(dx * dx + dy * dy + dz * dz);
  }

  double _calculateDistance2D(PoseLandmark? p1, PoseLandmark? p2) {
    if (p1 == null || p2 == null) return 0.0;
    final dx = p1.x - p2.x;
    final dy = p1.y - p2.y;
    return math.sqrt(dx * dx + dy * dy);
  }

  Map<String, dynamic> analyzeFrame(
    Pose currentPose,
    Pose? previousPose,
    AnalysisType type,
    double timeDelta,
  ) {
    final Map<String, dynamic> results = {};
    if (timeDelta <= 0) timeDelta = 0.016; // Assume ~60fps if delta is 0

    final landmarks = currentPose.landmarks;
    final prevLandmarks = previousPose?.landmarks;

    final leftShoulder = landmarks[PoseLandmarkType.leftShoulder];
    final rightShoulder = landmarks[PoseLandmarkType.rightShoulder];
    final leftHip = landmarks[PoseLandmarkType.leftHip];
    final rightHip = landmarks[PoseLandmarkType.rightHip];
    final nose = landmarks[PoseLandmarkType.nose];
    final leftKnee = landmarks[PoseLandmarkType.leftKnee];
    final rightKnee = landmarks[PoseLandmarkType.rightKnee];

    double postureScore = 0.0;
    if (leftShoulder != null &&
        rightShoulder != null &&
        leftHip != null &&
        rightHip != null &&
        nose != null) {
      final shoulderWidth = _calculateDistance2D(leftShoulder, rightShoulder);
      if (shoulderWidth > 0.05) {
        // Adjusted threshold
        final midShoulderX = (leftShoulder.x + rightShoulder.x) / 2;
        final midHipX = (leftHip.x + rightHip.x) / 2;

        final headAlignmentError = (nose.x - midShoulderX).abs();
        // Normalize error by shoulder width - larger error relative to width is worse
        final headScore = math.max(
          0.0,
          100 * (1 - (headAlignmentError / (shoulderWidth * 1.5))),
        ); // Allow some leeway

        final torsoAlignmentError = (midShoulderX - midHipX).abs();
        // Normalize error by shoulder width
        final torsoScore = math.max(
          0.0,
          100 * (1 - (torsoAlignmentError / (shoulderWidth * 1.5))),
        ); // Allow some leeway

        postureScore = (headScore + torsoScore) / 2;
      }
    }
    results['postureScore'] = postureScore;

    bool kneeValgusRisk = false;
    if (leftKnee != null &&
        rightKnee != null &&
        leftHip != null &&
        rightHip != null) {
      final kneeDistance = (leftKnee.x - rightKnee.x).abs();
      final hipDistance = (leftHip.x - rightHip.x).abs();
      if (hipDistance > 0.05) {
        // Adjusted threshold
        // Knees significantly narrower than hips (e.g., < 80% of hip width) indicates risk
        kneeValgusRisk = (kneeDistance < hipDistance * 0.8);
      }
    }
    results['injuryRiskDetected'] = kneeValgusRisk;
    login.getSharedPrefData();
    switch (type) {
      case AnalysisType.general:
        results['leftElbowAngle'] = _calculateAngle(
          leftShoulder,
          landmarks[PoseLandmarkType.leftElbow],
          landmarks[PoseLandmarkType.leftWrist],
        );
        results['rightElbowAngle'] = _calculateAngle(
          rightShoulder,
          landmarks[PoseLandmarkType.rightElbow],
          landmarks[PoseLandmarkType.rightWrist],
        );
        results['leftKneeAngle'] = _calculateAngle(
          leftHip,
          leftKnee,
          landmarks[PoseLandmarkType.leftAnkle],
        );
        results['rightKneeAngle'] = _calculateAngle(
          rightHip,
          rightKnee,
          landmarks[PoseLandmarkType.rightAnkle],
        );

        if (leftHip != null &&
            rightHip != null &&
            nose != null &&
            landmarks[PoseLandmarkType.leftWrist] != null) {
          final midHipY = (leftHip.y + rightHip.y) / 2;
          // Relative position (Y-axis: higher value means lower on screen)
          results['headPosRelative'] = nose.y - midHipY;
          results['leftHandPosRelative'] =
              landmarks[PoseLandmarkType.leftWrist]!.y - midHipY;
        } else {
          results['headPosRelative'] = 0.0;
          results['leftHandPosRelative'] = 0.0;
        }

        results['leftWristVelocity'] =
            _calculateDistance(
              landmarks[PoseLandmarkType.leftWrist],
              prevLandmarks?[PoseLandmarkType.leftWrist],
            ) /
            timeDelta;
        results['rightWristVelocity'] =
            _calculateDistance(
              landmarks[PoseLandmarkType.rightWrist],
              prevLandmarks?[PoseLandmarkType.rightWrist],
            ) /
            timeDelta;
        Map<String, dynamic> general_map = {};
        general_map.addAll({
          "id": LoginScreen.id,
          "injuryRiskDetected": kneeValgusRisk,
          "leftElbowAngle": _calculateAngle(
            leftShoulder,
            landmarks[PoseLandmarkType.leftElbow],
            landmarks[PoseLandmarkType.leftWrist],
          ),
          "rightElbowAngle": _calculateAngle(
            rightShoulder,
            landmarks[PoseLandmarkType.rightElbow],
            landmarks[PoseLandmarkType.rightWrist],
          ),
          "leftKneeAngle": _calculateAngle(
            leftHip,
            leftKnee,
            landmarks[PoseLandmarkType.leftAnkle],
          ),
          "rightKneeAngle": _calculateAngle(
            rightHip,
            rightKnee,
            landmarks[PoseLandmarkType.rightAnkle],
          ),
          "leftWristVelocity":
              _calculateDistance(
                landmarks[PoseLandmarkType.leftWrist],
                prevLandmarks?[PoseLandmarkType.leftWrist],
              ) /
              timeDelta,
          "rightWristVelocity":
              _calculateDistance(
                landmarks[PoseLandmarkType.rightWrist],
                prevLandmarks?[PoseLandmarkType.rightWrist],
              ) /
              timeDelta,
        });
        firebaseFirestore
            .collection("Result")
            .doc("Analyst")
            .collection("general")
            .doc(FirebaseAuth.instance.currentUser!.uid)
            .set(general_map);
        break;

      case AnalysisType.squat:
        final leftAnkle = landmarks[PoseLandmarkType.leftAnkle];
        final rightAnkle = landmarks[PoseLandmarkType.rightAnkle];
        results['leftKneeAngle'] = _calculateAngle(
          leftHip,
          leftKnee,
          leftAnkle,
        );
        results['rightKneeAngle'] = _calculateAngle(
          rightHip,
          rightKnee,
          rightAnkle,
        ); // Also calculate right knee
        // Depth check: hip Y > knee Y (higher Y is lower on screen)
        results['squatDepth'] =
            ((leftHip?.y ?? 0) > (leftKnee?.y ?? 0)) &&
            ((rightHip?.y ?? 0) > (rightKnee?.y ?? 0));

        bool kneeOverToeRisk = false;
        if (leftKnee != null &&
            leftAnkle != null &&
            rightKnee != null &&
            rightAnkle != null) {
          // Z-depth risk: Knee Z > Ankle Z (closer to camera) suggests knee is too far forward
          // Threshold needs tuning based on camera setup
          const zThreshold = 0.15; // Example threshold
          kneeOverToeRisk =
              (leftKnee.z > leftAnkle.z + zThreshold) ||
              (rightKnee.z > rightAnkle.z + zThreshold);
        }
        results['injuryRiskDetected'] = kneeValgusRisk || kneeOverToeRisk;
        Map<String, dynamic> squrt_map = {
          "id": LoginScreen.id,
          "leftKneeAngle": _calculateAngle(leftHip, leftKnee, leftAnkle),
          "rightKneeAngle": _calculateAngle(rightHip, rightKnee, rightAnkle),
          "squatDepth":
              ((leftHip?.y ?? 0) > (leftKnee?.y ?? 0)) &&
              ((rightHip?.y ?? 0) > (rightKnee?.y ?? 0)),
        };
        firebaseFirestore
            .collection("Result")
            .doc("Analyst")
            .collection("squrt")
            .doc(FirebaseAuth.instance.currentUser!.uid)
            .set(squrt_map);
        break;

      case AnalysisType.bicepCurl:
        final leftWrist = landmarks[PoseLandmarkType.leftWrist];
        final leftElbow = landmarks[PoseLandmarkType.leftElbow];
        // Could also calculate right side if needed
        results['leftElbowAngle'] = _calculateAngle(
          leftShoulder,
          leftElbow,
          leftWrist,
        );
        results['leftWristVelocity'] =
            _calculateDistance(
              leftWrist,
              prevLandmarks?[PoseLandmarkType.leftWrist],
            ) /
            timeDelta;
        // Injury risk from knee valgus isn't relevant here
        results['injuryRiskDetected'] = false;

        Map<String, dynamic> bicepCurl_map = {
          "id": LoginScreen.id,
          "leftElbowAngle": _calculateAngle(leftShoulder, leftElbow, leftWrist),
          "leftWristVelocity":
              _calculateDistance(
                leftWrist,
                prevLandmarks?[PoseLandmarkType.leftWrist],
              ) /
              timeDelta,
        };
        firebaseFirestore
            .collection("Result")
            .doc("Analyst")
            .collection("bicepCurl")
            .doc(FirebaseAuth.instance.currentUser!.uid)
            .set(bicepCurl_map);
        break;

      case AnalysisType.cricketBowl:
        // Assuming right-arm bowler for simplicity
        final rightElbow = landmarks[PoseLandmarkType.rightElbow];
        final rightWrist = landmarks[PoseLandmarkType.rightWrist];
        final elbowAngle = _calculateAngle(
          rightShoulder,
          rightElbow,
          rightWrist,
        );
        results['elbowAngle'] = elbowAngle;
        // Legal threshold for elbow extension in cricket is typically 15 degrees bend (165 straight)
        final bool isArmStraight = elbowAngle > 165;
        results['armStraight'] = isArmStraight;
        // Risk (illegal action) is true if arm bends too much
        results['injuryRiskDetected'] = !isArmStraight;
        Map<String, dynamic> cricket_map = {
          "id": LoginScreen.id,
          "elbowAngle": elbowAngle,
        };
        firebaseFirestore
            .collection("Result")
            .doc("Analyst")
            .collection("cricket")
            .doc(FirebaseAuth.instance.currentUser!.uid)
            .set(cricket_map);
        break;
    }
    return results;
  }
}

// --- Dynamic Result Page (Keep as is from previous version) ---
class ResultPage extends StatelessWidget {
  final List<Map<String, dynamic>> analysisData;
  final AnalysisType analysisType;

  ResultPage({
    super.key,
    required this.analysisData,
    required this.analysisType,
  });
  FirebaseFirestore firebaseFirestore = FirebaseFirestore.instance;
  PlayerLogin login = PlayerLogin();

  double _getAverage(String key) {
    if (analysisData.isEmpty) return 0.0;
    double sum = 0;
    int count = 0;
    for (final frame in analysisData) {
      if (frame[key] is num) {
        sum += frame[key];
        count++;
      }
    }
    return (count == 0) ? 0.0 : (sum / count);
  }

  Map<String, double> _getRange(String key) {
    if (analysisData.isEmpty) return {'min': 0, 'max': 0};
    double min = double.maxFinite;
    double max = double.minPositive;
    for (final frame in analysisData) {
      if (frame[key] is num) {
        final val = frame[key] as num;
        if (val < min) min = val.toDouble();
        if (val > max) max = val.toDouble();
      }
    }
    // Handle cases where min/max weren't updated (e.g., all values were 0)
    return {
      'min': min == double.maxFinite ? 0 : min,
      'max': max == double.minPositive ? 0 : max,
    };
  }

  double _getPercentageTrue(String key) {
    if (analysisData.isEmpty) return 0.0;
    int trueCount = 0;
    for (final frame in analysisData) {
      if (frame[key] == true) {
        trueCount++;
      }
    }
    // Avoid division by zero if analysisData is empty (already handled, but good practice)
    return analysisData.isEmpty ? 0.0 : (trueCount / analysisData.length) * 100;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Results: ${analysisType.toString().split('.').last}"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Text(
            "Analysis Score Card",
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          ..._buildResultWidgets(context),
          const SizedBox(height: 32),
          Text("Raw Data", style: Theme.of(context).textTheme.headlineSmall),
          ExpansionTile(
            title: const Text("Show Frame-by-Frame Data"),
            subtitle: Text("${analysisData.length} frames processed"),
            children:
                analysisData.map((frame) {
                  return Card(
                    margin: const EdgeInsets.symmetric(
                      vertical: 4.0,
                    ), // Add some spacing
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      // Format output nicely
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children:
                            frame.entries.map((e) {
                              final valueString =
                                  e.value is double
                                      ? (e.value as double).toStringAsFixed(1)
                                      : e.value.toString();
                              return Text(
                                "${e.key}: $valueString",
                                style: GoogleFonts.quicksand(),
                              ); // Apply font
                            }).toList(),
                      ),
                    ),
                  );
                }).toList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => upload_homepage()),
            (Route<dynamic> route) => true,
          );
        },
        child: Icon(Icons.home_max),
      ),
    );
  }

  // --- !!! FIXED FUNCTION !!! ---
  List<Widget> _buildResultWidgets(BuildContext context) {
    // --- Common Stats ---

    final avgPostureScore = _getAverage('postureScore');
    final injuryRiskPercent = _getPercentageTrue('injuryRiskDetected');

    // --- 1. Create ONE model instance ---
    Result_player_model resultModel = Result_player_model(
      pose_score: avgPostureScore.toStringAsFixed(1),
      risk_score: injuryRiskPercent.toStringAsFixed(0),
    );

    List<Widget> commonWidgets = [
      _ResultCard(
        title: "Average Posture Score",
        value: "${avgPostureScore.toStringAsFixed(1)} / 100",
        subtitle: "Based on head and torso alignment.",
        valueColor:
            avgPostureScore > 85
                ? Colors.green
                : (avgPostureScore > 60 ? Colors.orange : Colors.red),
      ),
      _ResultCard(
        title: "Injury Risk",
        value: "${injuryRiskPercent.toStringAsFixed(0)}% of frames",
        subtitle: "Percentage of frames with potential risk detected.",
        valueColor:
            injuryRiskPercent > 20
                ? Colors.red
                : (injuryRiskPercent > 5 ? Colors.orange : Colors.green),
      ),
      const Divider(height: 32, thickness: 1, indent: 8, endIndent: 8),
    ];

    List<Widget> sportSpecificWidgets = [];
    login.getSharedPrefData();
    switch (analysisType) {
      case AnalysisType.general:
        // --- 2. Populate the EXISTING model ---
        resultModel.left_elbo_angle = _getAverage(
          'leftElbowAngle',
        ).toStringAsFixed(1);
        resultModel.right_knee_angle = _getAverage(
          'rightKneeAngle',
        ).toStringAsFixed(1);
        resultModel.left_wrist_velocity = _getAverage(
          'leftWristVelocity',
        ).toStringAsFixed(2);

        sportSpecificWidgets = [
          _ResultCard(
            title: "Avg. Left Elbow Angle",
            value: "${_getAverage('leftElbowAngle').toStringAsFixed(1)}°",
          ),
          _ResultCard(
            title: "Avg. Right Knee Angle",
            value: "${_getAverage('rightKneeAngle').toStringAsFixed(1)}°",
          ),
          _ResultCard(
            title: "Avg. Left Wrist Velocity",
            value:
                "${_getAverage('leftWristVelocity').toStringAsFixed(2)} units/sec",
          ),
        ];
        Map<String, dynamic> general_map = {};
        general_map.addAll({
          "id": LoginScreen.id,
          "Average_Posture_Score": avgPostureScore.toStringAsFixed(1),
          "Injury_Risk": injuryRiskPercent.toStringAsFixed(0),
          "leftElbowAngle": _getAverage('leftElbowAngle').toStringAsFixed(1),
          "rightKneeAngle": _getAverage('rightKneeAngle').toStringAsFixed(1),
          "leftWristVelocity": _getAverage(
            'leftWristVelocity',
          ).toStringAsFixed(2),
        });
        firebaseFirestore
            .collection("Result")
            .doc("Type")
            .collection("general")
            .doc(FirebaseAuth.instance.currentUser!.uid)
            .set(general_map);
        break;
      case AnalysisType.squat:
        final range = _getRange('leftKneeAngle');

        // --- 2. Populate the EXISTING model ---
        resultModel.min_knee_angle = range['min']?.toStringAsFixed(1);
        resultModel.max_knee_angle = range['max']?.toStringAsFixed(1);
        resultModel.depth_achieved = _getPercentageTrue(
          'squatDepth',
        ).toStringAsFixed(0);

        sportSpecificWidgets = [
          _ResultCard(
            title: "Min Knee Angle (Depth)",
            value: "${range['min']?.toStringAsFixed(1)}°",
          ),
          _ResultCard(
            title: "Max Knee Angle (Stand)",
            value: "${range['max']?.toStringAsFixed(1)}°",
          ),
          _ResultCard(
            title: "Depth Achieved",
            value:
                "${_getPercentageTrue('squatDepth').toStringAsFixed(0)}% of time",
            subtitle: "Percentage of time hips were below knees.",
          ),
        ];
        Map<String, dynamic> squrt = {};
        squrt.addAll({
          "id": LoginScreen.id,
          "Average_Posture_Score": avgPostureScore.toStringAsFixed(1),
          "Injury_Risk": injuryRiskPercent.toStringAsFixed(0),
          "leftKneeAngle": _getRange('leftKneeAngle'),
          "min_knee_angle": range['min']?.toStringAsFixed(1),
          "max_knee_angle": range['max']?.toStringAsFixed(1),
          "depth_achieved": _getPercentageTrue('squatDepth').toStringAsFixed(0),
        });
        firebaseFirestore
            .collection("Result")
            .doc("Type")
            .collection("squrt")
            .doc(FirebaseAuth.instance.currentUser!.uid)
            .set(squrt);
        break;
      case AnalysisType.bicepCurl:
        final range = _getRange('leftElbowAngle');

        // --- 2. Populate the EXISTING model ---
        resultModel.min_elbo_angle = range['min']?.toStringAsFixed(1);
        resultModel.max_elbo_angle = range['max']?.toStringAsFixed(1);
        // Note: You might want to add peak velocity to your model
        // resultModel.peak_wrist_velocity = _getRange('leftWristVelocity')['max']?.toStringAsFixed(2);

        sportSpecificWidgets = [
          _ResultCard(
            title: "Min Elbow Angle (Flexed)",
            value: "${range['min']?.toStringAsFixed(1)}°",
          ),
          _ResultCard(
            title: "Max Elbow Angle (Extended)",
            value: "${range['max']?.toStringAsFixed(1)}°",
          ),
          _ResultCard(
            title: "Peak Wrist Velocity",
            value:
                "${_getRange('leftWristVelocity')['max']?.toStringAsFixed(2)} units/sec",
          ),
        ];
        Map<String, dynamic> bicepCurl_map = {};
        bicepCurl_map.addAll({
          "id": LoginScreen.id,
          "Average_Posture_Score": avgPostureScore.toStringAsFixed(1),
          "Injury_Risk": injuryRiskPercent.toStringAsFixed(0),
          "leftElbowAngle": _getRange('leftElbowAngle'),
          "min_elbo_angle": range['min']?.toStringAsFixed(1),
          "max_elbo_angle": range['max']?.toStringAsFixed(1),
        });
        firebaseFirestore
            .collection("Result")
            .doc("Type")
            .collection("bicep")
            .doc(FirebaseAuth.instance.currentUser!.uid)
            .set(bicepCurl_map);

        break;
      case AnalysisType.cricketBowl:
        final avgElbowAngle = _getAverage('elbowAngle');

        // --- 2. Populate the EXISTING model ---
        resultModel.elbow_angle = avgElbowAngle.toStringAsFixed(1);
        resultModel.arm_straightness = _getPercentageTrue(
          'armStraight',
        ).toStringAsFixed(0);

        sportSpecificWidgets = [
          _ResultCard(
            title: "Avg. Elbow Angle",
            value: "${avgElbowAngle.toStringAsFixed(1)}°",
          ),
          _ResultCard(
            title: "Arm Straightness",
            value:
                "${_getPercentageTrue('armStraight').toStringAsFixed(0)}% of time",
            subtitle:
                "Percentage of time arm was considered 'straight' (>165°).",
            valueColor:
                _getPercentageTrue('armStraight') > 80
                    ? Colors.green
                    : Colors.red,
          ),
        ];
        Map<String, dynamic> cricket_map = {};
        cricket_map.addAll({
          "id": LoginScreen.id,
          "Average_Posture_Score": avgPostureScore.toStringAsFixed(1),
          "Injury_Risk": injuryRiskPercent.toStringAsFixed(0),
          "elbowAngle": _getAverage('elbowAngle'),
          "arm_straightness": _getPercentageTrue(
            'armStraight',
          ).toStringAsFixed(0),
        });
        firebaseFirestore
            .collection("Result")
            .doc("Type")
            .collection("Cricket")
            .doc(FirebaseAuth.instance.currentUser!.uid)
            .set(cricket_map);
        break;
    }

    // --- 3. Now you can USE the fully populated model ---
    // For example, print it to debug or save it to Firestore
    print("Final Result Model Populated:");
    print("Pose Score: ${resultModel.pose_score}");
    print("Risk Score: ${resultModel.risk_score}");
    if (resultModel.elbow_angle != null) {
      print("Elbow Angle: ${resultModel.elbow_angle}");
    }
    // ... print other fields ...

    return commonWidgets + sportSpecificWidgets;
  }
}

/// A simple helper widget for the result page
class _ResultCard extends StatelessWidget {
  final String title;
  final String value;
  final String? subtitle;
  final Color? valueColor;

  const _ResultCard({
    required this.title,
    required this.value,
    this.subtitle,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 6.0), // Add margin
      child: ListTile(
        title: Text(
          title,
          style: GoogleFonts.quicksand(fontWeight: FontWeight.w600),
        ),
        trailing: Text(
          value,
          style: GoogleFonts.quicksand(
            fontSize: Theme.of(context).textTheme.titleLarge?.fontSize,
            color: valueColor ?? Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle:
            subtitle != null
                ? Text(subtitle!, style: GoogleFonts.quicksand())
                : null,
      ),
    );
  }
}

// --- Custom Painter ---
class PosePainter extends CustomPainter {
  final List<Pose> poses;
  final Size absoluteImageSize;
  final CameraLensDirection lensDirection;

  PosePainter(this.poses, this.absoluteImageSize, this.lensDirection);

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.0
          ..color = Colors.green;
    final leftPaint =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.0
          ..color = Colors.yellow;
    final rightPaint =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.0
          ..color = Colors.blueAccent;

    for (final pose in poses) {
      Offset getOffset(PoseLandmark joint) {
        // Check for invalid size
        if (absoluteImageSize.width <= 0 ||
            absoluteImageSize.height <= 0 ||
            size.width <= 0 ||
            size.height <= 0) {
          return Offset.zero;
        }
        final double scaleX = size.width / absoluteImageSize.width;
        final double scaleY = size.height / absoluteImageSize.height;
        // Use 'contain' scaling to fit the whole image within the widget bounds
        final double scale = math.min(scaleX, scaleY);

        // Calculate offsets to center the scaled image
        final double offsetX =
            (size.width - absoluteImageSize.width * scale) / 2;
        final double offsetY =
            (size.height - absoluteImageSize.height * scale) / 2;

        double x = joint.x * scale + offsetX;
        // Mirror horizontally if it's the front camera
        if (lensDirection == CameraLensDirection.front) {
          x = size.width - x;
        }
        double y = joint.y * scale + offsetY;

        // Clamp coordinates to be within the canvas bounds
        x = x.clamp(0, size.width);
        y = y.clamp(0, size.height);

        return Offset(x, y);
      }

      void drawLine(
        PoseLandmarkType type1,
        PoseLandmarkType type2,
        Paint paintType,
      ) {
        final PoseLandmark? joint1 = pose.landmarks[type1];
        final PoseLandmark? joint2 = pose.landmarks[type2];
        if (joint1 != null && joint2 != null) {
          canvas.drawLine(getOffset(joint1), getOffset(joint2), paintType);
        }
      }

      // Draw dots for all available landmarks
      pose.landmarks.forEach((_, landmark) {
        // Optionally draw only if landmark is likely visible
        if (landmark.likelihood > 0.3) {
          // Adjust threshold as needed
          canvas.drawCircle(
            getOffset(landmark),
            3,
            paint,
          ); // Slightly larger dots
        }
      });

      // Draw skeleton lines
      drawLine(
        PoseLandmarkType.leftShoulder,
        PoseLandmarkType.rightShoulder,
        paint,
      );
      drawLine(PoseLandmarkType.leftHip, PoseLandmarkType.rightHip, paint);
      drawLine(PoseLandmarkType.leftShoulder, PoseLandmarkType.leftHip, paint);
      drawLine(
        PoseLandmarkType.rightShoulder,
        PoseLandmarkType.rightHip,
        paint,
      );
      drawLine(
        PoseLandmarkType.leftShoulder,
        PoseLandmarkType.leftElbow,
        leftPaint,
      );
      drawLine(
        PoseLandmarkType.leftElbow,
        PoseLandmarkType.leftWrist,
        leftPaint,
      );
      drawLine(
        PoseLandmarkType.rightShoulder,
        PoseLandmarkType.rightElbow,
        rightPaint,
      );
      drawLine(
        PoseLandmarkType.rightElbow,
        PoseLandmarkType.rightWrist,
        rightPaint,
      );
      drawLine(PoseLandmarkType.leftHip, PoseLandmarkType.leftKnee, leftPaint);
      drawLine(
        PoseLandmarkType.leftKnee,
        PoseLandmarkType.leftAnkle,
        leftPaint,
      );
      drawLine(
        PoseLandmarkType.rightHip,
        PoseLandmarkType.rightKnee,
        rightPaint,
      );
      drawLine(
        PoseLandmarkType.rightKnee,
        PoseLandmarkType.rightAnkle,
        rightPaint,
      );

      // Optional: Draw lines for feet
      drawLine(
        PoseLandmarkType.leftAnkle,
        PoseLandmarkType.leftFootIndex,
        leftPaint,
      );
      drawLine(
        PoseLandmarkType.rightAnkle,
        PoseLandmarkType.rightFootIndex,
        rightPaint,
      );
      drawLine(
        PoseLandmarkType.leftHeel,
        PoseLandmarkType.leftFootIndex,
        leftPaint,
      );
      drawLine(
        PoseLandmarkType.rightHeel,
        PoseLandmarkType.rightFootIndex,
        rightPaint,
      );

      // Optional: Draw lines for hands/fingers
      // drawLine(PoseLandmarkType.leftWrist, PoseLandmarkType.leftIndex, leftPaint);
      // drawLine(PoseLandmarkType.rightWrist, PoseLandmarkType.rightIndex, rightPaint);
    }
  }

  @override
  bool shouldRepaint(covariant PosePainter oldDelegate) {
    // Repaint if poses, image size, or lens direction change
    return oldDelegate.poses != poses ||
        oldDelegate.absoluteImageSize != absoluteImageSize ||
        oldDelegate.lensDirection != lensDirection;
  }
}

// import 'dart:async';
// import 'dart:io';
// import 'dart:math' as math;
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';

// // ML & Analysis
// import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
// import 'package:permission_handler/permission_handler.dart';

// // Video File Packages
// import 'package:image_picker/image_picker.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:teatapp/Model/Result_player.dart';
// import 'package:teatapp/view/Athelete/result.dart';
// import 'package:video_player/video_player.dart';
// // FIX: Import with a prefix to avoid conflict
// import 'package:video_thumbnail/video_thumbnail.dart' as video_thumb;

// // Live Camera (for CameraLensDirection enum)
// import 'package:camera/camera.dart';



// // User's UI Packages
// import 'package:dotted_border/dotted_border.dart';
// import 'package:google_fonts/google_fonts.dart';

// // Firebase
// import 'package:firebase_storage/firebase_storage.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';

// /// Defines the type of analysis to be performed.
// enum AnalysisType { general, squat, bicepCurl, cricketBowl }

// class PoseDetectorApp extends StatelessWidget {
//   const PoseDetectorApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'Pose Detector (Video)',
//       theme: ThemeData(
//         primarySwatch: Colors.lightBlue,
//         visualDensity: VisualDensity.adaptivePlatformDensity,
//         // Set the default font to Quicksand
//         textTheme: GoogleFonts.quicksandTextTheme(Theme.of(context).textTheme),
//       ),
//       home: const upload_homepage(),
//     );
//   }
// }

// // --- NEW Home Page (Based on your Upload_video UI) ---
// class upload_homepage extends StatefulWidget {
//   const upload_homepage({super.key});

//   @override
//   State<upload_homepage> createState() => _HomePageState();
// }

// class _HomePageState extends State<upload_homepage> {
//   // --- From your UI code ---
//   late VideoPlayerController _controller;

//   // --- From my logic ---
//   AnalysisType _selectedType = AnalysisType.general;
//   final ImagePicker _picker = ImagePicker();

//   FirebaseStorage firebaseStorage = FirebaseStorage.instance;

//   FirebaseFirestore firebaseFirestore = FirebaseFirestore.instance;

//   XFile? PickedFile;

//   String _getAnalysisTypeDescription(AnalysisType type) {
//     switch (type) {
//       case AnalysisType.general:
//         return "Tracks all joints, positions, and velocities. Good for general movement.";
//       case AnalysisType.squat:
//         return "Focuses on knee/hip angles, squat depth, and detects knee valgus (caving).";
//       case AnalysisType.bicepCurl:
//         return "Focuses on elbow angle (range of motion) and wrist velocity.";
//       case AnalysisType.cricketBowl:
//         return "Focuses on elbow angle to check for a legal (straight) arm action.";
//     }
//   }

//   @override
//   void initState() {
//     super.initState();
//     // Your background video controller
//     _controller = VideoPlayerController.asset('assets/videos/upload_video.mp4')
//       ..initialize()
//           .then((_) {
//             _controller.setLooping(true);
//             if (mounted) {
//               _controller.play();
//               setState(() {});
//             }
//           })
//           .catchError((error) {
//             print("Error initializing background video: $error");
//             if (mounted) {
//               ScaffoldMessenger.of(context).showSnackBar(
//                 const SnackBar(
//                   content: Text("Error loading background video."),
//                   backgroundColor: Colors.red,
//                 ),
//               );
//             }
//           });
//   }

//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }

//   Future<void> _navigateToAnalysis(XFile? pickedFile) async {
//     if (pickedFile != null && mounted) {
//       _controller.pause();
//       await Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder:
//               (context) => PoseDetectorView(
//                 videoFile: File(pickedFile.path),
//                 analysisType: _selectedType,
//               ),
//         ),
//       );
//       if (mounted && _controller.value.isInitialized) {
//         _controller.play();
//       }
//     }
//   }

//   Future<void> _pickVideoFromGallery() async {
//     final XFile? pickedFile = await _picker.pickVideo(
//       source: ImageSource.gallery,
//     );
//     PickedFile = pickedFile;
//     await _navigateToAnalysis(pickedFile);
//   }

//   Future<void> _recordVideoWithCamera() async {
//     var cameraStatus = await Permission.camera.request();
//     var micStatus = await Permission.microphone.request();

//     if (cameraStatus.isGranted && micStatus.isGranted) {
//       final XFile? pickedFile = await _picker.pickVideo(
//         source: ImageSource.camera,
//       );
//       PickedFile = pickedFile;
//       await _navigateToAnalysis(pickedFile);
//     } else {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text(
//               "Camera and microphone permissions are required to record video.",
//             ),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     }
//   }

//   // This function will contain all your upload logic
//   Future<void> _uploadVideo(XFile videoFile) async {
//     // Use a better file name structure
//     String extension = videoFile.path.split('.').last;
//     String fileName = '${DateTime.now().millisecondsSinceEpoch}.$extension';

//     File file = File(videoFile.path);

//     try {
//       // Show a loading indicator
//       // (e.g., setState(() => _isUploading = true);)

//       TaskSnapshot uploadTask = await firebaseStorage
//           .ref('videos/$fileName')
//           .putFile(file);

//       String downloadUrl = await uploadTask.ref.getDownloadURL();

//       Map<String, dynamic> data = {
//         "videoUrl": downloadUrl,
//         "uploadedAt": FieldValue.serverTimestamp(),
//       };

//       await firebaseFirestore.collection('videos').add(data);

//       // Hide loading indicator and show success
//       // (e.g., setState(() => _isUploading = false);)
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text("Video Uploaded Successfully!"),
//             backgroundColor: Colors.green,
//           ),
//         );
//       }
//     } catch (e) {
//       // Hide loading indicator
//       // (e.g., setState(() => _isUploading = false);)
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text("Error uploading video: $e"),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     }
//   }

//   void _showVideoSourceSheet() {
//     showModalBottomSheet(
//       context: context,
//       backgroundColor: Colors.grey[900],
//       builder: (context) {
//         return SafeArea(
//           child: Wrap(
//             children: <Widget>[
//               ListTile(
//                 leading: const Icon(Icons.photo_library, color: Colors.white),
//                 title: Text(
//                   'Choose from Gallery',
//                   style: GoogleFonts.quicksand(color: Colors.white),
//                 ),
//                 onTap: () async {
//                   Navigator.of(context).pop();
//                   await _pickVideoFromGallery();

//                   if (PickedFile != null) {
//                     setState(() {});

//                     /// UPLOAD VIDEO TO FIREBASE STORAGE
//                     String fileName =
//                         PickedFile!.name +
//                         DateTime.now().millisecondsSinceEpoch.toString();
//                     File file = File(PickedFile!.path);

//                     try {
//                       TaskSnapshot uploadTask = await firebaseStorage
//                           .ref('videos/$fileName')
//                           .putFile(file);

//                       /// GET DOWNLOAD URL
//                       String downloadUrl =
//                           await uploadTask.ref.getDownloadURL();

//                       /// STORE DATA TO FIRESTORE
//                       Map<String, dynamic> data = {
//                         "videoUrl": downloadUrl,
//                         "uploadedAt": FieldValue.serverTimestamp(),
//                       };

//                       await firebaseFirestore.collection('videos').add(data);

//                       PickedFile = null;
//                     } catch (e) {
//                       if (mounted) {
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           SnackBar(
//                             content: Text("Error uploading video: $e"),
//                             backgroundColor: Colors.red,
//                           ),
//                         );
//                       }
//                     }
//                   } else {
//                     if (mounted) {
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         const SnackBar(
//                           content: Text("Please provide valid data"),
//                           backgroundColor: Colors.red,
//                         ),
//                       );
//                     }
//                   }
//                 },
//               ),
//               ListTile(
//                 leading: const Icon(Icons.videocam, color: Colors.white),
//                 title: Text(
//                   'Record with Camera',
//                   style: GoogleFonts.quicksand(color: Colors.white),
//                 ),
//                 onTap: () {
//                   Navigator.of(context).pop();
//                   _recordVideoWithCamera();
//                 },
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     // Get screen size for dynamic layout adjustments
//     final screenSize = MediaQuery.of(context).size;

//     return Scaffold(
//       // Use a dark background
//       backgroundColor: Colors.black,
//       body: SingleChildScrollView(
//         // Allows content to scroll if it overflows
//         child: SizedBox(
//           // Constrain the height to avoid unbounded height errors
//           // Ensure minimum height matches screen height but allow scrolling if needed
//           height: math.max(screenSize.height, 800), // Example minimum height
//           width: screenSize.width,
//           child: Stack(
//             children: [
//               // --- Your Background Video ---
//               SizedBox(
//                 height: screenSize.height, // Cover screen height
//                 width: screenSize.width,
//                 child:
//                     _controller.value.isInitialized
//                         ? FittedBox(
//                           // Use FittedBox for better scaling control
//                           fit: BoxFit.cover, // Cover the entire area
//                           child: SizedBox(
//                             width: _controller.value.size.width,
//                             height: _controller.value.size.height,
//                             child: VideoPlayer(_controller),
//                           ),
//                         )
//                         // Show a placeholder or different background if video fails
//                         : Container(color: Colors.black),
//               ),

//               // --- UI Content with safe area and centering ---
//               SafeArea(
//                 // Ensures content doesn't overlap status bar/notches
//                 child: Padding(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 20.0,
//                   ), // Consistent padding
//                   child: Column(
//                     mainAxisAlignment:
//                         MainAxisAlignment.center, // Center content vertically
//                     children: [
//                       const Spacer(flex: 1), // Push content down a bit
//                       Text(
//                         "Upload Video",
//                         style: GoogleFonts.quicksand(
//                           fontSize: 30,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.white,
//                           shadows: [
//                             Shadow(
//                               blurRadius: 5.0,
//                               color: Colors.black.withOpacity(0.5),
//                             ),
//                           ],
//                         ),
//                       ),
//                       const Spacer(flex: 2), // More space before the box
//                       Center(
//                         child: DottedBorder(
//                           // strokeWidth: 3,
//                           // dashPattern: const [8, 4], // Dash, gap
//                           // padding: const EdgeInsets.all(6),
//                           // color: Colors.white.withOpacity(0.8),
//                           // borderType: BorderType.RRect,
//                           // radius: const Radius.circular(20),
//                           child: Container(
//                             // Added Container for padding inside border
//                             padding: const EdgeInsets.symmetric(
//                               horizontal: 20,
//                               vertical: 30,
//                             ),
//                             decoration: BoxDecoration(
//                               // Add a semi-transparent background
//                               color: Colors.black.withOpacity(
//                                 0.4,
//                               ), // Slightly more opaque
//                               borderRadius: BorderRadius.circular(
//                                 14,
//                               ), // Match border radius
//                             ),
//                             child: Column(
//                               mainAxisSize:
//                                   MainAxisSize.min, // Fit content height
//                               children: [
//                                 Container(
//                                   height: 120, // Smaller circle
//                                   width: 120,
//                                   decoration: const BoxDecoration(
//                                     shape: BoxShape.circle,
//                                     gradient: LinearGradient(
//                                       colors: [
//                                         Color.fromRGBO(38, 1, 243, 0.7),
//                                         Color.fromRGBO(23, 1, 223, 0.7),
//                                         Color.fromRGBO(136, 2, 224, 0.7),
//                                         Color.fromRGBO(231, 3, 220, 0.7),
//                                       ],
//                                       begin: Alignment.topLeft,
//                                       end: Alignment.bottomRight,
//                                     ),
//                                   ),
//                                   child: const Icon(
//                                     Icons
//                                         .cloud_upload_outlined, // More relevant icon
//                                     size: 50,
//                                     color: Colors.white,
//                                   ),
//                                 ),
//                                 const SizedBox(height: 20),
//                                 Text(
//                                   "Select Video File",
//                                   style: GoogleFonts.quicksand(
//                                     fontSize: 22, // Adjusted size
//                                     fontWeight: FontWeight.w700,
//                                     color: Colors.white,
//                                   ),
//                                 ),
//                                 const SizedBox(height: 10),
//                                 Text(
//                                   "Choose a video file to analyze your performance",
//                                   textAlign: TextAlign.center,
//                                   style: GoogleFonts.quicksand(
//                                     fontSize: 14, // Adjusted size
//                                     fontWeight: FontWeight.w600,
//                                     color:
//                                         Colors.white70, // Slightly dimmer text
//                                   ),
//                                 ),
//                                 const SizedBox(height: 25),

//                                 // --- MY LOGIC (Analysis Dropdown) ---
//                                 DropdownButtonFormField<AnalysisType>(
//                                   value: _selectedType,
//                                   items:
//                                       AnalysisType.values.map((type) {
//                                         return DropdownMenuItem(
//                                           value: type,
//                                           child: Text(
//                                             type.toString().split('.').last,
//                                             style: GoogleFonts.quicksand(
//                                               fontWeight: FontWeight.w600,
//                                             ),
//                                           ),
//                                         );
//                                       }).toList(),
//                                   onChanged: (type) {
//                                     if (type != null) {
//                                       setState(() {
//                                         _selectedType = type;
//                                       });
//                                     }
//                                   },
//                                   decoration: InputDecoration(
//                                     labelText: "Analysis Type",
//                                     labelStyle: GoogleFonts.quicksand(
//                                       color: Colors.white70,
//                                     ),
//                                     filled: true,
//                                     fillColor: Colors.white.withOpacity(0.1),
//                                     border: OutlineInputBorder(
//                                       borderRadius: BorderRadius.circular(10),
//                                       borderSide: BorderSide.none,
//                                     ),
//                                     contentPadding: const EdgeInsets.symmetric(
//                                       horizontal: 16,
//                                       vertical: 12,
//                                     ),
//                                   ),
//                                   dropdownColor:
//                                       Colors.grey[900], // Darker dropdown
//                                   style: GoogleFonts.quicksand(
//                                     color: Colors.white,
//                                   ),
//                                   iconEnabledColor: Colors.white70,
//                                 ),
//                                 Padding(
//                                   padding: const EdgeInsets.symmetric(
//                                     vertical: 8.0,
//                                   ),
//                                   child: Text(
//                                     _getAnalysisTypeDescription(_selectedType),
//                                     style: GoogleFonts.quicksand(
//                                       fontSize: 12,
//                                       color: Colors.white70,
//                                     ),
//                                     textAlign: TextAlign.center,
//                                   ),
//                                 ),

//                                 // --------------------------------
//                                 const SizedBox(height: 25),
//                                 Container(
//                                   height: 50,
//                                   width: 180,
//                                   decoration: BoxDecoration(
//                                     borderRadius: BorderRadius.circular(10),
//                                     gradient: const LinearGradient(
//                                       colors: [
//                                         Color.fromRGBO(38, 1, 243, 1),
//                                         Color.fromRGBO(23, 1, 223, 1),
//                                         Color.fromRGBO(136, 2, 224, 1),
//                                         Color.fromRGBO(231, 3, 220, 0.8),
//                                       ],
//                                       begin: Alignment.centerLeft,
//                                       end: Alignment.centerRight,
//                                     ),
//                                     boxShadow: [
//                                       // Add subtle shadow
//                                       BoxShadow(
//                                         color: Colors.black.withOpacity(0.3),
//                                         blurRadius: 5,
//                                         offset: const Offset(0, 3),
//                                       ),
//                                     ],
//                                   ),
//                                   child: ElevatedButton(
//                                     style: ElevatedButton.styleFrom(
//                                       backgroundColor: Colors.transparent,
//                                       shadowColor: Colors.transparent,
//                                       foregroundColor: Colors.white,
//                                       shape: RoundedRectangleBorder(
//                                         borderRadius: BorderRadius.circular(10),
//                                       ),
//                                       padding:
//                                           EdgeInsets
//                                               .zero, // Remove default padding
//                                     ),
//                                     // *** CHANGED ***
//                                     onPressed: _showVideoSourceSheet,
//                                     child: Row(
//                                       mainAxisAlignment:
//                                           MainAxisAlignment.center,
//                                       children: [
//                                         const Icon(
//                                           Icons.ios_share,
//                                           size: 22, // Adjusted size
//                                           color: Colors.white,
//                                         ),
//                                         const SizedBox(width: 10),
//                                         Text(
//                                           "Choose File",
//                                           style: GoogleFonts.quicksand(
//                                             fontSize: 16,
//                                             fontWeight: FontWeight.w800,
//                                             color: Colors.white,
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ),
//                       const Spacer(
//                         flex: 1,
//                       ), // Push content up a bit from bottom
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// // --- Video Analysis Page ---
// /// This view is now only for Video File analysis
// class PoseDetectorView extends StatefulWidget {
//   final File videoFile;
//   final AnalysisType analysisType;

//   const PoseDetectorView({
//     super.key,
//     required this.videoFile,
//     required this.analysisType,
//   });

//   @override
//   State<PoseDetectorView> createState() => _PoseDetectorViewState();
// }

// class _PoseDetectorViewState extends State<PoseDetectorView> {
//   // Video player
//   VideoPlayerController? _videoController;

//   // Pose detection
//   late PoseDetector _poseDetector;
//   final AnalysisService _analysisService = AnalysisService();
//   bool _isBusy = false;
//   CustomPainter? _customPainter;
//   Size _videoSize = Size.zero;
//   Timer? _videoProcessingTimer;
//   Pose? _previousPose;

//   // Analysis Data
//   final List<Map<String, dynamic>> _analysisResults = [];
//   bool _isAnalysisComplete = false;
//   String _message = "Loading video...";

//   @override
//   void initState() {
//     super.initState();
//     _poseDetector = PoseDetector(options: PoseDetectorOptions());
//     _initializeVideo(widget.videoFile);
//   }

//   @override
//   void dispose() {
//     _videoProcessingTimer?.cancel();
//     // Ensure controller is disposed only if initialized
//     if (_videoController != null && _videoController!.value.isInitialized) {
//       _videoController!.removeListener(_videoListener); // Remove listener
//       _videoController!.dispose();
//     }
//     _poseDetector.close();
//     super.dispose();
//   }

//   Future<void> _initializeVideo(File videoFile) async {
//     _videoController = VideoPlayerController.file(videoFile);

//     try {
//       await _videoController!.initialize();
//       // Use mounted check before accessing controller or setting state
//       if (!mounted) return;

//       _videoSize = _videoController!.value.size;
//       _videoController!.setLooping(false); // Play once
//       _videoController!.addListener(
//         _videoListener,
//       ); // Add listener AFTER initialize
//       await _videoController!.play(); // Start playing

//       setState(() {
//         _isAnalysisComplete = false;
//         _message = "Analyzing video...";
//       });
//       _startVideoProcessing();
//     } catch (e) {
//       print("Error initializing video: $e");
//       if (mounted) {
//         setState(() {
//           _message = "Error: Could not load video.";
//         });
//       }
//     }
//   }

//   void _videoListener() {
//     // Check if video finished *and* we are not busy with the last frame
//     // Add null checks and mounted check
//     if (_videoController != null &&
//         _videoController!.value.isInitialized &&
//         _videoController!.value.position >= _videoController!.value.duration &&
//         !_videoController!.value.isPlaying &&
//         !_isAnalysisComplete &&
//         !_isBusy &&
//         mounted) {
//       // Check mounted before setState
//       _videoProcessingTimer?.cancel();
//       _previousPose = null;
//       setState(() {
//         _isAnalysisComplete = true;
//         _message = "Analysis Complete! Click 'View Results'.";
//       });
//     }
//   }

//   void _startVideoProcessing() {
//     _videoProcessingTimer?.cancel();
//     // Process slightly faster for potentially smoother updates, but ensure system can keep up
//     const int frameIntervalMs = 400; // ~2.5 frames per second
//     _videoProcessingTimer = Timer.periodic(
//       const Duration(milliseconds: frameIntervalMs),
//       (timer) {
//         // Check if controller is initialized before accessing value
//         if (!_isBusy &&
//             _videoController != null &&
//             _videoController!.value.isInitialized) {
//           _processVideoFrame(frameIntervalMs / 1000.0);
//         }
//       },
//     );
//   }

//   Future<void> _processVideoFrame(double timeDelta) async {
//     // Add more safety checks
//     if (_isBusy ||
//         !mounted ||
//         _videoController == null ||
//         !_videoController!.value.isInitialized ||
//         _videoController!.value.position >= _videoController!.value.duration) {
//       _videoListener(); // Check completion status again
//       return;
//     }
//     _isBusy = true;

//     final int timeMs = _videoController!.value.position.inMilliseconds;
//     final String tempPath = (await getTemporaryDirectory()).path;
//     // Ensure unique frame path even if processing is fast
//     final String framePath =
//         '$tempPath/frame_${DateTime.now().millisecondsSinceEpoch}.jpg';

//     File? frameFile; // Keep track of the file
//     try {
//       // Extract frame using video_thumb
//       final String? generatedPath = await video_thumb
//           .VideoThumbnail.thumbnailFile(
//         video: widget.videoFile.path,
//         thumbnailPath: tempPath, // Directory to save in
//         // Let library name the file initially if specific naming causes issues
//         // Specify timeMs for the frame extraction time
//         timeMs: timeMs,
//         imageFormat: video_thumb.ImageFormat.JPEG,
//         quality: 90, // Keep quality high for detection
//         // Optional: Reduce size for faster processing, but may lose accuracy
//         // maxWidth: 640,
//         // maxHeight: 480,
//       );

//       if (generatedPath == null || !await File(generatedPath).exists()) {
//         throw Exception("Failed to generate thumbnail file at ${timeMs}ms.");
//       }
//       frameFile = File(generatedPath); // Use the actual path returned

//       final InputImage inputImage = InputImage.fromFilePath(
//         frameFile.path,
//       ); // Use the generated path
//       final List<Pose> poses = await _poseDetector.processImage(inputImage);

//       if (poses.isNotEmpty) {
//         final Pose currentPose =
//             poses.first; // Analyze the first detected person
//         final analysis = _analysisService.analyzeFrame(
//           currentPose,
//           _previousPose,
//           widget.analysisType,
//           timeDelta, // Pass time delta for velocity
//         );
//         _analysisResults.add(analysis);
//         _previousPose =
//             currentPose; // Update for next frame's velocity calculation
//       }

//       // Update the painter only if mounted
//       if (mounted) {
//         setState(() {
//           // Determine video size for painter if not already set, using InputImage metadata if available
//           if (_videoSize == Size.zero && inputImage.metadata?.size != null) {
//             _videoSize = inputImage.metadata!.size;
//           } else if (_videoSize == Size.zero) {
//             _videoSize =
//                 _videoController!.value.size; // Fallback to controller size
//           }
//           _customPainter = PosePainter(
//             poses,
//             _videoSize,
//             CameraLensDirection.back,
//           );
//         });
//       }
//     } catch (e) {
//       print("Error processing frame at ${timeMs}ms: $e");
//     } finally {
//       _isBusy = false;
//       // Clean up the temporary frame file if it exists
//       try {
//         if (frameFile != null && await frameFile.exists()) {
//           await frameFile.delete();
//         }
//       } catch (e) {
//         print("Error deleting temp frame file: $e");
//       }
//     }
//   }

//   void _navigateToResults() {
//     if (_analysisResults.isEmpty) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(const SnackBar(content: Text("No analysis data found!")));
//       return;
//     }

//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder:
//             (context) => ResultPage(
//               analysisData: List<Map<String, dynamic>>.from(_analysisResults),
//               analysisType: widget.analysisType,
//             ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           'Analysis: ${widget.analysisType.toString().split(".").last}',
//         ),
//         backgroundColor: Colors.black, // Match background
//         foregroundColor: Colors.white,
//         elevation: 0,
//       ),
//       backgroundColor: Colors.black, // Match background
//       body: Center(
//         child:
//             _videoController != null && _videoController!.value.isInitialized
//                 ? AspectRatio(
//                   aspectRatio: _videoController!.value.aspectRatio,
//                   child: Stack(
//                     fit: StackFit.expand,
//                     alignment: Alignment.center, // Center the children
//                     children: [
//                       VideoPlayer(_videoController!),
//                       // Make sure painter covers the video
//                       Positioned.fill(
//                         child:
//                             _customPainter != null
//                                 ? CustomPaint(painter: _customPainter)
//                                 : Container(), // Empty container if no painter yet
//                       ),
//                     ],
//                   ),
//                 )
//                 // Show message centered with white text
//                 : Text(
//                   _message,
//                   style: GoogleFonts.quicksand(
//                     fontSize: 18,
//                     color: Colors.white,
//                   ),
//                   textAlign: TextAlign.center,
//                 ),
//       ),
//       floatingActionButtonLocation:
//           FloatingActionButtonLocation.centerFloat, // Center FAB
//       floatingActionButton:
//           _isAnalysisComplete
//               ? FloatingActionButton.extended(
//                 onPressed: _navigateToResults,
//                 icon: const Icon(Icons.analytics_outlined),
//                 label: Text(
//                   "View Results",
//                   style: GoogleFonts.quicksand(fontWeight: FontWeight.bold),
//                 ),
//                 backgroundColor: Colors.deepPurpleAccent, // Use a theme color
//                 foregroundColor: Colors.white, // Ensure text is white
//               )
//               : FloatingActionButton.extended(
//                 onPressed: () {}, // Disable button while processing
//                 backgroundColor: Colors.grey.shade700, // Dimmed color
//                 label: Row(
//                   mainAxisSize: MainAxisSize.min, // Prevent excessive width
//                   children: [
//                     const SizedBox(
//                       width: 16,
//                       height: 16,
//                       child: CircularProgressIndicator(
//                         strokeWidth: 2,
//                         color: Colors.white,
//                       ),
//                     ),
//                     const SizedBox(width: 12),
//                     Text(
//                       _message,
//                       style: GoogleFonts.quicksand(color: Colors.white),
//                     ),
//                   ],
//                 ),
//               ),
//     );
//   }
// }

// // --- Analysis Service Class (Keep as is from previous version) ---
// class AnalysisService {
//   double _calculateAngle(PoseLandmark? p1, PoseLandmark? p2, PoseLandmark? p3) {
//     if (p1 == null || p2 == null || p3 == null) return 0.0;
//     final v1 = (p1.x - p2.x, p1.y - p2.y, p1.z - p2.z);
//     final v2 = (p3.x - p2.x, p3.y - p2.y, p3.z - p2.z);
//     final dotProduct = (v1.$1 * v2.$1) + (v1.$2 * v2.$2) + (v1.$3 * v2.$3);
//     final mag1 = math.sqrt(v1.$1 * v1.$1 + v1.$2 * v1.$2 + v1.$3 * v1.$3);
//     final mag2 = math.sqrt(v2.$1 * v2.$1 + v2.$2 * v2.$2 + v2.$3 * v2.$3);
//     if (mag1 == 0 || mag2 == 0) return 0.0;
//     final cosTheta = math.max(-1.0, math.min(1.0, dotProduct / (mag1 * mag2)));
//     return math.acos(cosTheta) * (180.0 / math.pi);
//   }

//   double _calculateDistance(PoseLandmark? p1, PoseLandmark? p2) {
//     if (p1 == null || p2 == null) return 0.0;
//     final dx = p1.x - p2.x;
//     final dy = p1.y - p2.y;
//     final dz = p1.z - p2.z;
//     return math.sqrt(dx * dx + dy * dy + dz * dz);
//   }

//   double _calculateDistance2D(PoseLandmark? p1, PoseLandmark? p2) {
//     if (p1 == null || p2 == null) return 0.0;
//     final dx = p1.x - p2.x;
//     final dy = p1.y - p2.y;
//     return math.sqrt(dx * dx + dy * dy);
//   }

//   Map<String, dynamic> analyzeFrame(
//     Pose currentPose,
//     Pose? previousPose,
//     AnalysisType type,
//     double timeDelta,
//   ) {
//     final Map<String, dynamic> results = {};
//     if (timeDelta <= 0) timeDelta = 0.016; // Assume ~60fps if delta is 0

//     final landmarks = currentPose.landmarks;
//     final prevLandmarks = previousPose?.landmarks;

//     final leftShoulder = landmarks[PoseLandmarkType.leftShoulder];
//     final rightShoulder = landmarks[PoseLandmarkType.rightShoulder];
//     final leftHip = landmarks[PoseLandmarkType.leftHip];
//     final rightHip = landmarks[PoseLandmarkType.rightHip];
//     final nose = landmarks[PoseLandmarkType.nose];
//     final leftKnee = landmarks[PoseLandmarkType.leftKnee];
//     final rightKnee = landmarks[PoseLandmarkType.rightKnee];

//     double postureScore = 0.0;
//     if (leftShoulder != null &&
//         rightShoulder != null &&
//         leftHip != null &&
//         rightHip != null &&
//         nose != null) {
//       final shoulderWidth = _calculateDistance2D(leftShoulder, rightShoulder);
//       if (shoulderWidth > 0.05) {
//         // Adjusted threshold
//         final midShoulderX = (leftShoulder.x + rightShoulder.x) / 2;
//         final midHipX = (leftHip.x + rightHip.x) / 2;

//         final headAlignmentError = (nose.x - midShoulderX).abs();
//         // Normalize error by shoulder width - larger error relative to width is worse
//         final headScore = math.max(
//           0.0,
//           100 * (1 - (headAlignmentError / (shoulderWidth * 1.5))),
//         ); // Allow some leeway

//         final torsoAlignmentError = (midShoulderX - midHipX).abs();
//         // Normalize error by shoulder width
//         final torsoScore = math.max(
//           0.0,
//           100 * (1 - (torsoAlignmentError / (shoulderWidth * 1.5))),
//         ); // Allow some leeway

//         postureScore = (headScore + torsoScore) / 2;
//       }
//     }
//     results['postureScore'] = postureScore;

//     bool kneeValgusRisk = false;
//     if (leftKnee != null &&
//         rightKnee != null &&
//         leftHip != null &&
//         rightHip != null) {
//       final kneeDistance = (leftKnee.x - rightKnee.x).abs();
//       final hipDistance = (leftHip.x - rightHip.x).abs();
//       if (hipDistance > 0.05) {
//         // Adjusted threshold
//         // Knees significantly narrower than hips (e.g., < 80% of hip width) indicates risk
//         kneeValgusRisk = (kneeDistance < hipDistance * 0.8);
//       }
//     }
//     results['injuryRiskDetected'] = kneeValgusRisk;

//     switch (type) {
//       case AnalysisType.general:
//         results['leftElbowAngle'] = _calculateAngle(
//           leftShoulder,
//           landmarks[PoseLandmarkType.leftElbow],
//           landmarks[PoseLandmarkType.leftWrist],
//         );
//         results['rightElbowAngle'] = _calculateAngle(
//           rightShoulder,
//           landmarks[PoseLandmarkType.rightElbow],
//           landmarks[PoseLandmarkType.rightWrist],
//         );
//         results['leftKneeAngle'] = _calculateAngle(
//           leftHip,
//           leftKnee,
//           landmarks[PoseLandmarkType.leftAnkle],
//         );
//         results['rightKneeAngle'] = _calculateAngle(
//           rightHip,
//           rightKnee,
//           landmarks[PoseLandmarkType.rightAnkle],
//         );

//         if (leftHip != null &&
//             rightHip != null &&
//             nose != null &&
//             landmarks[PoseLandmarkType.leftWrist] != null) {
//           final midHipY = (leftHip.y + rightHip.y) / 2;
//           // Relative position (Y-axis: higher value means lower on screen)
//           results['headPosRelative'] = nose.y - midHipY;
//           results['leftHandPosRelative'] =
//               landmarks[PoseLandmarkType.leftWrist]!.y - midHipY;
//         } else {
//           results['headPosRelative'] = 0.0;
//           results['leftHandPosRelative'] = 0.0;
//         }

//         results['leftWristVelocity'] =
//             _calculateDistance(
//               landmarks[PoseLandmarkType.leftWrist],
//               prevLandmarks?[PoseLandmarkType.leftWrist],
//             ) /
//             timeDelta;
//         results['rightWristVelocity'] =
//             _calculateDistance(
//               landmarks[PoseLandmarkType.rightWrist],
//               prevLandmarks?[PoseLandmarkType.rightWrist],
//             ) /
//             timeDelta;
//         break;

//       case AnalysisType.squat:
//         final leftAnkle = landmarks[PoseLandmarkType.leftAnkle];
//         final rightAnkle = landmarks[PoseLandmarkType.rightAnkle];
//         results['leftKneeAngle'] = _calculateAngle(
//           leftHip,
//           leftKnee,
//           leftAnkle,
//         );
//         results['rightKneeAngle'] = _calculateAngle(
//           rightHip,
//           rightKnee,
//           rightAnkle,
//         ); // Also calculate right knee
//         // Depth check: hip Y > knee Y (higher Y is lower on screen)
//         results['squatDepth'] =
//             ((leftHip?.y ?? 0) > (leftKnee?.y ?? 0)) &&
//             ((rightHip?.y ?? 0) > (rightKnee?.y ?? 0));

//         bool kneeOverToeRisk = false;
//         if (leftKnee != null &&
//             leftAnkle != null &&
//             rightKnee != null &&
//             rightAnkle != null) {
//           // Z-depth risk: Knee Z > Ankle Z (closer to camera) suggests knee is too far forward
//           // Threshold needs tuning based on camera setup
//           const zThreshold = 0.15; // Example threshold
//           kneeOverToeRisk =
//               (leftKnee.z > leftAnkle.z + zThreshold) ||
//               (rightKnee.z > rightAnkle.z + zThreshold);
//         }
//         results['injuryRiskDetected'] = kneeValgusRisk || kneeOverToeRisk;
//         break;

//       case AnalysisType.bicepCurl:
//         final leftWrist = landmarks[PoseLandmarkType.leftWrist];
//         final leftElbow = landmarks[PoseLandmarkType.leftElbow];
//         // Could also calculate right side if needed
//         results['leftElbowAngle'] = _calculateAngle(
//           leftShoulder,
//           leftElbow,
//           leftWrist,
//         );
//         results['leftWristVelocity'] =
//             _calculateDistance(
//               leftWrist,
//               prevLandmarks?[PoseLandmarkType.leftWrist],
//             ) /
//             timeDelta;
//         // Injury risk from knee valgus isn't relevant here
//         results['injuryRiskDetected'] = false;
//         break;

//       case AnalysisType.cricketBowl:
//         // Assuming right-arm bowler for simplicity
//         final rightElbow = landmarks[PoseLandmarkType.rightElbow];
//         final rightWrist = landmarks[PoseLandmarkType.rightWrist];
//         final elbowAngle = _calculateAngle(
//           rightShoulder,
//           rightElbow,
//           rightWrist,
//         );
//         results['elbowAngle'] = elbowAngle;
//         // Legal threshold for elbow extension in cricket is typically 15 degrees bend (165 straight)
//         final bool isArmStraight = elbowAngle > 165;
//         results['armStraight'] = isArmStraight;
//         // Risk (illegal action) is true if arm bends too much
//         results['injuryRiskDetected'] = !isArmStraight;
//         break;
//     }
//     return results;
//   }
// }

// // --- Dynamic Result Page (Keep as is from previous version) ---
// class ResultPage extends StatelessWidget {
//   final List<Map<String, dynamic>> analysisData;
//   final AnalysisType analysisType;

//   const ResultPage({
//     super.key,
//     required this.analysisData,
//     required this.analysisType,
//   });

//   double _getAverage(String key) {
//     if (analysisData.isEmpty) return 0.0;
//     double sum = 0;
//     int count = 0;
//     for (final frame in analysisData) {
//       if (frame[key] is num) {
//         sum += frame[key];
//         count++;
//       }
//     }
//     return (count == 0) ? 0.0 : (sum / count);
//   }

//   Map<String, double> _getRange(String key) {
//     if (analysisData.isEmpty) return {'min': 0, 'max': 0};
//     double min = double.maxFinite;
//     double max = double.minPositive;
//     for (final frame in analysisData) {
//       if (frame[key] is num) {
//         final val = frame[key] as num;
//         if (val < min) min = val.toDouble();
//         if (val > max) max = val.toDouble();
//       }
//     }
//     // Handle cases where min/max weren't updated (e.g., all values were 0)
//     return {
//       'min': min == double.maxFinite ? 0 : min,
//       'max': max == double.minPositive ? 0 : max,
//     };
//   }

//   double _getPercentageTrue(String key) {
//     if (analysisData.isEmpty) return 0.0;
//     int trueCount = 0;
//     for (final frame in analysisData) {
//       if (frame[key] == true) {
//         trueCount++;
//       }
//     }
//     // Avoid division by zero if analysisData is empty (already handled, but good practice)
//     return analysisData.isEmpty ? 0.0 : (trueCount / analysisData.length) * 100;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text("Results: ${analysisType.toString().split('.').last}"),
//       ),
//       body: ListView(
//         padding: const EdgeInsets.all(16.0),
//         children: [
//           Text(
//             "Analysis Score Card",
//             style: Theme.of(context).textTheme.headlineSmall,
//           ),
//           const SizedBox(height: 16),
//           ..._buildResultWidgets(context),
//           const SizedBox(height: 32),
//           Text("Raw Data", style: Theme.of(context).textTheme.headlineSmall),
//           ExpansionTile(
//             title: const Text("Show Frame-by-Frame Data"),
//             subtitle: Text("${analysisData.length} frames processed"),
//             children:
//                 analysisData.map((frame) {
//                   return Card(
//                     margin: const EdgeInsets.symmetric(
//                       vertical: 4.0,
//                     ), // Add some spacing
//                     child: Padding(
//                       padding: const EdgeInsets.all(8.0),
//                       // Format output nicely
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children:
//                             frame.entries.map((e) {
//                               final valueString =
//                                   e.value is double
//                                       ? (e.value as double).toStringAsFixed(1)
//                                       : e.value.toString();
//                               return Text(
//                                 "${e.key}: $valueString",
//                                 style: GoogleFonts.quicksand(),
//                               ); // Apply font
//                             }).toList(),
//                       ),
//                     ),
//                   );
//                 }).toList(),
//           ),
//         ],
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: () {
//           Navigator.of(context).pushAndRemoveUntil(
//             MaterialPageRoute(builder: (context) => upload_homepage()),
//             (Route<dynamic> route) => true,
//           );
//         },
//         child: Icon(Icons.home_max),
//       ),
//     );
//   }

//   List<Widget> _buildResultWidgets(BuildContext context) {
//     final avgPostureScore = _getAverage('postureScore');
//     final injuryRiskPercent = _getPercentageTrue('injuryRiskDetected');
//     Result_player_model(
//       pose_score: avgPostureScore.toStringAsFixed(1),
//       risk_score: injuryRiskPercent.toStringAsFixed(0),
//     );
//     List<Widget> commonWidgets = [
//       _ResultCard(
//         title: "Average Posture Score",
//         value: "${avgPostureScore.toStringAsFixed(1)} / 100",
//         subtitle: "Based on head and torso alignment.",
//         valueColor:
//             avgPostureScore > 85
//                 ? Colors.green
//                 : (avgPostureScore > 60 ? Colors.orange : Colors.red),
//       ),
//       _ResultCard(
//         title: "Injury Risk",
//         value: "${injuryRiskPercent.toStringAsFixed(0)}% of frames",
//         subtitle: "Percentage of frames with potential risk detected.",
//         valueColor:
//             injuryRiskPercent > 20
//                 ? Colors.red
//                 : (injuryRiskPercent > 5 ? Colors.orange : Colors.green),
//       ),
//       const Divider(height: 32, thickness: 1, indent: 8, endIndent: 8),
//     ];

//     List<Widget> sportSpecificWidgets = [];

//     switch (analysisType) {
//       case AnalysisType.general:
//         Result_player_model(
//           left_elbo_angle: _getAverage('leftElbowAngle').toStringAsFixed(1),
//           right_knee_angle: _getAverage('rightKneeAngle').toStringAsFixed(1),
//           left_wrist_velocity: _getAverage(
//             'leftWristVelocity',
//           ).toStringAsFixed(2),
//         );
//         sportSpecificWidgets = [
//           _ResultCard(
//             title: "Avg. Left Elbow Angle",
//             value: "${_getAverage('leftElbowAngle').toStringAsFixed(1)}°",
//           ),
//           _ResultCard(
//             title: "Avg. Right Knee Angle",
//             value: "${_getAverage('rightKneeAngle').toStringAsFixed(1)}°",
//           ),
//           _ResultCard(
//             title: "Avg. Left Wrist Velocity",
//             value:
//                 "${_getAverage('leftWristVelocity').toStringAsFixed(2)} units/sec",
//           ),
//         ];
//         break;
//       case AnalysisType.squat:
//         final range = _getRange('leftKneeAngle');
//         Result_player_model(
//           min_knee_angle: range['min']?.toStringAsFixed(1),
//           max_knee_angle: range['max']?.toStringAsFixed(1),
//           depth_achieved: _getPercentageTrue('squatDepth').toStringAsFixed(0),
//         );
//         // Use left or average both knees
//         sportSpecificWidgets = [
//           _ResultCard(
//             title: "Min Knee Angle (Depth)",
//             value: "${range['min']?.toStringAsFixed(1)}°",
//           ),
//           _ResultCard(
//             title: "Max Knee Angle (Stand)",
//             value: "${range['max']?.toStringAsFixed(1)}°",
//           ),
//           _ResultCard(
//             title: "Depth Achieved",
//             value:
//                 "${_getPercentageTrue('squatDepth').toStringAsFixed(0)}% of time",
//             subtitle: "Percentage of time hips were below knees.",
//           ),
//         ];
//         break;
//       case AnalysisType.bicepCurl:
//         final range = _getRange('leftElbowAngle');
//         Result_player_model(
//           min_elbo_angle: range['min']?.toStringAsFixed(1),
//           max_elbo_angle: range['max']?.toStringAsFixed(1),
//         );

//         sportSpecificWidgets = [
//           _ResultCard(
//             title: "Min Elbow Angle (Flexed)",
//             value: "${range['min']?.toStringAsFixed(1)}°",
//           ),
//           _ResultCard(
//             title: "Max Elbow Angle (Extended)",
//             value: "${range['max']?.toStringAsFixed(1)}°",
//           ),
//           _ResultCard(
//             title: "Peak Wrist Velocity",
//             value:
//                 "${_getRange('leftWristVelocity')['max']?.toStringAsFixed(2)} units/sec",
//           ),
//         ];
//         break;
//       case AnalysisType.cricketBowl:
//         final avgElbowAngle = _getAverage('elbowAngle');
//         Result_player_model(
//           elbow_angle: avgElbowAngle.toStringAsFixed(1),
//           arm_straightness: _getPercentageTrue(
//             'armStraight',
//           ).toStringAsFixed(0),
//         );
//         sportSpecificWidgets = [
//           _ResultCard(
//             title: "Avg. Elbow Angle",
//             value: "${avgElbowAngle.toStringAsFixed(1)}°",
//           ),
//           _ResultCard(
//             title: "Arm Straightness",
//             value:
//                 "${_getPercentageTrue('armStraight').toStringAsFixed(0)}% of time",
//             subtitle:
//                 "Percentage of time arm was considered 'straight' (>165°).",
//             // Color based on average angle might be misleading if it fluctuates
//             valueColor:
//                 _getPercentageTrue('armStraight') > 80
//                     ? Colors.green
//                     : Colors.red,
//           ),
//         ];
//         break;
//     }
//     return commonWidgets + sportSpecificWidgets;
//   }
// }

// /// A simple helper widget for the result page
// class _ResultCard extends StatelessWidget {
//   final String title;
//   final String value;
//   final String? subtitle;
//   final Color? valueColor;

//   const _ResultCard({
//     required this.title,
//     required this.value,
//     this.subtitle,
//     this.valueColor,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       elevation: 2,
//       margin: const EdgeInsets.symmetric(vertical: 6.0), // Add margin
//       child: ListTile(
//         title: Text(
//           title,
//           style: GoogleFonts.quicksand(fontWeight: FontWeight.w600),
//         ),
//         trailing: Text(
//           value,
//           style: GoogleFonts.quicksand(
//             fontSize: Theme.of(context).textTheme.titleLarge?.fontSize,
//             color: valueColor ?? Theme.of(context).colorScheme.primary,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         subtitle:
//             subtitle != null
//                 ? Text(subtitle!, style: GoogleFonts.quicksand())
//                 : null,
//       ),
//     );
//   }
// }

// // --- Custom Painter ---
// class PosePainter extends CustomPainter {
//   final List<Pose> poses;
//   final Size absoluteImageSize;
//   final CameraLensDirection lensDirection;

//   PosePainter(this.poses, this.absoluteImageSize, this.lensDirection);

//   @override
//   void paint(Canvas canvas, Size size) {
//     final paint =
//         Paint()
//           ..style = PaintingStyle.stroke
//           ..strokeWidth = 4.0
//           ..color = Colors.green;
//     final leftPaint =
//         Paint()
//           ..style = PaintingStyle.stroke
//           ..strokeWidth = 3.0
//           ..color = Colors.yellow;
//     final rightPaint =
//         Paint()
//           ..style = PaintingStyle.stroke
//           ..strokeWidth = 3.0
//           ..color = Colors.blueAccent;

//     for (final pose in poses) {
//       Offset getOffset(PoseLandmark joint) {
//         // Check for invalid size
//         if (absoluteImageSize.width <= 0 ||
//             absoluteImageSize.height <= 0 ||
//             size.width <= 0 ||
//             size.height <= 0) {
//           return Offset.zero;
//         }
//         final double scaleX = size.width / absoluteImageSize.width;
//         final double scaleY = size.height / absoluteImageSize.height;
//         // Use 'contain' scaling to fit the whole image within the widget bounds
//         final double scale = math.min(scaleX, scaleY);

//         // Calculate offsets to center the scaled image
//         final double offsetX =
//             (size.width - absoluteImageSize.width * scale) / 2;
//         final double offsetY =
//             (size.height - absoluteImageSize.height * scale) / 2;

//         double x = joint.x * scale + offsetX;
//         // Mirror horizontally if it's the front camera
//         if (lensDirection == CameraLensDirection.front) {
//           x = size.width - x;
//         }
//         double y = joint.y * scale + offsetY;

//         // Clamp coordinates to be within the canvas bounds
//         x = x.clamp(0, size.width);
//         y = y.clamp(0, size.height);

//         return Offset(x, y);
//       }

//       void drawLine(
//         PoseLandmarkType type1,
//         PoseLandmarkType type2,
//         Paint paintType,
//       ) {
//         final PoseLandmark? joint1 = pose.landmarks[type1];
//         final PoseLandmark? joint2 = pose.landmarks[type2];
//         if (joint1 != null && joint2 != null) {
//           canvas.drawLine(getOffset(joint1), getOffset(joint2), paintType);
//         }
//       }

//       // Draw dots for all available landmarks
//       pose.landmarks.forEach((_, landmark) {
//         // Optionally draw only if landmark is likely visible
//         if (landmark.likelihood > 0.3) {
//           // Adjust threshold as needed
//           canvas.drawCircle(
//             getOffset(landmark),
//             3,
//             paint,
//           ); // Slightly larger dots
//         }
//       });

//       // Draw skeleton lines
//       drawLine(
//         PoseLandmarkType.leftShoulder,
//         PoseLandmarkType.rightShoulder,
//         paint,
//       );
//       drawLine(PoseLandmarkType.leftHip, PoseLandmarkType.rightHip, paint);
//       drawLine(PoseLandmarkType.leftShoulder, PoseLandmarkType.leftHip, paint);
//       drawLine(
//         PoseLandmarkType.rightShoulder,
//         PoseLandmarkType.rightHip,
//         paint,
//       );
//       drawLine(
//         PoseLandmarkType.leftShoulder,
//         PoseLandmarkType.leftElbow,
//         leftPaint,
//       );
//       drawLine(
//         PoseLandmarkType.leftElbow,
//         PoseLandmarkType.leftWrist,
//         leftPaint,
//       );
//       drawLine(
//         PoseLandmarkType.rightShoulder,
//         PoseLandmarkType.rightElbow,
//         rightPaint,
//       );
//       drawLine(
//         PoseLandmarkType.rightElbow,
//         PoseLandmarkType.rightWrist,
//         rightPaint,
//       );
//       drawLine(PoseLandmarkType.leftHip, PoseLandmarkType.leftKnee, leftPaint);
//       drawLine(
//         PoseLandmarkType.leftKnee,
//         PoseLandmarkType.leftAnkle,
//         leftPaint,
//       );
//       drawLine(
//         PoseLandmarkType.rightHip,
//         PoseLandmarkType.rightKnee,
//         rightPaint,
//       );
//       drawLine(
//         PoseLandmarkType.rightKnee,
//         PoseLandmarkType.rightAnkle,
//         rightPaint,
//       );

//       // Optional: Draw lines for feet
//       drawLine(
//         PoseLandmarkType.leftAnkle,
//         PoseLandmarkType.leftFootIndex,
//         leftPaint,
//       );
//       drawLine(
//         PoseLandmarkType.rightAnkle,
//         PoseLandmarkType.rightFootIndex,
//         rightPaint,
//       );
//       drawLine(
//         PoseLandmarkType.leftHeel,
//         PoseLandmarkType.leftFootIndex,
//         leftPaint,
//       );
//       drawLine(
//         PoseLandmarkType.rightHeel,
//         PoseLandmarkType.rightFootIndex,
//         rightPaint,
//       );

//       // Optional: Draw lines for hands/fingers
//       // drawLine(PoseLandmarkType.leftWrist, PoseLandmarkType.leftIndex, leftPaint);
//       // drawLine(PoseLandmarkType.rightWrist, PoseLandmarkType.rightIndex, rightPaint);
//     }
//   }

//   @override
//   bool shouldRepaint(covariant PosePainter oldDelegate) {
//     // Repaint if poses, image size, or lens direction change
//     return oldDelegate.poses != poses ||
//         oldDelegate.absoluteImageSize != absoluteImageSize ||
//         oldDelegate.lensDirection != lensDirection;
//   }
// }





































// import 'dart:async';
// import 'dart:io';
// import 'dart:math' as math;
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';

// // ML & Analysis
// import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
// import 'package:permission_handler/permission_handler.dart';

// // Video File Packages
// import 'package:image_picker/image_picker.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:teatapp/Model/Result_player.dart';
// import 'package:teatapp/view/Athelete/result.dart';
// import 'package:video_player/video_player.dart';
// // FIX: Import with a prefix to avoid conflict
// import 'package:video_thumbnail/video_thumbnail.dart' as video_thumb;

// // Live Camera (for CameraLensDirection enum)
// import 'package:camera/camera.dart';

// // --- User's UI Packages ---
// import 'package:dotted_border/dotted_border.dart';
// import 'package:google_fonts/google_fonts.dart';

// /// Defines the type of analysis to be performed.
// enum AnalysisType { general, squat, bicepCurl, cricketBowl }

// class PoseDetectorApp extends StatelessWidget {
//   const PoseDetectorApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'Pose Detector (Video)',
//       theme: ThemeData(
//         primarySwatch: Colors.lightBlue,
//         visualDensity: VisualDensity.adaptivePlatformDensity,
//         // Set the default font to Quicksand
//         textTheme: GoogleFonts.quicksandTextTheme(Theme.of(context).textTheme),
//       ),
//       home: const upload_homepage(),
//     );
//   }
// }

// // --- NEW Home Page (Based on your Upload_video UI) ---
// class upload_homepage extends StatefulWidget {
//   const upload_homepage({super.key});

//   @override
//   State<upload_homepage> createState() => _HomePageState();
// }

// class _HomePageState extends State<upload_homepage> {
//   // --- From your UI code ---
//   late VideoPlayerController _controller;

//   // --- From my logic ---
//   AnalysisType _selectedType = AnalysisType.general;
//   final ImagePicker _picker = ImagePicker();

//   String _getAnalysisTypeDescription(AnalysisType type) {
//     switch (type) {
//       case AnalysisType.general:
//         return "Tracks all joints, positions, and velocities. Good for general movement.";
//       case AnalysisType.squat:
//         return "Focuses on knee/hip angles, squat depth, and detects knee valgus (caving).";
//       case AnalysisType.bicepCurl:
//         return "Focuses on elbow angle (range of motion) and wrist velocity.";
//       case AnalysisType.cricketBowl:
//         return "Focuses on elbow angle to check for a legal (straight) arm action.";
//     }
//   }

//   @override
//   void initState() {
//     super.initState();
//     // Your background video controller
//     // IMPORTANT: Make sure 'assets/videos/upload_video.mp4' exists and is declared in pubspec.yaml
//     _controller = VideoPlayerController.asset('assets/videos/upload_video.mp4')
//       ..initialize()
//           .then((_) {
//             _controller.setLooping(true);
//             // Check if mounted before playing to avoid errors if disposed quickly
//             if (mounted) {
//               _controller.play();
//               setState(() {}); // Update state after initialization
//             }
//           })
//           .catchError((error) {
//             print("Error initializing background video: $error");
//             // Handle error, maybe show a static background or message
//             if (mounted) {
//               ScaffoldMessenger.of(context).showSnackBar(
//                 const SnackBar(
//                   content: Text("Error loading background video."),
//                   backgroundColor: Colors.red,
//                 ),
//               );
//             }
//           });
//   }

//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }

//   // --- This function now handles picking the video AND navigating ---
//   Future<void> _pickVideo() async {
//     final XFile? pickedFile = await _picker.pickVideo(
//       source: ImageSource.gallery,
//     );
//     if (pickedFile != null && mounted) {
//       // Pause the background video when navigating away
//       _controller.pause();

//       // Navigate to the analysis page
//       await Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder:
//               (context) => PoseDetectorView(
//                 videoFile: File(pickedFile.path),
//                 analysisType: _selectedType,
//               ),
//         ),
//       );

//       // When returning from analysis, resume the background video if it was playing
//       // Check if controller is still valid and initialized
//       if (mounted && _controller.value.isInitialized) {
//         _controller.play();
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     // Get screen size for dynamic layout adjustments
//     final screenSize = MediaQuery.of(context).size;

//     return Scaffold(
//       // Use a dark background
//       backgroundColor: Colors.black,
//       body: SingleChildScrollView(
//         // Allows content to scroll if it overflows
//         child: SizedBox(
//           // Constrain the height to avoid unbounded height errors
//           // Ensure minimum height matches screen height but allow scrolling if needed
//           height: math.max(screenSize.height, 800), // Example minimum height
//           width: screenSize.width,
//           child: Stack(
//             children: [
//               // --- Your Background Video ---
//               SizedBox(
//                 height: screenSize.height, // Cover screen height
//                 width: screenSize.width,
//                 child:
//                     _controller.value.isInitialized
//                         ? FittedBox(
//                           // Use FittedBox for better scaling control
//                           fit: BoxFit.cover, // Cover the entire area
//                           child: SizedBox(
//                             width: _controller.value.size.width,
//                             height: _controller.value.size.height,
//                             child: VideoPlayer(_controller),
//                           ),
//                         )
//                         // Show a placeholder or different background if video fails
//                         : Container(color: Colors.black),
//               ),

//               // --- UI Content with safe area and centering ---
//               SafeArea(
//                 // Ensures content doesn't overlap status bar/notches
//                 child: Padding(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 20.0,
//                   ), // Consistent padding
//                   child: Column(
//                     mainAxisAlignment:
//                         MainAxisAlignment.center, // Center content vertically
//                     children: [
//                       const Spacer(flex: 1), // Push content down a bit
//                       Text(
//                         "Upload Video",
//                         style: GoogleFonts.quicksand(
//                           fontSize: 30,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.white,
//                           shadows: [
//                             Shadow(
//                               blurRadius: 5.0,
//                               color: Colors.black.withOpacity(0.5),
//                             ),
//                           ],
//                         ),
//                       ),
//                       const Spacer(flex: 2), // More space before the box
//                       Center(
//                         child: DottedBorder(
//                           // strokeWidth: 3,
//                           // dashPattern: const [8, 4], // Dash, gap
//                           // padding: const EdgeInsets.all(6),
//                           // color: Colors.white.withOpacity(0.8),
//                           // borderType: BorderType.RRect,
//                           // radius: const Radius.circular(20),
//                           child: Container(
//                             // Added Container for padding inside border
//                             padding: const EdgeInsets.symmetric(
//                               horizontal: 20,
//                               vertical: 30,
//                             ),
//                             decoration: BoxDecoration(
//                               // Add a semi-transparent background
//                               color: Colors.black.withOpacity(
//                                 0.4,
//                               ), // Slightly more opaque
//                               borderRadius: BorderRadius.circular(
//                                 14,
//                               ), // Match border radius
//                             ),
//                             child: Column(
//                               mainAxisSize:
//                                   MainAxisSize.min, // Fit content height
//                               children: [
//                                 Container(
//                                   height: 120, // Smaller circle
//                                   width: 120,
//                                   decoration: const BoxDecoration(
//                                     shape: BoxShape.circle,
//                                     gradient: LinearGradient(
//                                       colors: [
//                                         Color.fromRGBO(38, 1, 243, 0.7),
//                                         Color.fromRGBO(23, 1, 223, 0.7),
//                                         Color.fromRGBO(136, 2, 224, 0.7),
//                                         Color.fromRGBO(231, 3, 220, 0.7),
//                                       ],
//                                       begin: Alignment.topLeft,
//                                       end: Alignment.bottomRight,
//                                     ),
//                                   ),
//                                   child: const Icon(
//                                     Icons
//                                         .cloud_upload_outlined, // More relevant icon
//                                     size: 50,
//                                     color: Colors.white,
//                                   ),
//                                 ),
//                                 const SizedBox(height: 20),
//                                 Text(
//                                   "Select Video File",
//                                   style: GoogleFonts.quicksand(
//                                     fontSize: 22, // Adjusted size
//                                     fontWeight: FontWeight.w700,
//                                     color: Colors.white,
//                                   ),
//                                 ),
//                                 const SizedBox(height: 10),
//                                 Text(
//                                   "Choose a video file to analyze your performance",
//                                   textAlign: TextAlign.center,
//                                   style: GoogleFonts.quicksand(
//                                     fontSize: 14, // Adjusted size
//                                     fontWeight: FontWeight.w600,
//                                     color:
//                                         Colors.white70, // Slightly dimmer text
//                                   ),
//                                 ),
//                                 const SizedBox(height: 25),

//                                 // --- MY LOGIC (Analysis Dropdown) ---
//                                 DropdownButtonFormField<AnalysisType>(
//                                   value: _selectedType,
//                                   items:
//                                       AnalysisType.values.map((type) {
//                                         return DropdownMenuItem(
//                                           value: type,
//                                           child: Text(
//                                             type.toString().split('.').last,
//                                             style: GoogleFonts.quicksand(
//                                               fontWeight: FontWeight.w600,
//                                             ),
//                                           ),
//                                         );
//                                       }).toList(),
//                                   onChanged: (type) {
//                                     if (type != null) {
//                                       setState(() {
//                                         _selectedType = type;
//                                       });
//                                     }
//                                   },
//                                   decoration: InputDecoration(
//                                     labelText: "Analysis Type",
//                                     labelStyle: GoogleFonts.quicksand(
//                                       color: Colors.white70,
//                                     ),
//                                     filled: true,
//                                     fillColor: Colors.white.withOpacity(0.1),
//                                     border: OutlineInputBorder(
//                                       borderRadius: BorderRadius.circular(10),
//                                       borderSide: BorderSide.none,
//                                     ),
//                                     contentPadding: const EdgeInsets.symmetric(
//                                       horizontal: 16,
//                                       vertical: 12,
//                                     ),
//                                   ),
//                                   dropdownColor:
//                                       Colors.grey[900], // Darker dropdown
//                                   style: GoogleFonts.quicksand(
//                                     color: Colors.white,
//                                   ),
//                                   iconEnabledColor: Colors.white70,
//                                 ),
//                                 Padding(
//                                   padding: const EdgeInsets.symmetric(
//                                     vertical: 8.0,
//                                   ),
//                                   child: Text(
//                                     _getAnalysisTypeDescription(_selectedType),
//                                     style: GoogleFonts.quicksand(
//                                       fontSize: 12,
//                                       color: Colors.white70,
//                                     ),
//                                     textAlign: TextAlign.center,
//                                   ),
//                                 ),

//                                 // --------------------------------
//                                 const SizedBox(height: 25),
//                                 Container(
//                                   height: 50,
//                                   width: 180,
//                                   decoration: BoxDecoration(
//                                     borderRadius: BorderRadius.circular(10),
//                                     gradient: const LinearGradient(
//                                       colors: [
//                                         Color.fromRGBO(38, 1, 243, 1),
//                                         Color.fromRGBO(23, 1, 223, 1),
//                                         Color.fromRGBO(136, 2, 224, 1),
//                                         Color.fromRGBO(231, 3, 220, 0.8),
//                                       ],
//                                       begin: Alignment.centerLeft,
//                                       end: Alignment.centerRight,
//                                     ),
//                                     boxShadow: [
//                                       // Add subtle shadow
//                                       BoxShadow(
//                                         color: Colors.black.withOpacity(0.3),
//                                         blurRadius: 5,
//                                         offset: const Offset(0, 3),
//                                       ),
//                                     ],
//                                   ),
//                                   child: ElevatedButton(
//                                     style: ElevatedButton.styleFrom(
//                                       backgroundColor: Colors.transparent,
//                                       shadowColor: Colors.transparent,
//                                       foregroundColor: Colors.white,
//                                       shape: RoundedRectangleBorder(
//                                         borderRadius: BorderRadius.circular(10),
//                                       ),
//                                       padding:
//                                           EdgeInsets
//                                               .zero, // Remove default padding
//                                     ),
//                                     onPressed: _pickVideo,
//                                     child: Row(
//                                       mainAxisAlignment:
//                                           MainAxisAlignment.center,
//                                       children: [
//                                         const Icon(
//                                           Icons.ios_share,
//                                           size: 22, // Adjusted size
//                                           color: Colors.white,
//                                         ),
//                                         const SizedBox(width: 10),
//                                         Text(
//                                           "Choose File",
//                                           style: GoogleFonts.quicksand(
//                                             fontSize: 16,
//                                             fontWeight: FontWeight.w800,
//                                             color: Colors.white,
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ),
//                       const Spacer(
//                         flex: 1,
//                       ), // Push content up a bit from bottom
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// // --- Video Analysis Page ---
// /// This view is now only for Video File analysis
// class PoseDetectorView extends StatefulWidget {
//   final File videoFile;
//   final AnalysisType analysisType;

//   const PoseDetectorView({
//     super.key,
//     required this.videoFile,
//     required this.analysisType,
//   });

//   @override
//   State<PoseDetectorView> createState() => _PoseDetectorViewState();
// }

// class _PoseDetectorViewState extends State<PoseDetectorView> {
//   // Video player
//   VideoPlayerController? _videoController;

//   // Pose detection
//   late PoseDetector _poseDetector;
//   final AnalysisService _analysisService = AnalysisService();
//   bool _isBusy = false;
//   CustomPainter? _customPainter;
//   Size _videoSize = Size.zero;
//   Timer? _videoProcessingTimer;
//   Pose? _previousPose;

//   // Analysis Data
//   final List<Map<String, dynamic>> _analysisResults = [];
//   bool _isAnalysisComplete = false;
//   String _message = "Loading video...";

//   @override
//   void initState() {
//     super.initState();
//     _poseDetector = PoseDetector(options: PoseDetectorOptions());
//     _initializeVideo(widget.videoFile);
//   }

//   @override
//   void dispose() {
//     _videoProcessingTimer?.cancel();
//     // Ensure controller is disposed only if initialized
//     if (_videoController != null && _videoController!.value.isInitialized) {
//       _videoController!.removeListener(_videoListener); // Remove listener
//       _videoController!.dispose();
//     }
//     _poseDetector.close();
//     super.dispose();
//   }

//   Future<void> _initializeVideo(File videoFile) async {
//     _videoController = VideoPlayerController.file(videoFile);

//     try {
//       await _videoController!.initialize();
//       // Use mounted check before accessing controller or setting state
//       if (!mounted) return;

//       _videoSize = _videoController!.value.size;
//       _videoController!.setLooping(false); // Play once
//       _videoController!.addListener(
//         _videoListener,
//       ); // Add listener AFTER initialize
//       await _videoController!.play(); // Start playing

//       setState(() {
//         _isAnalysisComplete = false;
//         _message = "Analyzing video...";
//       });
//       _startVideoProcessing();
//     } catch (e) {
//       print("Error initializing video: $e");
//       if (mounted) {
//         setState(() {
//           _message = "Error: Could not load video.";
//         });
//       }
//     }
//   }

//   void _videoListener() {
//     // Check if video finished *and* we are not busy with the last frame
//     // Add null checks and mounted check
//     if (_videoController != null &&
//         _videoController!.value.isInitialized &&
//         _videoController!.value.position >= _videoController!.value.duration &&
//         !_videoController!.value.isPlaying &&
//         !_isAnalysisComplete &&
//         !_isBusy &&
//         mounted) {
//       // Check mounted before setState
//       _videoProcessingTimer?.cancel();
//       _previousPose = null;
//       setState(() {
//         _isAnalysisComplete = true;
//         _message = "Analysis Complete! Click 'View Results'.";
//       });
//     }
//   }

//   void _startVideoProcessing() {
//     _videoProcessingTimer?.cancel();
//     // Process slightly faster for potentially smoother updates, but ensure system can keep up
//     const int frameIntervalMs = 400; // ~2.5 frames per second
//     _videoProcessingTimer = Timer.periodic(
//       const Duration(milliseconds: frameIntervalMs),
//       (timer) {
//         // Check if controller is initialized before accessing value
//         if (!_isBusy &&
//             _videoController != null &&
//             _videoController!.value.isInitialized) {
//           _processVideoFrame(frameIntervalMs / 1000.0);
//         }
//       },
//     );
//   }

//   Future<void> _processVideoFrame(double timeDelta) async {
//     // Add more safety checks
//     if (_isBusy ||
//         !mounted ||
//         _videoController == null ||
//         !_videoController!.value.isInitialized ||
//         _videoController!.value.position >= _videoController!.value.duration) {
//       _videoListener(); // Check completion status again
//       return;
//     }
//     _isBusy = true;

//     final int timeMs = _videoController!.value.position.inMilliseconds;
//     final String tempPath = (await getTemporaryDirectory()).path;
//     // Ensure unique frame path even if processing is fast
//     final String framePath =
//         '$tempPath/frame_${DateTime.now().millisecondsSinceEpoch}.jpg';

//     File? frameFile; // Keep track of the file
//     try {
//       // Extract frame using video_thumb
//       final String? generatedPath = await video_thumb
//           .VideoThumbnail.thumbnailFile(
//         video: widget.videoFile.path,
//         thumbnailPath: tempPath, // Directory to save in
//         // Let library name the file initially if specific naming causes issues
//         // Specify timeMs for the frame extraction time
//         timeMs: timeMs,
//         imageFormat: video_thumb.ImageFormat.JPEG,
//         quality: 90, // Keep quality high for detection
//         // Optional: Reduce size for faster processing, but may lose accuracy
//         // maxWidth: 640,
//         // maxHeight: 480,
//       );

//       if (generatedPath == null || !await File(generatedPath).exists()) {
//         throw Exception("Failed to generate thumbnail file at ${timeMs}ms.");
//       }
//       frameFile = File(generatedPath); // Use the actual path returned

//       final InputImage inputImage = InputImage.fromFilePath(
//         frameFile.path,
//       ); // Use the generated path
//       final List<Pose> poses = await _poseDetector.processImage(inputImage);

//       if (poses.isNotEmpty) {
//         final Pose currentPose =
//             poses.first; // Analyze the first detected person
//         final analysis = _analysisService.analyzeFrame(
//           currentPose,
//           _previousPose,
//           widget.analysisType,
//           timeDelta, // Pass time delta for velocity
//         );
//         _analysisResults.add(analysis);
//         _previousPose =
//             currentPose; // Update for next frame's velocity calculation
//       }

//       // Update the painter only if mounted
//       if (mounted) {
//         setState(() {
//           // Determine video size for painter if not already set, using InputImage metadata if available
//           if (_videoSize == Size.zero && inputImage.metadata?.size != null) {
//             _videoSize = inputImage.metadata!.size;
//           } else if (_videoSize == Size.zero) {
//             _videoSize =
//                 _videoController!.value.size; // Fallback to controller size
//           }
//           _customPainter = PosePainter(
//             poses,
//             _videoSize,
//             CameraLensDirection.back,
//           );
//         });
//       }
//     } catch (e) {
//       print("Error processing frame at ${timeMs}ms: $e");
//     } finally {
//       _isBusy = false;
//       // Clean up the temporary frame file if it exists
//       try {
//         if (frameFile != null && await frameFile.exists()) {
//           await frameFile.delete();
//         }
//       } catch (e) {
//         print("Error deleting temp frame file: $e");
//       }
//     }
//   }

//   void _navigateToResults() {
//     if (_analysisResults.isEmpty) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(const SnackBar(content: Text("No analysis data found!")));
//       return;
//     }

//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder:
//             (context) => ResultPage(
//               analysisData: List<Map<String, dynamic>>.from(_analysisResults),
//               analysisType: widget.analysisType,
//             ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           'Analysis: ${widget.analysisType.toString().split(".").last}',
//         ),
//         backgroundColor: Colors.black, // Match background
//         foregroundColor: Colors.white,
//         elevation: 0,
//       ),
//       backgroundColor: Colors.black, // Match background
//       body: Center(
//         child:
//             _videoController != null && _videoController!.value.isInitialized
//                 ? AspectRatio(
//                   aspectRatio: _videoController!.value.aspectRatio,
//                   child: Stack(
//                     fit: StackFit.expand,
//                     alignment: Alignment.center, // Center the children
//                     children: [
//                       VideoPlayer(_videoController!),
//                       // Make sure painter covers the video
//                       Positioned.fill(
//                         child:
//                             _customPainter != null
//                                 ? CustomPaint(painter: _customPainter)
//                                 : Container(), // Empty container if no painter yet
//                       ),
//                     ],
//                   ),
//                 )
//                 // Show message centered with white text
//                 : Text(
//                   _message,
//                   style: GoogleFonts.quicksand(
//                     fontSize: 18,
//                     color: Colors.white,
//                   ),
//                   textAlign: TextAlign.center,
//                 ),
//       ),
//       floatingActionButtonLocation:
//           FloatingActionButtonLocation.centerFloat, // Center FAB
//       floatingActionButton:
//           _isAnalysisComplete
//               ? FloatingActionButton.extended(
//                 onPressed: _navigateToResults,
//                 icon: const Icon(Icons.analytics_outlined),
//                 label: Text(
//                   "View Results",
//                   style: GoogleFonts.quicksand(fontWeight: FontWeight.bold),
//                 ),
//                 backgroundColor: Colors.deepPurpleAccent, // Use a theme color
//                 foregroundColor: Colors.white, // Ensure text is white
//               )
//               : FloatingActionButton.extended(
//                 onPressed: () {}, // Disable button while processing
//                 backgroundColor: Colors.grey.shade700, // Dimmed color
//                 label: Row(
//                   mainAxisSize: MainAxisSize.min, // Prevent excessive width
//                   children: [
//                     const SizedBox(
//                       width: 16,
//                       height: 16,
//                       child: CircularProgressIndicator(
//                         strokeWidth: 2,
//                         color: Colors.white,
//                       ),
//                     ),
//                     const SizedBox(width: 12),
//                     Text(
//                       _message,
//                       style: GoogleFonts.quicksand(color: Colors.white),
//                     ),
//                   ],
//                 ),
//               ),
//     );
//   }
// }

// // --- Analysis Service Class (Keep as is from previous version) ---
// class AnalysisService {
//   double _calculateAngle(PoseLandmark? p1, PoseLandmark? p2, PoseLandmark? p3) {
//     if (p1 == null || p2 == null || p3 == null) return 0.0;
//     final v1 = (p1.x - p2.x, p1.y - p2.y, p1.z - p2.z);
//     final v2 = (p3.x - p2.x, p3.y - p2.y, p3.z - p2.z);
//     final dotProduct = (v1.$1 * v2.$1) + (v1.$2 * v2.$2) + (v1.$3 * v2.$3);
//     final mag1 = math.sqrt(v1.$1 * v1.$1 + v1.$2 * v1.$2 + v1.$3 * v1.$3);
//     final mag2 = math.sqrt(v2.$1 * v2.$1 + v2.$2 * v2.$2 + v2.$3 * v2.$3);
//     if (mag1 == 0 || mag2 == 0) return 0.0;
//     final cosTheta = math.max(-1.0, math.min(1.0, dotProduct / (mag1 * mag2)));
//     return math.acos(cosTheta) * (180.0 / math.pi);
//   }

//   double _calculateDistance(PoseLandmark? p1, PoseLandmark? p2) {
//     if (p1 == null || p2 == null) return 0.0;
//     final dx = p1.x - p2.x;
//     final dy = p1.y - p2.y;
//     final dz = p1.z - p2.z;
//     return math.sqrt(dx * dx + dy * dy + dz * dz);
//   }

//   double _calculateDistance2D(PoseLandmark? p1, PoseLandmark? p2) {
//     if (p1 == null || p2 == null) return 0.0;
//     final dx = p1.x - p2.x;
//     final dy = p1.y - p2.y;
//     return math.sqrt(dx * dx + dy * dy);
//   }

//   Map<String, dynamic> analyzeFrame(
//     Pose currentPose,
//     Pose? previousPose,
//     AnalysisType type,
//     double timeDelta,
//   ) {
//     final Map<String, dynamic> results = {};
//     if (timeDelta <= 0) timeDelta = 0.016; // Assume ~60fps if delta is 0

//     final landmarks = currentPose.landmarks;
//     final prevLandmarks = previousPose?.landmarks;

//     final leftShoulder = landmarks[PoseLandmarkType.leftShoulder];
//     final rightShoulder = landmarks[PoseLandmarkType.rightShoulder];
//     final leftHip = landmarks[PoseLandmarkType.leftHip];
//     final rightHip = landmarks[PoseLandmarkType.rightHip];
//     final nose = landmarks[PoseLandmarkType.nose];
//     final leftKnee = landmarks[PoseLandmarkType.leftKnee];
//     final rightKnee = landmarks[PoseLandmarkType.rightKnee];

//     double postureScore = 0.0;
//     if (leftShoulder != null &&
//         rightShoulder != null &&
//         leftHip != null &&
//         rightHip != null &&
//         nose != null) {
//       final shoulderWidth = _calculateDistance2D(leftShoulder, rightShoulder);
//       if (shoulderWidth > 0.05) {
//         // Adjusted threshold
//         final midShoulderX = (leftShoulder.x + rightShoulder.x) / 2;
//         final midHipX = (leftHip.x + rightHip.x) / 2;

//         final headAlignmentError = (nose.x - midShoulderX).abs();
//         // Normalize error by shoulder width - larger error relative to width is worse
//         final headScore = math.max(
//           0.0,
//           100 * (1 - (headAlignmentError / (shoulderWidth * 1.5))),
//         ); // Allow some leeway

//         final torsoAlignmentError = (midShoulderX - midHipX).abs();
//         // Normalize error by shoulder width
//         final torsoScore = math.max(
//           0.0,
//           100 * (1 - (torsoAlignmentError / (shoulderWidth * 1.5))),
//         ); // Allow some leeway

//         postureScore = (headScore + torsoScore) / 2;
//       }
//     }
//     results['postureScore'] = postureScore;

//     bool kneeValgusRisk = false;
//     if (leftKnee != null &&
//         rightKnee != null &&
//         leftHip != null &&
//         rightHip != null) {
//       final kneeDistance = (leftKnee.x - rightKnee.x).abs();
//       final hipDistance = (leftHip.x - rightHip.x).abs();
//       if (hipDistance > 0.05) {
//         // Adjusted threshold
//         // Knees significantly narrower than hips (e.g., < 80% of hip width) indicates risk
//         kneeValgusRisk = (kneeDistance < hipDistance * 0.8);
//       }
//     }
//     results['injuryRiskDetected'] = kneeValgusRisk;

//     switch (type) {
//       case AnalysisType.general:
//         results['leftElbowAngle'] = _calculateAngle(
//           leftShoulder,
//           landmarks[PoseLandmarkType.leftElbow],
//           landmarks[PoseLandmarkType.leftWrist],
//         );
//         results['rightElbowAngle'] = _calculateAngle(
//           rightShoulder,
//           landmarks[PoseLandmarkType.rightElbow],
//           landmarks[PoseLandmarkType.rightWrist],
//         );
//         results['leftKneeAngle'] = _calculateAngle(
//           leftHip,
//           leftKnee,
//           landmarks[PoseLandmarkType.leftAnkle],
//         );
//         results['rightKneeAngle'] = _calculateAngle(
//           rightHip,
//           rightKnee,
//           landmarks[PoseLandmarkType.rightAnkle],
//         );

//         if (leftHip != null &&
//             rightHip != null &&
//             nose != null &&
//             landmarks[PoseLandmarkType.leftWrist] != null) {
//           final midHipY = (leftHip.y + rightHip.y) / 2;
//           // Relative position (Y-axis: higher value means lower on screen)
//           results['headPosRelative'] = nose.y - midHipY;
//           results['leftHandPosRelative'] =
//               landmarks[PoseLandmarkType.leftWrist]!.y - midHipY;
//         } else {
//           results['headPosRelative'] = 0.0;
//           results['leftHandPosRelative'] = 0.0;
//         }

//         results['leftWristVelocity'] =
//             _calculateDistance(
//               landmarks[PoseLandmarkType.leftWrist],
//               prevLandmarks?[PoseLandmarkType.leftWrist],
//             ) /
//             timeDelta;
//         results['rightWristVelocity'] =
//             _calculateDistance(
//               landmarks[PoseLandmarkType.rightWrist],
//               prevLandmarks?[PoseLandmarkType.rightWrist],
//             ) /
//             timeDelta;
//         break;

//       case AnalysisType.squat:
//         final leftAnkle = landmarks[PoseLandmarkType.leftAnkle];
//         final rightAnkle = landmarks[PoseLandmarkType.rightAnkle];
//         results['leftKneeAngle'] = _calculateAngle(
//           leftHip,
//           leftKnee,
//           leftAnkle,
//         );
//         results['rightKneeAngle'] = _calculateAngle(
//           rightHip,
//           rightKnee,
//           rightAnkle,
//         ); // Also calculate right knee
//         // Depth check: hip Y > knee Y (higher Y is lower on screen)
//         results['squatDepth'] =
//             ((leftHip?.y ?? 0) > (leftKnee?.y ?? 0)) &&
//             ((rightHip?.y ?? 0) > (rightKnee?.y ?? 0));

//         bool kneeOverToeRisk = false;
//         if (leftKnee != null &&
//             leftAnkle != null &&
//             rightKnee != null &&
//             rightAnkle != null) {
//           // Z-depth risk: Knee Z > Ankle Z (closer to camera) suggests knee is too far forward
//           // Threshold needs tuning based on camera setup
//           const zThreshold = 0.15; // Example threshold
//           kneeOverToeRisk =
//               (leftKnee.z > leftAnkle.z + zThreshold) ||
//               (rightKnee.z > rightAnkle.z + zThreshold);
//         }
//         results['injuryRiskDetected'] = kneeValgusRisk || kneeOverToeRisk;
//         break;

//       case AnalysisType.bicepCurl:
//         final leftWrist = landmarks[PoseLandmarkType.leftWrist];
//         final leftElbow = landmarks[PoseLandmarkType.leftElbow];
//         // Could also calculate right side if needed
//         results['leftElbowAngle'] = _calculateAngle(
//           leftShoulder,
//           leftElbow,
//           leftWrist,
//         );
//         results['leftWristVelocity'] =
//             _calculateDistance(
//               leftWrist,
//               prevLandmarks?[PoseLandmarkType.leftWrist],
//             ) /
//             timeDelta;
//         // Injury risk from knee valgus isn't relevant here
//         results['injuryRiskDetected'] = false;
//         break;

//       case AnalysisType.cricketBowl:
//         // Assuming right-arm bowler for simplicity
//         final rightElbow = landmarks[PoseLandmarkType.rightElbow];
//         final rightWrist = landmarks[PoseLandmarkType.rightWrist];
//         final elbowAngle = _calculateAngle(
//           rightShoulder,
//           rightElbow,
//           rightWrist,
//         );
//         results['elbowAngle'] = elbowAngle;
//         // Legal threshold for elbow extension in cricket is typically 15 degrees bend (165 straight)
//         final bool isArmStraight = elbowAngle > 165;
//         results['armStraight'] = isArmStraight;
//         // Risk (illegal action) is true if arm bends too much
//         results['injuryRiskDetected'] = !isArmStraight;
//         break;
//     }
//     return results;
//   }
// }

// // --- Dynamic Result Page (Keep as is from previous version) ---
// class ResultPage extends StatelessWidget {
//   final List<Map<String, dynamic>> analysisData;
//   final AnalysisType analysisType;

//   const ResultPage({
//     super.key,
//     required this.analysisData,
//     required this.analysisType,
//   });

//   double _getAverage(String key) {
//     if (analysisData.isEmpty) return 0.0;
//     double sum = 0;
//     int count = 0;
//     for (final frame in analysisData) {
//       if (frame[key] is num) {
//         sum += frame[key];
//         count++;
//       }
//     }
//     return (count == 0) ? 0.0 : (sum / count);
//   }

//   Map<String, double> _getRange(String key) {
//     if (analysisData.isEmpty) return {'min': 0, 'max': 0};
//     double min = double.maxFinite;
//     double max = double.minPositive;
//     for (final frame in analysisData) {
//       if (frame[key] is num) {
//         final val = frame[key] as num;
//         if (val < min) min = val.toDouble();
//         if (val > max) max = val.toDouble();
//       }
//     }
//     // Handle cases where min/max weren't updated (e.g., all values were 0)
//     return {
//       'min': min == double.maxFinite ? 0 : min,
//       'max': max == double.minPositive ? 0 : max,
//     };
//   }

//   double _getPercentageTrue(String key) {
//     if (analysisData.isEmpty) return 0.0;
//     int trueCount = 0;
//     for (final frame in analysisData) {
//       if (frame[key] == true) {
//         trueCount++;
//       }
//     }
//     // Avoid division by zero if analysisData is empty (already handled, but good practice)
//     return analysisData.isEmpty ? 0.0 : (trueCount / analysisData.length) * 100;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text("Results: ${analysisType.toString().split('.').last}"),
//       ),
//       body: ListView(
//         padding: const EdgeInsets.all(16.0),
//         children: [
//           Text(
//             "Analysis Score Card",
//             style: Theme.of(context).textTheme.headlineSmall,
//           ),
//           const SizedBox(height: 16),
//           ..._buildResultWidgets(context),
//           const SizedBox(height: 32),
//           Text("Raw Data", style: Theme.of(context).textTheme.headlineSmall),
//           ExpansionTile(
//             title: const Text("Show Frame-by-Frame Data"),
//             subtitle: Text("${analysisData.length} frames processed"),
//             children:
//                 analysisData.map((frame) {
//                   return Card(
//                     margin: const EdgeInsets.symmetric(
//                       vertical: 4.0,
//                     ), // Add some spacing
//                     child: Padding(
//                       padding: const EdgeInsets.all(8.0),
//                       // Format output nicely
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children:
//                             frame.entries.map((e) {
//                               final valueString =
//                                   e.value is double
//                                       ? (e.value as double).toStringAsFixed(1)
//                                       : e.value.toString();
//                               return Text(
//                                 "${e.key}: $valueString",
//                                 style: GoogleFonts.quicksand(),
//                               ); // Apply font
//                             }).toList(),
//                       ),
//                     ),
//                   );
//                 }).toList(),
//           ),
//         ],
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: () {
//           Navigator.of(context).pushAndRemoveUntil(
//             MaterialPageRoute(builder: (context) => upload_homepage()),
//             (Route<dynamic> route) => true,
//           );
//         },
//         child: Icon(Icons.home_max),
//       ),
//     );
//   }

//   List<Widget> _buildResultWidgets(BuildContext context) {
//     final avgPostureScore = _getAverage('postureScore');
//     final injuryRiskPercent = _getPercentageTrue('injuryRiskDetected');
//     Result_player(
//       pose_score: avgPostureScore.toStringAsFixed(1),
//       risk_score: injuryRiskPercent.toStringAsFixed(0),
//     );
//     List<Widget> commonWidgets = [
//       _ResultCard(
//         title: "Average Posture Score",
//         value: "${avgPostureScore.toStringAsFixed(1)} / 100",
//         subtitle: "Based on head and torso alignment.",
//         valueColor:
//             avgPostureScore > 85
//                 ? Colors.green
//                 : (avgPostureScore > 60 ? Colors.orange : Colors.red),
//       ),
//       _ResultCard(
//         title: "Injury Risk",
//         value: "${injuryRiskPercent.toStringAsFixed(0)}% of frames",
//         subtitle: "Percentage of frames with potential risk detected.",
//         valueColor:
//             injuryRiskPercent > 20
//                 ? Colors.red
//                 : (injuryRiskPercent > 5 ? Colors.orange : Colors.green),
//       ),
//       const Divider(height: 32, thickness: 1, indent: 8, endIndent: 8),
//     ];

//     List<Widget> sportSpecificWidgets = [];

//     switch (analysisType) {
//       case AnalysisType.general:
//         Result_player(
//           left_elbo_angle: _getAverage('leftElbowAngle').toStringAsFixed(1),
//           right_knee_angle: _getAverage('rightKneeAngle').toStringAsFixed(1),
//           left_wrist_velocity: _getAverage(
//             'leftWristVelocity',
//           ).toStringAsFixed(2),
//         );
//         sportSpecificWidgets = [
//           _ResultCard(
//             title: "Avg. Left Elbow Angle",
//             value: "${_getAverage('leftElbowAngle').toStringAsFixed(1)}°",
//           ),
//           _ResultCard(
//             title: "Avg. Right Knee Angle",
//             value: "${_getAverage('rightKneeAngle').toStringAsFixed(1)}°",
//           ),
//           _ResultCard(
//             title: "Avg. Left Wrist Velocity",
//             value:
//                 "${_getAverage('leftWristVelocity').toStringAsFixed(2)} units/sec",
//           ),
//         ];
//         break;
//       case AnalysisType.squat:
//         final range = _getRange('leftKneeAngle');
//         Result_player(
//           min_knee_angle: range['min']?.toStringAsFixed(1),
//           max_knee_angle: range['max']?.toStringAsFixed(1),
//           depth_achieved: _getPercentageTrue('squatDepth').toStringAsFixed(0),
//         );
//         // Use left or average both knees
//         sportSpecificWidgets = [
//           _ResultCard(
//             title: "Min Knee Angle (Depth)",
//             value: "${range['min']?.toStringAsFixed(1)}°",
//           ),
//           _ResultCard(
//             title: "Max Knee Angle (Stand)",
//             value: "${range['max']?.toStringAsFixed(1)}°",
//           ),
//           _ResultCard(
//             title: "Depth Achieved",
//             value:
//                 "${_getPercentageTrue('squatDepth').toStringAsFixed(0)}% of time",
//             subtitle: "Percentage of time hips were below knees.",
//           ),
//         ];
//         break;
//       case AnalysisType.bicepCurl:
//         final range = _getRange('leftElbowAngle');
//         Result_player(
//           min_elbo_angle: range['min']?.toStringAsFixed(1),
//           max_elbo_angle: range['max']?.toStringAsFixed(1),
//         );

//         sportSpecificWidgets = [
//           _ResultCard(
//             title: "Min Elbow Angle (Flexed)",
//             value: "${range['min']?.toStringAsFixed(1)}°",
//           ),
//           _ResultCard(
//             title: "Max Elbow Angle (Extended)",
//             value: "${range['max']?.toStringAsFixed(1)}°",
//           ),
//           _ResultCard(
//             title: "Peak Wrist Velocity",
//             value:
//                 "${_getRange('leftWristVelocity')['max']?.toStringAsFixed(2)} units/sec",
//           ),
//         ];
//         break;
//       case AnalysisType.cricketBowl:
//         final avgElbowAngle = _getAverage('elbowAngle');
//         Result_player(
//           elbow_angle: avgElbowAngle.toStringAsFixed(1),
//           arm_straightness: _getPercentageTrue(
//             'armStraight',
//           ).toStringAsFixed(0),
//         );
//         sportSpecificWidgets = [
//           _ResultCard(
//             title: "Avg. Elbow Angle",
//             value: "${avgElbowAngle.toStringAsFixed(1)}°",
//           ),
//           _ResultCard(
//             title: "Arm Straightness",
//             value:
//                 "${_getPercentageTrue('armStraight').toStringAsFixed(0)}% of time",
//             subtitle:
//                 "Percentage of time arm was considered 'straight' (>165°).",
//             // Color based on average angle might be misleading if it fluctuates
//             valueColor:
//                 _getPercentageTrue('armStraight') > 80
//                     ? Colors.green
//                     : Colors.red,
//           ),
//         ];
//         break;
//     }
//     return commonWidgets + sportSpecificWidgets;
//   }
// }

// /// A simple helper widget for the result page
// class _ResultCard extends StatelessWidget {
//   final String title;
//   final String value;
//   final String? subtitle;
//   final Color? valueColor;

//   const _ResultCard({
//     required this.title,
//     required this.value,
//     this.subtitle,
//     this.valueColor,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       elevation: 2,
//       margin: const EdgeInsets.symmetric(vertical: 6.0), // Add margin
//       child: ListTile(
//         title: Text(
//           title,
//           style: GoogleFonts.quicksand(fontWeight: FontWeight.w600),
//         ),
//         trailing: Text(
//           value,
//           style: GoogleFonts.quicksand(
//             fontSize: Theme.of(context).textTheme.titleLarge?.fontSize,
//             color: valueColor ?? Theme.of(context).colorScheme.primary,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         subtitle:
//             subtitle != null
//                 ? Text(subtitle!, style: GoogleFonts.quicksand())
//                 : null,
//       ),
//     );
//   }
// }

// // --- Custom Painter ---
// class PosePainter extends CustomPainter {
//   final List<Pose> poses;
//   final Size absoluteImageSize;
//   final CameraLensDirection lensDirection;

//   PosePainter(this.poses, this.absoluteImageSize, this.lensDirection);

//   @override
//   void paint(Canvas canvas, Size size) {
//     final paint =
//         Paint()
//           ..style = PaintingStyle.stroke
//           ..strokeWidth = 4.0
//           ..color = Colors.green;
//     final leftPaint =
//         Paint()
//           ..style = PaintingStyle.stroke
//           ..strokeWidth = 3.0
//           ..color = Colors.yellow;
//     final rightPaint =
//         Paint()
//           ..style = PaintingStyle.stroke
//           ..strokeWidth = 3.0
//           ..color = Colors.blueAccent;

//     for (final pose in poses) {
//       Offset getOffset(PoseLandmark joint) {
//         // Check for invalid size
//         if (absoluteImageSize.width <= 0 ||
//             absoluteImageSize.height <= 0 ||
//             size.width <= 0 ||
//             size.height <= 0) {
//           return Offset.zero;
//         }
//         final double scaleX = size.width / absoluteImageSize.width;
//         final double scaleY = size.height / absoluteImageSize.height;
//         // Use 'contain' scaling to fit the whole image within the widget bounds
//         final double scale = math.min(scaleX, scaleY);

//         // Calculate offsets to center the scaled image
//         final double offsetX =
//             (size.width - absoluteImageSize.width * scale) / 2;
//         final double offsetY =
//             (size.height - absoluteImageSize.height * scale) / 2;

//         double x = joint.x * scale + offsetX;
//         // Mirror horizontally if it's the front camera
//         if (lensDirection == CameraLensDirection.front) {
//           x = size.width - x;
//         }
//         double y = joint.y * scale + offsetY;

//         // Clamp coordinates to be within the canvas bounds
//         x = x.clamp(0, size.width);
//         y = y.clamp(0, size.height);

//         return Offset(x, y);
//       }

//       void drawLine(
//         PoseLandmarkType type1,
//         PoseLandmarkType type2,
//         Paint paintType,
//       ) {
//         final PoseLandmark? joint1 = pose.landmarks[type1];
//         final PoseLandmark? joint2 = pose.landmarks[type2];
//         if (joint1 != null && joint2 != null) {
//           canvas.drawLine(getOffset(joint1), getOffset(joint2), paintType);
//         }
//       }

//       // Draw dots for all available landmarks
//       pose.landmarks.forEach((_, landmark) {
//         // Optionally draw only if landmark is likely visible
//         if (landmark.likelihood > 0.3) {
//           // Adjust threshold as needed
//           canvas.drawCircle(
//             getOffset(landmark),
//             3,
//             paint,
//           ); // Slightly larger dots
//         }
//       });

//       // Draw skeleton lines
//       drawLine(
//         PoseLandmarkType.leftShoulder,
//         PoseLandmarkType.rightShoulder,
//         paint,
//       );
//       drawLine(PoseLandmarkType.leftHip, PoseLandmarkType.rightHip, paint);
//       drawLine(PoseLandmarkType.leftShoulder, PoseLandmarkType.leftHip, paint);
//       drawLine(
//         PoseLandmarkType.rightShoulder,
//         PoseLandmarkType.rightHip,
//         paint,
//       );
//       drawLine(
//         PoseLandmarkType.leftShoulder,
//         PoseLandmarkType.leftElbow,
//         leftPaint,
//       );
//       drawLine(
//         PoseLandmarkType.leftElbow,
//         PoseLandmarkType.leftWrist,
//         leftPaint,
//       );
//       drawLine(
//         PoseLandmarkType.rightShoulder,
//         PoseLandmarkType.rightElbow,
//         rightPaint,
//       );
//       drawLine(
//         PoseLandmarkType.rightElbow,
//         PoseLandmarkType.rightWrist,
//         rightPaint,
//       );
//       drawLine(PoseLandmarkType.leftHip, PoseLandmarkType.leftKnee, leftPaint);
//       drawLine(
//         PoseLandmarkType.leftKnee,
//         PoseLandmarkType.leftAnkle,
//         leftPaint,
//       );
//       drawLine(
//         PoseLandmarkType.rightHip,
//         PoseLandmarkType.rightKnee,
//         rightPaint,
//       );
//       drawLine(
//         PoseLandmarkType.rightKnee,
//         PoseLandmarkType.rightAnkle,
//         rightPaint,
//       );

//       // Optional: Draw lines for feet
//       drawLine(
//         PoseLandmarkType.leftAnkle,
//         PoseLandmarkType.leftFootIndex,
//         leftPaint,
//       );
//       drawLine(
//         PoseLandmarkType.rightAnkle,
//         PoseLandmarkType.rightFootIndex,
//         rightPaint,
//       );
//       drawLine(
//         PoseLandmarkType.leftHeel,
//         PoseLandmarkType.leftFootIndex,
//         leftPaint,
//       );
//       drawLine(
//         PoseLandmarkType.rightHeel,
//         PoseLandmarkType.rightFootIndex,
//         rightPaint,
//       );

//       // Optional: Draw lines for hands/fingers
//       // drawLine(PoseLandmarkType.leftWrist, PoseLandmarkType.leftIndex, leftPaint);
//       // drawLine(PoseLandmarkType.rightWrist, PoseLandmarkType.rightIndex, rightPaint);
//     }
//   }

//   @override
//   bool shouldRepaint(covariant PosePainter oldDelegate) {
//     // Repaint if poses, image size, or lens direction change
//     return oldDelegate.poses != poses ||
//         oldDelegate.absoluteImageSize != absoluteImageSize ||
//         oldDelegate.lensDirection != lensDirection;
//   }
// }



// // // // UserCredential userCredential = await _firebaseAuthObj
// // //                           .createUserWithEmailAndPassword(
// // //                             email: user.text,
// // //                             password: pass.text,
// // //                           );
// // //                       Snackbarcls().showSnackBar(context, "SignUp Succesfully");
// // //                       user.clear();
// // //                       pass.clear();
// // //                       Navigator.of(context).pushReplacement(
// // //                         MaterialPageRoute(
// // //                           builder: (context) {
// // //                             return LoginScreen();
// // //                           },
// // //                         ),
// // //                       );