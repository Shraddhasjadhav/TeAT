import 'dart:developer';

import 'package:teatapp/Controller/Player_login.dart';
import 'package:teatapp/view/Athelete/BottomNavigation.dart';
import 'package:teatapp/view/Athelete/LoginScreen.dart';
import 'package:flutter/material.dart';
import 'dart:async';

import 'package:teatapp/view/Coach/coach_BottomNavigationBar.dart';

class AnimatedSplashScreen extends StatefulWidget {
  const AnimatedSplashScreen({super.key});

  @override
  State<AnimatedSplashScreen> createState() => _AnimatedSplashScreenState();
}

class _AnimatedSplashScreenState extends State<AnimatedSplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.6,
      end: 1.2,
    ).chain(CurveTween(curve: Curves.bounceIn)).animate(_controller);

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).chain(CurveTween(curve: Curves.easeInOut)).animate(_controller);

    _controller.forward();

    Timer(const Duration(seconds: 5), () {});
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void navigateLogin(BuildContext context) async {
    await Future.delayed(Duration(seconds: 5), () async {
      PlayerLogin playerLogin = PlayerLogin();
      await playerLogin.getSharedPrefData();
      if (playerLogin.isUserLoggedIn && playerLogin.login == "player") {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) {
              return NavigationBarExample();
            },
          ),
        );
      } else if (playerLogin.isUserLoggedIn && playerLogin.login == "coach") {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) {
              return CoachBottomnavigationbar();
            },
          ),
        );
      } else {
        log("login");
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) {
              return LoginScreen();
            },
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    navigateLogin(context);
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.fromRGBO(38, 1, 243, 1),
              Color.fromRGBO(23, 1, 223, 1),
              Color.fromRGBO(136, 2, 224, 1),
              Color.fromRGBO(231, 3, 220, 0.702),
            ],
          ),
        ),
        child: Center(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Opacity(
                opacity: _fadeAnimation.value,
                child: Transform.scale(
                  scale: _scaleAnimation.value,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        height: 130,
                        width: 130,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,

                          boxShadow: [
                            BoxShadow(
                              color: Colors.white.withOpacity(0.8),
                              blurRadius: 25,
                              spreadRadius: 5,
                            ),
                          ],
                          gradient: const LinearGradient(
                            colors: [
                              Color.fromRGBO(136, 2, 224, 1),
                              Color.fromRGBO(231, 3, 220, 0.7),
                            ],
                          ),
                        ),
                        child: Center(
                          child: ClipOval(
                            child: Image.asset("assets/Images/Logo.jpg"),
                          ),
                        ),
                      ),
                      const SizedBox(height: 25),

                      const Text(
                        "TeAt",
                        style: TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 1.5,
                          fontFamily: 'Quicksand',
                        ),
                      ),

                      const SizedBox(height: 12),

                      FadeTransition(
                        opacity: _fadeAnimation,
                        child: const Text(
                          "Discover Your Talent. Define Your Future.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white70,
                            fontWeight: FontWeight.w500,
                            fontFamily: 'Quicksand',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
