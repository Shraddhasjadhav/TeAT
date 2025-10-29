import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';

// --- Mandatory Global Variable ---
const String _appId = 'flutterapp-fca85';
// --- End Mandatory Variable ---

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

/// This service class provides a global stream
/// to listen for incoming calls.
class CallService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Gets the path to the user's personal "incoming call" document.
  DocumentReference _getIncomingCallDoc(String userId) {
    return _firestore.doc(
      '/artifacts/$_appId/public/data/users/$userId/incoming_call',
    );
  }

  /// (CALLEE) Listens for a call.
  /// You should start this listener when the user logs in.
  Stream<IncomingCall?> listenForIncomingCalls(String currentUserId) {
    return _getIncomingCallDoc(currentUserId).snapshots().map((snapshot) {
      if (snapshot.exists && snapshot.data() != null) {
        // A call is ringing!
        return IncomingCall.fromMap(snapshot.data() as Map<String, dynamic>);
      }
      // No call.
      return null;
    });
  }

  /// (CALLER) Writes the "ring" document to the callee's user doc.
  Future<void> placeCall({
    required String calleeId,
    required String callerId,
    required String callerName,
    required String chatRoomId,
  }) async {
    await _getIncomingCallDoc(calleeId).set({
      'callerId': callerId,
      'callerName': callerName,
      'chatRoomId': chatRoomId,
    });
  }

  /// (CALLEE) Deletes the "ring" document when the call is
  /// accepted or declined.
  Future<void> endCall(String currentUserId) async {
    await _getIncomingCallDoc(currentUserId).delete().catchError((_) {});
  }
}
