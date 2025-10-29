import 'dart:async';
import 'package:flutter/material.dart';
import 'package:teatapp/view/Additional/Incoming%20Call%20Screen%20UI.dart';
import 'package:teatapp/view/Additional/video_call_screen.dart';

// import 'package:firebase_auth/firebase_auth.dart';

// You will need to import your app's screens
// import 'package:teatapp/view/Athelete/BottomNavigation.dart';
// import 'package:teatapp/view/Athelete/splash.dart';

// ===================================================================
// NEW WIDGET: CallListenerWrapper
// ===================================================================
///
/// This is the *correct* widget to use.
/// You should wrap your main logged-in screen (like BottomNavigation)
/// with this widget. It will listen for calls in the background.
///
class CallListenerWrapper extends StatefulWidget {
  final Widget child;
  final String currentUserId;
  final String currentUserName;

  const CallListenerWrapper({
    Key? key,
    required this.child,
    required this.currentUserId,
    required this.currentUserName,
  }) : super(key: key);

  @override
  _CallListenerWrapperState createState() => _CallListenerWrapperState();
}

class _CallListenerWrapperState extends State<CallListenerWrapper> {
  final CallService _callService = CallService();
  StreamSubscription? _callSubscription;

  @override
  void initState() {
    super.initState();
    _startCallListener();
  }

  @override
  void didUpdateWidget(covariant CallListenerWrapper oldWidget) {
    super.didUpdateWidget(oldWidget);
    // If user ID changes (e.g., login/logout), restart listener
    if (oldWidget.currentUserId != widget.currentUserId) {
      _callSubscription?.cancel();
      _startCallListener();
    }
  }

  @override
  void dispose() {
    _callSubscription?.cancel();
    super.dispose();
  }

  void _startCallListener() {
    // Only listen if we have a valid user ID.
    // If the ID is empty, it will do nothing.
    if (widget.currentUserId.isEmpty) {
      return;
    }

    _callSubscription = _callService
        .listenForIncomingCalls(widget.currentUserId)
        .listen((call) {
          if (call != null && mounted) {
            // A call is ringing!
            // We can use the context here because we are inside a widget
            // that is *below* the MaterialApp.
            Navigator.push(
              context,
              MaterialPageRoute(
                fullscreenDialog: true,
                builder:
                    (context) => IncomingCallScreen(
                      call: call,
                      currentUserId: widget.currentUserId,
                      currentUserName: widget.currentUserName,
                    ),
              ),
            );
          }
        });
  }

  @override
  Widget build(BuildContext context) {
    // This widget is invisible. It just returns the child
    // (e.g., your BottomNavigation screen)
    return widget.child;
  }
}

// ===================================================================
// HOW TO USE THIS WITH YOUR APP
// ===================================================================

/*

This is how you should modify your navigation logic.
For example, in your `AnimatedSplashScreen` file, when the
splash is finished, you navigate to your main screen.

THIS is where you should use the CallListenerWrapper.

EXAMPLE:

Inside your `AnimatedSplashScreen` (or wherever you handle
navigation after login):

---

// 1. Get the current user's ID and Name from Firebase Auth
//    (You must have this logic already)
//
// final String userId = FirebaseAuth.instance.currentUser?.uid ?? "";
// final String userName = FirebaseAuth.instance.currentUser?.displayName ?? "User";

// --- FOR EXAMPLE ---
final String userId = "user_123_abc";
final String userName = "Test User";
final bool isAthlete = true; // You need your own logic for this

// 2. When your splash screen finishes, navigate like this:

Navigator.pushReplacement(
  context,
  MaterialPageRoute(
    builder: (context) => CallListenerWrapper(
      
      // Pass the user's real ID and Name
      currentUserId: userId,
      currentUserName: userName,
      
      // The child is your app's main screen
      child: isAthlete 
                ? BottomNavigation() 
                : Coach_home(), // or whatever your logic is
    ),
  ),
);

---

By doing this, the `CallListenerWrapper` will be active
as long as the user is on your main screen, and it will
be able to pop up the `IncomingCallScreen` over the top
of your `BottomNavigation` (or other pages).

*/

// ===================================================================
// (The old example code is removed, as this new way is better)
// ===================================================================
