import 'dart:async';
import 'package:flutter/material.dart';

import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// --- Mandatory Global Variable (Same as your chat logic) ---
const String _appId = 'flutterapp-fca85';
// --- End Mandatory Variable ---

// ===================================================================
// CORRECTED CallService CLASS
// ===================================================================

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
    //
    // ⭐️ THIS IS THE FIX ⭐️
    // It builds a valid 8-segment (even) path to a DOCUMENT.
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

// ===================================================================
// END OF CORRECTED CLASSES
// ===================================================================

/// This service class encapsulates all the WebRTC and Firebase
/// signaling logic, keeping your UI widgets clean.
class SignalingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // WebRTC-specific objects
  RTCPeerConnection? _peerConnection;
  MediaStream? _localStream;
  MediaStream? _remoteStream;

  // Track the current call state
  String? _currentChatRoomId;
  bool _isCallCreator = false;

  // Stream subscriptions to manage Firebase listeners
  StreamSubscription? _offerSubscription;
  StreamSubscription? _answerSubscription;
  StreamSubscription? _iceCandidateSubscriptionCaller;
  StreamSubscription? _iceCandidateSubscriptionCallee;

  // STUN server configuration
  final Map<String, dynamic> _iceConfig = {
    'iceServers': [
      {'urls': 'stun:stun.l.google.com:19302'},
    ],
  };

  /// Helper to get the path for all call-related signals.
  String _getCallRoomPath(String chatRoomId) {
    return '/artifacts/$_appId/public/data/chats/$chatRoomId/call_signals';
  }

  /// 1. Initialize the WebRTC connection
  Future<void> _initializePeerConnection() async {
    // 1a. Get local video/audio stream
    _localStream = await navigator.mediaDevices.getUserMedia({
      'audio': true,
      'video': {'facingMode': 'user'},
    });

    // 1b. Create the peer connection object
    _peerConnection = await createPeerConnection(_iceConfig, {});

    // 1c. Add local tracks to the connection
    _localStream!.getTracks().forEach((track) {
      _peerConnection!.addTrack(track, _localStream!);
    });

    // 1d. Set up listeners for connection events
    _peerConnection!.onIceCandidate = (RTCIceCandidate candidate) {
      _sendIceCandidate(candidate);
    };

    _peerConnection!.onAddStream = (MediaStream stream) {
      _remoteStream = stream;
    };
  }

  /// 2. (CALLER) Create and send a video call offer
  Future<void> createOffer(
    String chatRoomId,
    Function(MediaStream) onLocalStream,
  ) async {
    _currentChatRoomId = chatRoomId;
    _isCallCreator = true; // We are the caller

    await _initializePeerConnection();
    onLocalStream(_localStream!); // Show local video on UI

    _listenForAnswer();
    _listenForIceCandidates('callee');

    RTCSessionDescription offer = await _peerConnection!.createOffer();
    await _peerConnection!.setLocalDescription(offer);

    final offerDoc = _firestore.doc('${_getCallRoomPath(chatRoomId)}/offer');
    await offerDoc.set({'type': 'offer', 'sdp': offer.sdp});
  }

  /// 3. (CALLEE) Listen for an incoming offer
  Stream<String?> listenForOffer(String chatRoomId) {
    _currentChatRoomId = chatRoomId;
    _isCallCreator = false; // We are the callee

    final offerDocPath = '${_getCallRoomPath(chatRoomId)}/offer';

    return _firestore.doc(offerDocPath).snapshots().map((snapshot) {
      if (snapshot.exists && snapshot.data() != null) {
        return snapshot.data()!['sdp'] as String?;
      }
      return null;
    });
  }

  /// 4. (CALLEE) Create and send an answer
  Future<void> createAnswer(
    String offerSdp,
    Function(MediaStream) onLocalStream,
  ) async {
    await _initializePeerConnection();
    onLocalStream(_localStream!); // Show local video on UI

    _listenForIceCandidates('caller');

    await _peerConnection!.setRemoteDescription(
      RTCSessionDescription(offerSdp, 'offer'),
    );

    RTCSessionDescription answer = await _peerConnection!.createAnswer();
    await _peerConnection!.setLocalDescription(answer);

    final answerDoc = _firestore.doc(
      '${_getCallRoomPath(_currentChatRoomId!)}/answer',
    );
    await answerDoc.set({'type': 'answer', 'sdp': answer.sdp});
  }

  /// 5. (CALLER) Listen for the callee's answer
  void _listenForAnswer() {
    final answerDocPath = '${_getCallRoomPath(_currentChatRoomId!)}/answer';
    _answerSubscription = _firestore.doc(answerDocPath).snapshots().listen((
      snapshot,
    ) async {
      if (snapshot.exists && snapshot.data() != null) {
        final data = snapshot.data()!;
        await _peerConnection!.setRemoteDescription(
          RTCSessionDescription(data['sdp'], 'answer'),
        );
      }
    });
  }

  /// 6. (BOTH) Send a single ICE candidate to Firebase
  void _sendIceCandidate(RTCIceCandidate candidate) {
    if (_currentChatRoomId == null) return;

    String userType = _isCallCreator ? 'caller' : 'callee';
    final iceColPath =
        '${_getCallRoomPath(_currentChatRoomId!)}/${userType}_ice';

    _firestore.collection(iceColPath).add(candidate.toMap());
  }

  /// 7. (BOTH) Listen for ICE candidates from the other user
  void _listenForIceCandidates(String otherUserType) {
    final iceColPath =
        '${_getCallRoomPath(_currentChatRoomId!)}/${otherUserType}_ice';

    final sub = _firestore.collection(iceColPath).snapshots().listen((
      snapshot,
    ) {
      snapshot.docChanges.forEach((change) {
        if (change.type == DocumentChangeType.added) {
          final data = change.doc.data()!;
          _peerConnection!.addCandidate(
            RTCIceCandidate(
              data['candidate'],
              data['sdpMid'],
              data['sdpMLineIndex'],
            ),
          );
        }
      });
    });

    if (otherUserType == 'caller') {
      _iceCandidateSubscriptionCaller = sub;
    } else {
      _iceCandidateSubscriptionCallee = sub;
    }
  }

  /// 8. (BOTH) Hang up the call and clean up resources
  Future<void> hangUp(Function() onCallEnded) async {
    _localStream?.getTracks().forEach((track) => track.stop());
    _localStream?.dispose();
    _localStream = null;

    _remoteStream?.dispose();
    _remoteStream = null;

    await _peerConnection?.close();
    _peerConnection = null;

    await _offerSubscription?.cancel();
    await _answerSubscription?.cancel();
    await _iceCandidateSubscriptionCaller?.cancel();
    await _iceCandidateSubscriptionCallee?.cancel();

    if (_currentChatRoomId != null) {
      final callRoomPath = _getCallRoomPath(_currentChatRoomId!);
      await _firestore.doc('$callRoomPath/offer').delete().catchError((_) {});
      await _firestore.doc('$callRoomPath/answer').delete().catchError((_) {});

      final callerIce =
          await _firestore.collection('$callRoomPath/caller_ice').get();
      for (var doc in callerIce.docs) {
        await doc.reference.delete();
      }
      final calleeIce =
          await _firestore.collection('$callRoomPath/callee_ice').get();
      for (var doc in calleeIce.docs) {
        await doc.reference.delete();
      }
    }
    _currentChatRoomId = null;
    onCallEnded();
  }
}

