import 'dart:async';
import 'package:flutter/material.dart';

import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// --- Mandatory Global Variable ---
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
    // This is the 8-segment document path
    return _firestore
        .collection('artifacts')
        .doc(_appId)
        .collection('public')
        .doc('data')
        .collection('users')
        .doc(userId)
        .collection('call_status')
        .doc('incoming_call');
  }

  /// (CALLEE) Listens for a call.
  Stream<IncomingCall?> listenForIncomingCalls(String currentUserId) {
    if (currentUserId.isEmpty) {
      return Stream.value(null);
    }
    return _getIncomingCallDoc(currentUserId).snapshots().map((snapshot) {
      if (snapshot.exists && snapshot.data() != null) {
        return IncomingCall.fromMap(snapshot.data() as Map<String, dynamic>);
      }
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

  /// (CALLEE) Deletes the "ring" document.
  Future<void> endCall(String currentUserId) async {
    await _getIncomingCallDoc(currentUserId).delete().catchError((_) {});
  }
}

// ===================================================================
// ⭐️ CORRECTED SignalingService CLASS ⭐️
// ===================================================================

class SignalingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  RTCPeerConnection? _peerConnection;
  MediaStream? _localStream;
  MediaStream? _remoteStream;

  String? _currentChatRoomId;
  bool _isCallCreator = false;

  StreamSubscription? _offerSubscription;
  StreamSubscription? _answerSubscription;
  StreamSubscription? _iceCandidateSubscriptionCaller;
  StreamSubscription? _iceCandidateSubscriptionCallee;

  final Map<String, dynamic> _iceConfig = {
    'iceServers': [
      {'urls': 'stun:stun.l.google.com:19302'},
    ],
  };

  /// Helper to get the path for all call-related signals.
  /// This path is 7 segments (ODD) - it points to a COLLECTION.
  String _getCallRoomPath(String chatRoomId) {
    return '/artifacts/$_appId/public/data/chats/$chatRoomId/call_signals';
  }

  Future<void> _initializePeerConnection() async {
    _localStream = await navigator.mediaDevices.getUserMedia({
      'audio': true,
      'video': {'facingMode': 'user'},
    });

    _peerConnection = await createPeerConnection(_iceConfig, {});

    _localStream!.getTracks().forEach((track) {
      _peerConnection!.addTrack(track, _localStream!);
    });

    _peerConnection!.onIceCandidate = (RTCIceCandidate candidate) {
      _sendIceCandidate(candidate);
    };

    _peerConnection!.onAddStream = (MediaStream stream) {
      _remoteStream = stream;
    };
  }

  Future<void> createOffer(
    String chatRoomId,
    Function(MediaStream) onLocalStream,
  ) async {
    _currentChatRoomId = chatRoomId;
    _isCallCreator = true;

    await _initializePeerConnection();
    onLocalStream(_localStream!);

    _listenForAnswer();
    _listenForIceCandidates('callee');

    RTCSessionDescription offer = await _peerConnection!.createOffer();
    await _peerConnection!.setLocalDescription(offer);

    // This path is 8 segments (EVEN) - a DOCUMENT. This is correct.
    final offerDoc = _firestore.doc('${_getCallRoomPath(chatRoomId)}/offer');
    await offerDoc.set({'type': 'offer', 'sdp': offer.sdp});
  }

  Stream<String?> listenForOffer(String chatRoomId) {
    _currentChatRoomId = chatRoomId;
    _isCallCreator = false;

    // This path is 8 segments (EVEN) - a DOCUMENT. This is correct.
    final offerDocPath = '${_getCallRoomPath(chatRoomId)}/offer';

    return _firestore.doc(offerDocPath).snapshots().map((snapshot) {
      if (snapshot.exists && snapshot.data() != null) {
        return snapshot.data()!['sdp'] as String?;
      }
      return null;
    });
  }

  Future<void> createAnswer(
    String offerSdp,
    Function(MediaStream) onLocalStream,
  ) async {
    await _initializePeerConnection();
    onLocalStream(_localStream!);

    _listenForIceCandidates('caller');

    await _peerConnection!.setRemoteDescription(
      RTCSessionDescription(offerSdp, 'offer'),
    );

    RTCSessionDescription answer = await _peerConnection!.createAnswer();
    await _peerConnection!.setLocalDescription(answer);

    // This path is 8 segments (EVEN) - a DOCUMENT. This is correct.
    final answerDoc = _firestore.doc(
      '${_getCallRoomPath(_currentChatRoomId!)}/answer',
    );
    await answerDoc.set({'type': 'answer', 'sdp': answer.sdp});
  }

  void _listenForAnswer() {
    // This path is 8 segments (EVEN) - a DOCUMENT. This is correct.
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

  void _sendIceCandidate(RTCIceCandidate candidate) {
    if (_currentChatRoomId == null) return;

    String userType = _isCallCreator ? 'caller' : 'callee';

    //
    // ⭐️ FIX: Added '/ice_data/' to the path.
    // This path is now 9 segments (ODD) - a COLLECTION. This is correct.
    //
    final iceColPath =
        '${_getCallRoomPath(_currentChatRoomId!)}/ice_data/${userType}_ice';

    _firestore.collection(iceColPath).add(candidate.toMap());
  }

  void _listenForIceCandidates(String otherUserType) {
    //
    // ⭐️ FIX: Added '/ice_data/' to the path.
    // This path is now 9 segments (ODD) - a COLLECTION. This is correct.
    //
    final iceColPath =
        '${_getCallRoomPath(_currentChatRoomId!)}/ice_data/${otherUserType}_ice';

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

      // ⭐️ FIX: Clean up the correct ICE candidate paths
      final callerIce =
          await _firestore
              .collection('$callRoomPath/ice_data/caller_ice')
              .get();
      for (var doc in callerIce.docs) {
        await doc.reference.delete();
      }
      final calleeIce =
          await _firestore
              .collection('$callRoomPath/ice_data/callee_ice')
              .get();
      for (var doc in calleeIce.docs) {
        await doc.reference.delete();
      }
      // Clean up the parent doc for the ICE collections
      await _firestore
          .doc('$callRoomPath/ice_data')
          .delete()
          .catchError((_) {});
    }
    _currentChatRoomId = null;
    onCallEnded();
  }
}

// ===================================================================
// Your UI WIDGET (No changes needed)
// ===================================================================

class VideoCallScreen extends StatefulWidget {
  final String chatRoomId;
  final String currentUserId;
  final String selectedUserId;
  final String currentUserName;

  const VideoCallScreen({
    Key? key,
    required this.chatRoomId,
    required this.currentUserId,
    required this.selectedUserId,
    required this.currentUserName,
  }) : super(key: key);

  @override
  _VideoCallScreenState createState() => _VideoCallScreenState();
}

class _VideoCallScreenState extends State<VideoCallScreen> {
  final SignalingService _signaling = SignalingService();
  final CallService _callService = CallService();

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

    _offerListener = _signaling.listenForOffer(widget.chatRoomId).listen((
      offer,
    ) {
      if (offer != null && !_inCall) {
        setState(() {
          _isRinging = true;
          _offerSdp = offer;
        });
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
    _callService.endCall(widget.currentUserId);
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
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  void _makeCall() {
    setState(() => _inCall = true);

    _callService.placeCall(
      calleeId: widget.selectedUserId,
      callerId: widget.currentUserId,
      callerName: widget.currentUserName,
      chatRoomId: widget.chatRoomId,
    );

    _signaling.createOffer(widget.chatRoomId, (MediaStream stream) {
      setState(() => _localRenderer.srcObject = stream);
      _listenForRemoteStream();
    });
  }

  void _acceptCall() {
    if (_offerSdp == null) {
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
    _signaling.hangUp(_onCallEnded);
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
    } else if (!_inCall && !_isRinging) {
      return FloatingActionButton(
        heroTag: 'call',
        onPressed: _makeCall,
        backgroundColor: Colors.green,
        child: Icon(Icons.video_call),
      );
    } else if (_isRinging) {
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
    return Container();
  }
}
