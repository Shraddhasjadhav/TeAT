import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Import your existing service and the video call screen
import 'package:teatapp/view/Additional/video_call_screen.dart';
import 'package:teatapp/view/Coach/tabs/feedback_tab.dart';
// Assuming your ChatService is in 'chat_service.dart'

import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:firebase_auth/firebase_auth.dart';

import 'package:flutter/material.dart';

import 'package:google_fonts/google_fonts.dart';

import 'package:teatapp/view/Additional/video_call_screen.dart';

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

class ChatPage extends StatefulWidget {
  final Map<String, dynamic>
  data; // User data for the person you're chatting with
  final String selectedUserId;
  final String currentUserId;
  final String currentUserName; // Pass the current user's name

  const ChatPage({
    super.key,
    required this.data,
    required this.selectedUserId,
    required this.currentUserId,
    required this.currentUserName,
  });

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final ChatService _chatService = ChatService();
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    // 1. ✨ Disposing the controller is crucial for a StatefulWidget
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    if (_messageController.text.trim().isNotEmpty) {
      _chatService.sendMessage(
        _messageController.text,
        widget.currentUserId,
        widget.selectedUserId,
      );
      _messageController.clear();

      // Animate to the bottom when a new message is sent
      _scrollController.animateTo(
        0.0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  // 2. ✨ CRITICAL BUG FIX: You must use Navigator.push to show a new screen.
  // Simply creating an instance of VideoCallScreen() does nothing.
  void _startVideoCall() {
    log("Starting video call...");
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => VideoCallScreen(
              chatRoomId: _chatService.getChatRoomId(
                widget.currentUserId,
                widget.selectedUserId,
              ),
              currentUserId: widget.currentUserId,
              selectedUserId: widget.selectedUserId,
              // Pass the current user's name, which you'll need to get
              currentUserName: widget.currentUserName,
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5FF), // Match your app's theme
      // 3. ✨ A proper AppBar is cleaner than a custom top-padded Row
      appBar: _buildAppBar(),
      body: Column(
        children: [
          // 4. ✨ Expanded StreamBuilder to fill the space
          Expanded(child: _buildMessageList()),
          // 5. ✨ A dedicated, styled input area
          _buildMessageInputArea(),
        ],
      ),
    );
  }

  /// Builds a clean, modern AppBar
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      elevation: 1,
      backgroundColor: Colors.white,
      foregroundColor: Colors.black, // Controls back arrow color
      title: Text(
        widget.data["Name"] ?? "Chat", // Get name from passed-in data
        style: GoogleFonts.quicksand(
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
      ),
      actions: [
        // Cleaner video call button
        IconButton(
          onPressed: _startVideoCall,
          icon: const Icon(Icons.videocam_outlined, color: Colors.deepPurple),
        ),
      ],
    );
  }

  /// Builds the scrollable list of messages
  Widget _buildMessageList() {
    return StreamBuilder<QuerySnapshot>(
      // 6. ✨ Order by timestamp DESCENDING and set reverse: true
      // This makes the list start at the bottom, which is standard for chats
      stream: _chatService.getMessagesStream(
        widget.currentUserId,
        widget.selectedUserId,
      ),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final messages = snapshot.data!.docs;
        if (messages.isEmpty) {
          return Center(
            child: Text(
              "Say hi! 👋",
              style: GoogleFonts.quicksand(fontSize: 18, color: Colors.grey),
            ),
          );
        }

        return ListView.builder(
          controller: _scrollController,
          // 7. ✨ Start list from the bottom
          reverse: true,
          padding: const EdgeInsets.symmetric(vertical: 10),
          itemCount: messages.length,
          itemBuilder: (context, index) {
            return _buildMessageItem(messages[index]);
          },
        );
      },
    );
  }

  /// Builds a single message bubble
  Widget _buildMessageItem(DocumentSnapshot doc) {
    final msg = doc.data() as Map<String, dynamic>;
    final bool isMe = msg['senderId'] == widget.currentUserId;

    // 8. ✨ Use Alignment in a simple Container for cleaner layout
    return Container(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Container(
        padding: const EdgeInsets.all(14),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.7,
        ),
        decoration: BoxDecoration(
          // 9. ✨ Better colors and bubble-like border radius
          color: isMe ? Colors.deepPurple : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isMe ? 16 : 0),
            bottomRight: Radius.circular(isMe ? 0 : 16),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 1,
              blurRadius: 3,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          msg['text'] ?? '',
          style: GoogleFonts.quicksand(
            color: isMe ? Colors.white : Colors.black87,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  /// Builds the text input field at the bottom
  Widget _buildMessageInputArea() {
    // 10. ✨ This container "floats" the input field at the bottom
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 10.0),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 5,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(30),
                ),
                child: TextField(
                  controller: _messageController,
                  // 11. ✨ Better styling for the input field
                  decoration: InputDecoration(
                    hintText: 'Type a message...',
                    hintStyle: GoogleFonts.quicksand(color: Colors.grey[600]),
                    border: InputBorder.none,
                  ),
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            // 12. ✨ Styled send button
            FloatingActionButton(
              onPressed: _sendMessage,
              mini: true,
              backgroundColor: Colors.deepPurple,
              elevation: 0,
              child: const Icon(Icons.send, color: Colors.white, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}