/// --- EXAMPLE UI WIDGET ---
class VideoCallScreen extends StatefulWidget {
  final String chatRoomId;
  final String currentUserId;
  final String selectedUserId;
  final String currentUserName; // <-- ADD THIS

  const VideoCallScreen({
    Key? key,
    required this.chatRoomId,
    required this.currentUserId,
    required this.selectedUserId,
    required this.currentUserName, // <-- ADD THIS
  }) : super(key: key);

  @override
  _VideoCallScreenState createState() => _VideoCallScreenState();
}

class _VideoCallScreenState extends State<VideoCallScreen> {
  final SignalingService _signaling = SignalingService();
  final CallService _callService = CallService(); // <-- ADD THIS

  final RTCVideoRenderer _localRenderer = RTCVideoRenderer();
  final RTCVideoRenderer _remoteRenderer = RTCVideoRenderer();

  bool _inCall = false;
  bool _isRinging = false;
  String? _offerSdp;
  StreamSubscription? _offerListener;

  @override
  void initState() {
    super.initState();
    _localRenderer.initialize();
    _remoteRenderer.initialize();

    // Start listening for the "offer" in the chat room
    // This is how we know to "accept" the call
    _offerListener = _signaling.listenForOffer(widget.chatRoomId).listen((
      offer,
    ) {
      if (offer != null && !_inCall) {
        // If we are here, it means we "accepted" from the
        // IncomingCallScreen, and the offer is ready.
        setState(() {
          _isRinging = true; // Use this to show "connecting"
          _offerSdp = offer;
        });
        // Automatically accept the call
        _acceptCall();
      }
    });
  }

