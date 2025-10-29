import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:teatapp/view/Additional/video_call_screen.dart';

// Your ChatService class (no changes needed)
class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  // --- Mandatory Global Variable ---
  final String _appId = 'flutterapp-fca85';
  // --- End Mandatory Variable ---

  /// Generates a consistent chat room ID for two users.
  String getChatRoomId(String uid1, String uid2) {
    if (uid1.compareTo(uid2) < 0) {
      return '${uid1}_${uid2}';
    } else {
      return '${uid2}_${uid1}';
    }
  }

  /// Fetches all users as a Stream (except the current user).
  /// Use this in a StreamBuilder in your UI.
  Stream<QuerySnapshot> getUsersStream(String currentUserId) {
    final usersColPath = '/artifacts/$_appId/public/data/users';

    // We fetch all and filter on the client, or use Firestore queries if more specific
    return _firestore
        .collection(usersColPath)
        .where('uid', isNotEqualTo: currentUserId) // Filter out current user
        .snapshots();
  }

  /// Sends a new message to the selected chat room.
  Future<void> sendMessage(
    String text,
    String currentUserId,
    String selectedUserId,
  ) async {
    if (text.trim().isEmpty) {
      return;
    }

    // 1. Get the deterministic chat room ID
    final chatRoomId = getChatRoomId(currentUserId, selectedUserId);

    // 2. Define paths
    final chatRoomDocRef = _firestore.doc(
      '/artifacts/$_appId/public/data/chats/$chatRoomId',
    );
    final messagesColRef = _firestore.collection(
      '/artifacts/$_appId/public/data/chats/$chatRoomId/messages',
    );

    // 3. Create the message data
    final messageData = {
      'text': text,
      'senderId': currentUserId,
      'timestamp': FieldValue.serverTimestamp(), // Use server's time
    };

    try {
      // 4. Add the new message to the 'messages' subcollection
      await messagesColRef.add(messageData);

      // 5. Update the main chat room document with the last message
      await chatRoomDocRef.set(
        {
          'users': [currentUserId, selectedUserId],
          'lastMessage': text,
          'lastMessageTimestamp': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      ); // 'merge: true' creates the doc if it doesn't exist
    } catch (e) {
      print("Error sending message: $e");
    }
  }

  /// Subscribes to messages for a specific chat room.
  /// Use this in a StreamBuilder in your UI.
  Stream<QuerySnapshot> getMessagesStream(
    String currentUserId,
    String selectedUserId,
  ) {
    final chatRoomId = getChatRoomId(currentUserId, selectedUserId);
    final messagesColPath =
        '/artifacts/$_appId/public/data/chats/$chatRoomId/messages';

    return _firestore
        .collection(messagesColPath)
        .orderBy('timestamp') // We can use orderBy here
        .snapshots();
  }
}

// --- CORRECTED WIDGET ---
class FeedbackTab extends StatelessWidget {
  final ChatService _chatService = ChatService();
  final TextEditingController _messageController = TextEditingController();

  Map<String, dynamic> data_map;
  FeedbackTab({super.key, required this.data_map});

  void _sendMessage() {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid ?? "";

    final selectedUserId = data_map["id"] ?? "";

    if (currentUserId.isEmpty || selectedUserId.isEmpty) {
      return;
    }

    _chatService.sendMessage(
      _messageController.text,
      currentUserId,
      selectedUserId,
    );
    _messageController.clear();
  }

  String getChatRoomId(String uid1, String uid2) {
    if (uid1.compareTo(uid2) < 0) {
      return '${uid1}_${uid2}';
    } else {
      return '${uid2}_${uid1}';
    }
  }

  @override
  Widget build(BuildContext context) {
    // Get IDs safely

    final currentUserId = FirebaseAuth.instance.currentUser?.uid ?? "";
    final selectedUserId = data_map["id"] ?? "";
    final selectedUserName =
        data_map["Name"]?.toString() ?? "User"; // For AppBar

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(15.0),
            child: Row(
              children: [
                Center(
                  child: Text(
                    'Chat with $selectedUserName',
                    style: GoogleFonts.quicksand(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Spacer(),
                ElevatedButton(
                  onPressed: () {
                    log("video call");
                    VideoCallScreen(
                      chatRoomId: getChatRoomId(
                        FirebaseAuth.instance.currentUser!.uid,
                        data_map["id"],
                      ),
                      currentUserId: FirebaseAuth.instance.currentUser!.uid,
                      selectedUserId: data_map["id"],
                      currentUserName:
                          FirebaseAuth.instance.currentUser!.displayName!,
                    );
                  },
                  child: Icon(Icons.videocam, size: 25, color: Colors.blue),
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              // FIX 3: Use the safe IDs in the stream
              stream: _chatService.getMessagesStream(
                currentUserId,
                selectedUserId,
              ),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (!snapshot.hasData) {
                  return Center(child: CircularProgressIndicator());
                }

                final messages = snapshot.data!.docs;

                return ListView.builder(
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final msg = messages[index].data() as Map<String, dynamic>;

                    // FIX 4: Correct logic for 'isMe'
                    final isMe = msg['senderId'] == currentUserId;

                    // This is a very basic message bubble
                    return Align(
                      alignment:
                          isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: EdgeInsets.all(8),
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isMe ? Colors.blue : Colors.grey[300],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          msg['text'] ?? '', // Add fallback for text
                          style: TextStyle(
                            color: isMe ? Colors.white : Colors.black,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          // Message Input Row
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(hintText: 'Enter message...'),
                  ),
                ),
                IconButton(icon: Icon(Icons.send), onPressed: _sendMessage),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // This method is unused by your chat UI, but is valid Dart code.
  BarChartGroupData _makeGroupData(int x, double y) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: Colors.purple,
          width: 22,
          borderRadius: BorderRadius.circular(6),
        ),
      ],
    );
  }
}
