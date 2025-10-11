import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:video_player/video_player.dart';

class Upload_video extends StatefulWidget {
  const Upload_video({super.key});

  @override
  State<Upload_video> createState() => _Upload_videoState();
}

class _Upload_videoState extends State<Upload_video> {
  late VideoPlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset('assets/videos/upload_video.mp4')
      ..initialize().then((_) {
        _controller.setLooping(true);
        _controller.play();
        setState(() {});
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Stack(
          children: [
            ClipRRect(
              child: Container(
                height: 1000,
                width: 500,
                decoration: BoxDecoration(shape: BoxShape.circle),
                child:
                    _controller.value.isInitialized
                        ? AspectRatio(
                          aspectRatio: _controller.value.aspectRatio,
                          child: VideoPlayer(_controller),
                        )
                        : CircularProgressIndicator(strokeWidth: 0.001),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 50, left: 22, right: 20),
              child: Container(
                child: Column(
                  children: [
                    // Text(
                    //   "Upload Video",
                    //   style: GoogleFonts.quicksand(
                    //     fontSize: 30,
                    //     fontWeight: FontWeight.bold,
                    //     color: Colors.white,
                    //   ),
                    // ),
                    SizedBox(height: 250),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Center(
                          child: DottedBorder(
                            options: RectDottedBorderOptions(
                              strokeCap: StrokeCap.round,
                              strokeWidth: 3,
                              dashPattern: [1, 8],
                              padding: EdgeInsets.all(2),
                              color: Colors.white,
                            ),
                            child: SizedBox(
                              height: 400,
                              width: 400,

                              child: Column(
                                children: [
                                  SizedBox(height: 20),
                                  Container(
                                    height: 200,
                                    width: 200,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: LinearGradient(
                                        colors: [
                                          Color.fromRGBO(38, 1, 243, 0.5),
                                          Color.fromRGBO(23, 1, 223, 0.5),
                                          Color.fromRGBO(136, 2, 224, 0.5),
                                          Color.fromRGBO(231, 3, 220, 0.5),
                                        ],
                                      ),
                                    ),

                                    child: Icon(Icons.camera_alt, size: 50),
                                  ),
                                  SizedBox(height: 20),
                                  Text(
                                    "Select Video File",
                                    style: GoogleFonts.quicksand(
                                      fontSize: 30,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(height: 10),
                                  Text(
                                    "Choose a video file to analyze your performance",
                                    style: GoogleFonts.quicksand(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(height: 10),
                                  Center(
                                    child: Container(
                                      height: 50,
                                      width: 180,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        gradient: LinearGradient(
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
                                        onPressed: () {},
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.ios_share,
                                              size: 25,
                                              color: Colors.white,
                                            ),
                                            SizedBox(width: 10),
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
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}



// // UserCredential userCredential = await _firebaseAuthObj
//                           .createUserWithEmailAndPassword(
//                             email: user.text,
//                             password: pass.text,
//                           );
//                       Snackbarcls().showSnackBar(context, "SignUp Succesfully");
//                       user.clear();
//                       pass.clear();
//                       Navigator.of(context).pushReplacement(
//                         MaterialPageRoute(
//                           builder: (context) {
//                             return LoginScreen();
//                           },
//                         ),
//                       );