  @override
  void dispose() {
    _offerListener?.cancel();
    _localRenderer.dispose();
    _remoteRenderer.dispose();
    _signaling.hangUp(() {});
    _callService.endCall(
      widget.currentUserId,
    ); // Clean up call doc just in case
    super.dispose();
  }

  void _onCallEnded() {
    setState(() {
      _inCall = false;
      _isRinging = false;
      _offerSdp = null;
      _localRenderer.srcObject = null;
      _remoteRenderer.srcObject = null;
    });
    // After hanging up, close the screen
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  // --- UI Action Methods ---
  void _makeCall() {
    setState(() => _inCall = true);

    // 1. (NEW) Place the call using the CallService
    // This creates the "ring" document for the other user
    _callService.placeCall(
      calleeId: widget.selectedUserId,
      callerId: widget.currentUserId,
      callerName: widget.currentUserName, // Pass your name
      chatRoomId: widget.chatRoomId,
    );

    // 2. (EXISTING) Create the offer in the chat room
    _signaling.createOffer(widget.chatRoomId, (MediaStream stream) {
      setState(() => _localRenderer.srcObject = stream);
      _listenForRemoteStream();
    });
  }

  void _acceptCall() {
    if (_offerSdp == null) {
      // This shouldn't happen if logic is correct
      return;
    }
    setState(() {
      _inCall = true;
      _isRinging = false;
    });
    _signaling.createAnswer(_offerSdp!, (MediaStream stream) {
      setState(() => _localRenderer.srcObject = stream);
      _listenForRemoteStream();
    });
  }

  void _hangUp() {
    // End the call for both users
    _signaling.hangUp(_onCallEnded);
    // Delete the "ring" document for the other user
    _callService.endCall(widget.selectedUserId);
  }

  void _listenForRemoteStream() {
    Timer.periodic(Duration(seconds: 1), (timer) {
      if (!_inCall) {
        timer.cancel();
      }
      if (_signaling._remoteStream != null) {
        setState(() => _remoteRenderer.srcObject = _signaling._remoteStream);
        timer.cancel();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_inCall ? 'In Call' : 'Connecting...'),
        backgroundColor: _inCall ? Colors.red : Colors.blue,
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Container(
              color: Colors.black87,
              child:
                  _inCall
                      ? RTCVideoView(
                        _remoteRenderer,
                        objectFit:
                            RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
                      )
                      : Center(
                        child: Text(
                          'Connecting...',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
            ),
          ),
          Positioned(
            right: 20,
            top: 20,
            width: 120,
            height: 180,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black,
                border: Border.all(color: Colors.white, width: 2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: RTCVideoView(
                  _localRenderer,
                  mirror: true,
                  objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
                ),
              ),
            ),
          ),
          Positioned(bottom: 30, left: 0, right: 0, child: _buildControls()),
        ],
      ),
    );
  }

  Widget _buildControls() {
    // If we are in a call, only show hangup
    if (_inCall) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FloatingActionButton(
            heroTag: 'hangup',
            onPressed: _hangUp,
            backgroundColor: Colors.red,
            child: Icon(Icons.call_end),
          ),
        ],
      );
    }
    // If we are not in a call and not ringing, we are the caller.
    // We show the "make call" button.
    else if (!_inCall && !_isRinging) {
      // This button will only be visible for a moment
      // before the call starts connecting
      return FloatingActionButton(
        heroTag: 'call',
        onPressed: _makeCall,
        backgroundColor: Colors.green,
        child: Icon(Icons.video_call),
      );
    }
    // If we are ringing (i.e., we accepted and are connecting),
    // show the hangup button.
    else if (_isRinging) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FloatingActionButton(
            heroTag: 'hangup_connecting',
            onPressed: _hangUp,
            backgroundColor: Colors.red,
            child: Icon(Icons.call_end),
          ),
        ],
      );
    }
    // Default case, should not be reached
    return Container();
  }
}
