import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:google_fonts/google_fonts.dart';
import 'package:teatapp/view/Additional/video_call_screen.dart';
import 'package:teatapp/view/Athelete/chat.dart';

// --- WIDGET RENAMED AND CONVERTED TO STATEFUL ---
class FeedbackTab extends StatefulWidget {
  final Map<String, dynamic> data_map;

  const FeedbackTab({super.key, required this.data_map});

  @override
  State<FeedbackTab> createState() => _FeedbackTabState();
}

class _FeedbackTabState extends State<FeedbackTab> {
  // --- Controllers and Services moved to State class ---
  final ChatService _chatService = ChatService();
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // --- ADDED: dispose() method to prevent memory leaks ---
  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid ?? "";
    final selectedUserId = widget.data_map["id"] ?? "";

    if (currentUserId.isEmpty ||
        selectedUserId.isEmpty ||
        _messageController.text.trim().isEmpty) {
      return;
    }

    _chatService.sendMessage(
      _messageController.text,
      currentUserId,
      selectedUserId,
    );
    _messageController.clear();

    // Auto-scroll to bottom
    _scrollController.animateTo(
      0.0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  // --- ADDED: Dedicated video call function ---
  void _startVideoCall(String currentUserId, String currentUserName) {
    log("video call");
    final selectedUserId = widget.data_map["id"] ?? "";
    if (currentUserId.isEmpty || selectedUserId.isEmpty) return;

    // --- CRITICAL FIX: Use Navigator.push to navigate ---
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => VideoCallScreen(
              // Use the ChatService's method
              chatRoomId: _chatService.getChatRoomId(
                currentUserId,
                selectedUserId,
              ),
              currentUserId: currentUserId,
              selectedUserId: selectedUserId,
              currentUserName: currentUserName,
            ),
      ),
    );
  }

  // --- REMOVED: Redundant getChatRoomId method ---

  @override
  Widget build(BuildContext context) {
    // Get IDs safely once
    final currentUserId = FirebaseAuth.instance.currentUser?.uid ?? "";
    // --- CRITICAL FIX: Get current user name safely ---
    final currentUserName =
        FirebaseAuth.instance.currentUser?.displayName ?? "You";
    final selectedUserId = widget.data_map["id"] ?? "";
    final selectedUserName =
        widget.data_map["Name"]?.toString() ?? "User"; // For AppBar

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5FF),
      // --- ENHANCEMENT: Replaced Padding/Row with a real AppBar ---
      appBar: _buildAppBar(selectedUserName, currentUserId, currentUserName),
      body: Column(
        children: [
          Expanded(child: _buildMessageList(currentUserId, selectedUserId)),
          // --- ENHANCEMENT: Added modern message input area ---
          _buildMessageInputArea(),
        ],
      ),
    );
  }

  /// Builds the AppBar
  PreferredSizeWidget _buildAppBar(
    String title,
    String currentUserId,
    String currentUserName,
  ) {
    return AppBar(
      elevation: 1,
      backgroundColor: Colors.white,
      foregroundColor: Colors.black, // Back arrow color
      title: Text(
        title,
        style: GoogleFonts.quicksand(
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
      ),
      actions: [
        IconButton(
          onPressed: () => _startVideoCall(currentUserId, currentUserName),
          icon: const Icon(Icons.videocam_outlined, color: Colors.deepPurple),
        ),
      ],
    );
  }

  /// Builds the scrollable list of messages
  Widget _buildMessageList(String currentUserId, String selectedUserId) {
    return StreamBuilder<QuerySnapshot>(
      stream: _chatService.getMessagesStream(currentUserId, selectedUserId),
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
          // --- ENHANCEMENT: Reverse list to show new messages at bottom ---
          reverse: true,
          padding: const EdgeInsets.symmetric(vertical: 10),
          itemCount: messages.length,
          itemBuilder: (context, index) {
            final msg = messages[index].data() as Map<String, dynamic>;
            final isMe = msg['senderId'] == currentUserId;
            return _buildMessageItem(msg, isMe);
          },
        );
      },
    );
  }

  /// Builds a single styled message bubble
  Widget _buildMessageItem(Map<String, dynamic> msg, bool isMe) {
    return Container(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Container(
        padding: const EdgeInsets.all(14),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.7,
        ),
        decoration: BoxDecoration(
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

  // --- REMOVED: Unused _makeGroupData method ---
}
