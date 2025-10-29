import 'package:flutter/material.dart';
// Import the new service
import 'video_call_screen.dart'; // Import your existing video screen

class IncomingCallScreen extends StatelessWidget {
  final IncomingCall call;
  final CallService callService = CallService();

  // We need the current user's ID to answer the call
  final String currentUserId;
  final String currentUserName; // You'd pass this in too

  IncomingCallScreen({
    Key? key,
    required this.call,
    required this.currentUserId,
    required this.currentUserName,
  }) : super(key: key);

  void _acceptCall(BuildContext context) {
    // 1. Delete the "ring" document so we don't answer twice
    callService.endCall(currentUserId);

    // 2. Navigate to the VideoCallScreen to join
    // We use pushReplacement to replace the incoming call screen
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder:
            (context) => VideoCallScreen(
              chatRoomId: call.chatRoomId,
              currentUserId: currentUserId,
              selectedUserId: call.callerId, // The person who called us
              currentUserName: currentUserName, // Pass this along
            ),
      ),
    );
  }

  void _declineCall(BuildContext context) {
    // 1. Delete the "ring" document
    callService.endCall(currentUserId);

    // 2. Just close this pop-up
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 60,
              backgroundColor: Colors.blue.shade800,
              child: Icon(Icons.person, size: 70, color: Colors.white),
            ),
            SizedBox(height: 20),
            Text(
              call.callerName,
              style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Incoming Video Call...',
              style: TextStyle(color: Colors.grey[400], fontSize: 18),
            ),
            SizedBox(height: 100),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // --- DECLINE BUTTON ---
                Column(
                  children: [
                    FloatingActionButton(
                      heroTag: 'decline',
                      onPressed: () => _declineCall(context),
                      backgroundColor: Colors.red,
                      child: Icon(Icons.call_end, color: Colors.white),
                    ),
                    SizedBox(height: 8),
                    Text('Decline', style: TextStyle(color: Colors.white)),
                  ],
                ),
                // --- ACCEPT BUTTON ---
                Column(
                  children: [
                    FloatingActionButton(
                      heroTag: 'accept',
                      onPressed: () => _acceptCall(context),
                      backgroundColor: Colors.green,
                      child: Icon(Icons.call, color: Colors.white),
                    ),
                    SizedBox(height: 8),
                    Text('Accept', style: TextStyle(color: Colors.white)),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
