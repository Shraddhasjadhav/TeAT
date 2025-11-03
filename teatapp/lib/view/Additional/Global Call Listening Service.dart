import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart'; // Make sure this is imported

// --- 1. The constant variable ---
const String _appId = 'flutterapp-fca85';

/// Represents an incoming call.
class IncomingCall {
  final String callerId;
  final String callerName;
  final String chatRoomId;

  IncomingCall({
    required this.callerId,
    required this.callerName,
    required this.chatRoomId,
  });

  factory IncomingCall.fromMap(Map<String, dynamic> data) {
    return IncomingCall(
      callerId: data['callerId'] ?? '',
      callerName: data['callerName'] ?? 'Unknown Caller',
      chatRoomId: data['chatRoomId'] ?? '',
    );
  }
}

// --- 2. The fully corrected CallService class ---
class CallService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Gets the path to the user's personal "incoming call" document.
  DocumentReference _getIncomingCallDoc(String userId) {
    //
    // ⭐️ THIS IS THE FIX ⭐️
    // It builds a valid 8-segment path to a DOCUMENT.
    //
    return _firestore
        .collection('artifacts')
        .doc(_appId)
        .collection('public')
        .doc('data')
        .collection('users')
        .doc(userId)
        .collection('call_status') // ⬅️ This segment was missing
        .doc('incoming_call'); // ⬅️ This is the document
  }

  /// (CALLEE) Listens for a call.
  Stream<IncomingCall?> listenForIncomingCalls(String currentUserId) {
    //
    // ⭐️ SAFETY CHECK ⭐️
    // This stops the error if the userId is empty.
    //
    if (currentUserId.isEmpty) {
      return Stream.value(null);
    }

    // This call is now safe
    return _getIncomingCallDoc(currentUserId).snapshots().map((snapshot) {
      if (snapshot.exists && snapshot.data() != null) {
        return IncomingCall.fromMap(snapshot.data() as Map<String, dynamic>);
      }
      return null; // No call
    });
  }

  /// (CALLER) Writes the "ring" document to the callee's user doc.
  Future<void> placeCall({
    required String calleeId,
    required String callerId,
    required String callerName,
    required String chatRoomId,
  }) async {
    // This now works because the path is correct
    await _getIncomingCallDoc(calleeId).set({
      'callerId': callerId,
      'callerName': callerName,
      'chatRoomId': chatRoomId,
    });
  }

  /// (CALLEE) Deletes the "ring" document.
  Future<void> endCall(String currentUserId) async {
    // This now works because the path is correct
    await _getIncomingCallDoc(currentUserId).delete().catchError((_) {});
  }
}

// ---
//
// Your other classes in this file (like IncomingCallScreen)
// should remain below this.
//
// ---
