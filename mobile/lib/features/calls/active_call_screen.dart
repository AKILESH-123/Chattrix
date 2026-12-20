import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import '../../core/models/user_model.dart';
import '../../core/services/api_service.dart';
import '../../core/services/socket_service.dart';
import 'call_manager.dart';

class ActiveCallScreen extends StatefulWidget {
  final dynamic callId;
  final UserModel targetUser;
  final String callType; // 'VOICE' or 'VIDEO'
  final bool isCaller;
  final dynamic initialSdpOffer;

  const ActiveCallScreen({
    super.key,
    required this.callId,
    required this.targetUser,
    required this.callType,
    required this.isCaller,
    this.initialSdpOffer,
  });

  @override
  State<ActiveCallScreen> createState() => _ActiveCallScreenState();
}

class _ActiveCallScreenState extends State<ActiveCallScreen> {
  final _localRenderer = RTCVideoRenderer();
  final _remoteRenderer = RTCVideoRenderer();
  RTCPeerConnection? _peerConnection;
  MediaStream? _localStream;

  bool _isMuted = false;
  bool _isVideoOff = false;
  bool _isSpeakerOn = false;
  bool _isFrontCamera = true;
  String _callStatus = 'Connecting...';
  String _connectionQuality = 'Good';
  int _callDurationSeconds = 0;
  Timer? _durationTimer;
  Timer? _callTimeoutTimer;
  StreamSubscription? _socketCallSub;
  bool _isCallEnded = false;

  final List<RTCIceCandidate> _pendingIceCandidates = [];
  bool _remoteDescriptionSet = false;

  @override
  void initState() {
    super.initState();
    CallManager().setCallActive(true);
    _initRenderers();
    _setupSocketListeners();
    _startCall();
  }

  Future<void> _initRenderers() async {
    await _localRenderer.initialize();
    await _remoteRenderer.initialize();
  }

  void _setupSocketListeners() {
    _socketCallSub = SocketService().onCallEvent.listen((event) {
      if (!mounted) return;
      final type = event['type'];
      final eventCallId = event['callId'];

      if (eventCallId != null && eventCallId.toString() == widget.callId.toString()) {
        if (type == 'answered') {
          _handleAnswer(event['sdpAnswer']);
        } else if (type == 'ice-candidate') {
          _handleRemoteCandidate(event['candidate']);
        } else if (type == 'rejected') {
          _handleCallTerminated(
            statusText: event['reason'] == 'busy' ? 'User is busy' : 'Call declined',
            serverStatus: 'REJECTED',
          );
        } else if (type == 'busy') {
          _handleCallTerminated(
            statusText: 'User is busy on another call',
            serverStatus: 'BUSY',
          );
        } else if (type == 'cancelled') {
          _handleCallTerminated(
            statusText: 'Call cancelled',
            serverStatus: 'CANCELLED',
          );
        } else if (type == 'timeout') {
          _handleCallTerminated(
            statusText: 'Call timed out',
            serverStatus: 'MISSED',
          );
        } else if (type == 'ended') {
          _handleCallTerminated(
            statusText: 'Call ended',
            serverStatus: 'ENDED',
          );
        } else if (type == 'blocked') {
          _handleCallTerminated(
            statusText: 'Call blocked',
            serverStatus: 'REJECTED',
          );
        } else if (type == 'error') {
          _handleCallTerminated(
            statusText: event['message'] ?? 'Call error',
            serverStatus: 'FAILED',
          );
        }
      }
    });
  }

  Future<void> _startCall() async {
    setState(() {
      _callStatus = widget.isCaller ? 'Ringing...' : 'Connecting...';
    });

    if (widget.isCaller) {
      // 45 seconds timeout if receiver doesn't answer
      _callTimeoutTimer = Timer(const Duration(seconds: 45), () {
        SocketService().socket?.emit('call:timeout', {
          'callId': widget.callId,
          'receiverId': widget.targetUser.id,
        });
        _handleCallTerminated(statusText: 'No answer', serverStatus: 'MISSED');
      });
    }

    try {
      // Fetch dynamic STUN/TURN servers from backend
      List<Map<String, dynamic>> iceServers = [
        {'urls': 'stun:stun.l.google.com:19302'},
        {'urls': 'stun:stun1.l.google.com:19302'},
      ];

      try {
        final iceRes = await ApiService().getIceServers();
        if (iceRes.data != null && iceRes.data['data']?['iceServers'] != null) {
          final fetched = List<Map<String, dynamic>>.from(iceRes.data['data']['iceServers']);
          if (fetched.isNotEmpty) iceServers = fetched;
        }
      } catch (_) {}

      final configuration = <String, dynamic>{
        'iceServers': iceServers,
        'sdpSemantics': 'unified-plan',
      };

      _peerConnection = await createPeerConnection(configuration);

      // WebRTC Connection State Listener
      _peerConnection!.onConnectionState = (RTCPeerConnectionState state) {
        if (!mounted) return;
        switch (state) {
          case RTCPeerConnectionState.RTCPeerConnectionStateConnected:
            setState(() {
              _callStatus = 'Connected';
              _connectionQuality = 'Excellent';
            });
            break;
          case RTCPeerConnectionState.RTCPeerConnectionStateConnecting:
            setState(() => _connectionQuality = 'Connecting');
            break;
          case RTCPeerConnectionState.RTCPeerConnectionStateDisconnected:
            setState(() {
              _connectionQuality = 'Reconnecting...';
              _callStatus = 'Reconnecting...';
            });
            break;
          case RTCPeerConnectionState.RTCPeerConnectionStateFailed:
            _peerConnection?.restartIce();
            setState(() => _connectionQuality = 'Poor');
            break;
          case RTCPeerConnectionState.RTCPeerConnectionStateClosed:
            break;
          default:
            break;
        }
      };

      // ICE Connection State Listener
      _peerConnection!.onIceConnectionState = (RTCIceConnectionState state) {
        if (!mounted) return;
        if (state == RTCIceConnectionState.RTCIceConnectionStateConnected ||
            state == RTCIceConnectionState.RTCIceConnectionStateCompleted) {
          setState(() {
            _callStatus = 'Connected';
            _startTimer();
          });
        } else if (state == RTCIceConnectionState.RTCIceConnectionStateFailed) {
          _peerConnection?.restartIce();
        }
      };

      // Local Media Constraints
      final mediaConstraints = <String, dynamic>{
        'audio': {
          'echoCancellation': true,
          'noiseSuppression': true,
          'autoGainControl': true,
        },
        'video': widget.callType == 'VIDEO'
            ? {
                'facingMode': 'user',
                'mandatory': {
                  'minWidth': '640',
                  'minHeight': '480',
                  'minFrameRate': '30',
                },
              }
            : false,
      };

      _localStream = await navigator.mediaDevices.getUserMedia(mediaConstraints);
      _localRenderer.srcObject = _localStream;

      // Add tracks to PeerConnection
      _localStream!.getTracks().forEach((track) {
        _peerConnection!.addTrack(track, _localStream!);
      });

      // Handle Remote Tracks
      _peerConnection!.onTrack = (RTCTrackEvent event) {
        if (event.streams.isNotEmpty && mounted) {
          setState(() {
            _remoteRenderer.srcObject = event.streams[0];
            _callStatus = 'Connected';
            _startTimer();
          });
        }
      };

      // Candidate exchange
      _peerConnection!.onIceCandidate = (candidate) {
        SocketService().socket?.emit('call:ice-candidate', {
          'targetUserId': widget.targetUser.id,
          'candidate': candidate.toMap(),
          'callId': widget.callId,
        });
      };

      // If CALLER: create & send offer
      if (widget.isCaller) {
        final offer = await _peerConnection!.createOffer({
          'offerToReceiveAudio': 1,
          'offerToReceiveVideo': widget.callType == 'VIDEO' ? 1 : 0,
        });
        await _peerConnection!.setLocalDescription(offer);

        SocketService().socket?.emit('call:initiate', {
          'receiverId': widget.targetUser.id,
          'callType': widget.callType,
          'callId': widget.callId,
          'sdpOffer': offer.toMap(),
        });
      } else if (widget.initialSdpOffer != null) {
        // If RECEIVER: set remote offer and send answer
        await _handleInitialOffer(widget.initialSdpOffer);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _callStatus = 'Connection error: $e');
      }
    }
  }

  Future<void> _handleInitialOffer(dynamic sdpOffer) async {
    try {
      final sdpMap = sdpOffer is Map ? Map<String, dynamic>.from(sdpOffer) : {};
      final desc = RTCSessionDescription(sdpMap['sdp'], sdpMap['type']);
      await _peerConnection!.setRemoteDescription(desc);
      _remoteDescriptionSet = true;
      _drainPendingIceCandidates();

      final answer = await _peerConnection!.createAnswer({
        'offerToReceiveAudio': 1,
        'offerToReceiveVideo': widget.callType == 'VIDEO' ? 1 : 0,
      });
      await _peerConnection!.setLocalDescription(answer);

      SocketService().socket?.emit('call:accept', {
        'callId': widget.callId,
        'callerId': widget.targetUser.id,
        'sdpAnswer': answer.toMap(),
      });

      setState(() => _callStatus = 'Connecting...');
    } catch (e) {
      debugPrint('[handleInitialOffer error] $e');
    }
  }

  Future<void> _handleAnswer(dynamic sdpAnswer) async {
    _callTimeoutTimer?.cancel();
    if (_peerConnection == null) return;

    try {
      final sdpMap = sdpAnswer is Map ? Map<String, dynamic>.from(sdpAnswer) : {};
      final desc = RTCSessionDescription(sdpMap['sdp'], sdpMap['type']);
      await _peerConnection!.setRemoteDescription(desc);
      _remoteDescriptionSet = true;
      _drainPendingIceCandidates();

      setState(() {
        _callStatus = 'Connected';
        _startTimer();
      });
    } catch (e) {
      debugPrint('[handleAnswer error] $e');
    }
  }

  Future<void> _handleRemoteCandidate(dynamic candidateData) async {
    if (candidateData == null) return;
    final cMap = candidateData is Map ? Map<String, dynamic>.from(candidateData) : {};
    final candidate = RTCIceCandidate(
      cMap['candidate'],
      cMap['sdpMid'],
      cMap['sdpMLineIndex'],
    );

    if (_remoteDescriptionSet && _peerConnection != null) {
      try {
        await _peerConnection!.addCandidate(candidate);
      } catch (e) {
        debugPrint('[addCandidate error] $e');
      }
    } else {
      _pendingIceCandidates.add(candidate);
    }
  }

  void _drainPendingIceCandidates() async {
    if (_peerConnection == null) return;
    for (final c in _pendingIceCandidates) {
      try {
        await _peerConnection!.addCandidate(c);
      } catch (e) {
        debugPrint('[drain candidate error] $e');
      }
    }
    _pendingIceCandidates.clear();
  }

  void _startTimer() {
    if (_durationTimer != null && _durationTimer!.isActive) return;
    _durationTimer?.cancel();
    _durationTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) setState(() => _callDurationSeconds++);
    });
  }

  void _toggleMute() {
    if (_localStream != null) {
      final audioTracks = _localStream!.getAudioTracks();
      if (audioTracks.isNotEmpty) {
        final nextState = !audioTracks[0].enabled;
        audioTracks[0].enabled = nextState;
        setState(() => _isMuted = !nextState);
      }
    }
  }

  void _toggleVideo() {
    if (_localStream != null) {
      final videoTracks = _localStream!.getVideoTracks();
      if (videoTracks.isNotEmpty) {
        final nextState = !videoTracks[0].enabled;
        videoTracks[0].enabled = nextState;
        setState(() => _isVideoOff = !nextState);
      }
    }
  }

  void _toggleSpeaker() {
    if (_localStream != null) {
      _isSpeakerOn = !_isSpeakerOn;
      _localStream!.getAudioTracks().forEach((track) {
        track.enableSpeakerphone(_isSpeakerOn);
      });
      setState(() {});
    }
  }

  void _switchCamera() async {
    if (_localStream != null && widget.callType == 'VIDEO') {
      final videoTracks = _localStream!.getVideoTracks();
      if (videoTracks.isNotEmpty) {
        await Helper.switchCamera(videoTracks[0]);
        setState(() => _isFrontCamera = !_isFrontCamera);
      }
    }
  }

  void _handleCallTerminated({required String statusText, required String serverStatus}) {
    if (_isCallEnded) return;
    _isCallEnded = true;
    _durationTimer?.cancel();
    _callTimeoutTimer?.cancel();

    if (mounted) {
      setState(() => _callStatus = statusText);
    }

    Future.delayed(const Duration(milliseconds: 1500), () {
      _cleanup();
      if (mounted) Navigator.of(context).pop();
    });
  }

  Future<void> _endCall() async {
    if (_isCallEnded) return;
    _isCallEnded = true;
    _durationTimer?.cancel();
    _callTimeoutTimer?.cancel();

    if (widget.isCaller && _callDurationSeconds == 0 && _callStatus.contains('Ringing')) {
      SocketService().socket?.emit('call:cancel', {
        'callId': widget.callId,
        'receiverId': widget.targetUser.id,
      });
      await ApiService().updateCallStatus(
        widget.callId,
        'CANCELLED',
        duration: 0,
        endReason: 'caller_cancelled',
      );
    } else {
      SocketService().socket?.emit('call:end', {
        'callId': widget.callId,
        'targetUserId': widget.targetUser.id,
        'duration': _callDurationSeconds,
        'endReason': 'normal',
      });
      await ApiService().updateCallStatus(
        widget.callId,
        'ENDED',
        duration: _callDurationSeconds,
        endReason: 'normal',
      );
    }

    _cleanup();
    if (mounted) Navigator.of(context).pop();
  }

  void _cleanup() {
    CallManager().setCallActive(false);
    _socketCallSub?.cancel();
    _durationTimer?.cancel();
    _callTimeoutTimer?.cancel();

    try {
      _localStream?.getTracks().forEach((track) => track.stop());
      _localStream?.dispose();
      _peerConnection?.close();
      _localRenderer.dispose();
      _remoteRenderer.dispose();
    } catch (_) {}
  }

  @override
  void dispose() {
    _cleanup();
    super.dispose();
  }

  String _formatDuration(int seconds) {
    final mins = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    final isVideo = widget.callType == 'VIDEO';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _endCall();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF0F172A),
        body: SafeArea(
          child: Stack(
            children: [
              // 1. Background Video or Voice Gradient
              if (isVideo && _remoteRenderer.srcObject != null)
                Positioned.fill(
                  child: RTCVideoView(
                    _remoteRenderer,
                    objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
                  ),
                )
              else
                Positioned.fill(
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF1E1B4B), Color(0xFF0F172A), Color(0xFF020617)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Contact Profile Photo
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0xFF7C3AED).withValues(alpha: 0.6),
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF7C3AED).withValues(alpha: 0.25),
                                  blurRadius: 30,
                                  spreadRadius: 4,
                                ),
                              ],
                            ),
                            child: CircleAvatar(
                              radius: 56,
                              backgroundColor: const Color(0xFF312E81),
                              backgroundImage: (widget.targetUser.profileImage != null &&
                                      widget.targetUser.profileImage!.isNotEmpty)
                                  ? NetworkImage(widget.targetUser.profileImage!)
                                  : null,
                              child: (widget.targetUser.profileImage == null ||
                                      widget.targetUser.profileImage!.isEmpty)
                                  ? const Icon(Icons.person_rounded, size: 64, color: Colors.white)
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Contact Name
                          Text(
                            widget.targetUser.fullName ?? 'Chattrix User',
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 6),

                          // Contact Email
                          Text(
                            widget.targetUser.email,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF94A3B8),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Calling Status / Duration Counter
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.black26,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.white12),
                            ),
                            child: Text(
                              _callDurationSeconds > 0
                                  ? _formatDuration(_callDurationSeconds)
                                  : _callStatus,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: _callDurationSeconds > 0
                                    ? const Color(0xFF34D399)
                                    : const Color(0xFFA78BFA),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              // 2. Top Header Bar (Contact Name, Quality Badge, Duration)
              Positioned(
                top: 16,
                left: 16,
                right: 16,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Contact Info Badge in Video mode
                    if (isVideo)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: Row(
                          children: [
                            Text(
                              widget.targetUser.fullName ?? 'User',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _callDurationSeconds > 0
                                  ? _formatDuration(_callDurationSeconds)
                                  : _callStatus,
                              style: const TextStyle(
                                color: Color(0xFF34D399),
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      const SizedBox.shrink(),

                    // Quality Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black45,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.network_wifi_rounded,
                            size: 14,
                            color: _connectionQuality == 'Poor'
                                ? const Color(0xFFEF4444)
                                : const Color(0xFF34D399),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _connectionQuality,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.white70,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // 3. Floating Picture-in-Picture Local Camera Preview (Video calls)
              if (isVideo && !_isVideoOff)
                Positioned(
                  top: 70,
                  right: 16,
                  width: 110,
                  height: 155,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFF7C3AED).withValues(alpha: 0.8), width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.5),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: RTCVideoView(
                        _localRenderer,
                        mirror: _isFrontCamera,
                        objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
                      ),
                    ),
                  ),
                ),

              // 4. Bottom Controls Toolbar
              Positioned(
                bottom: 36,
                left: 16,
                right: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1B4B).withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(color: Colors.white12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.4),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Mute / Unmute
                      _buildControlButton(
                        icon: _isMuted ? Icons.mic_off_rounded : Icons.mic_rounded,
                        label: _isMuted ? 'Unmute' : 'Mute',
                        isActive: _isMuted,
                        activeColor: Colors.white,
                        activeIconColor: Colors.black,
                        onTap: _toggleMute,
                      ),

                      // Camera Toggle (Video Calls)
                      if (isVideo)
                        _buildControlButton(
                          icon: _isVideoOff ? Icons.videocam_off_rounded : Icons.videocam_rounded,
                          label: _isVideoOff ? 'Start Video' : 'Stop Video',
                          isActive: _isVideoOff,
                          activeColor: Colors.white,
                          activeIconColor: Colors.black,
                          onTap: _toggleVideo,
                        ),

                      // Switch Camera (Video Calls)
                      if (isVideo)
                        _buildControlButton(
                          icon: Icons.flip_camera_ios_rounded,
                          label: 'Flip',
                          isActive: false,
                          onTap: _switchCamera,
                        ),

                      // Speakerphone Toggle
                      _buildControlButton(
                        icon: _isSpeakerOn ? Icons.volume_up_rounded : Icons.volume_down_rounded,
                        label: 'Speaker',
                        isActive: _isSpeakerOn,
                        activeColor: const Color(0xFF7C3AED),
                        activeIconColor: Colors.white,
                        onTap: _toggleSpeaker,
                      ),

                      // End Call Button
                      GestureDetector(
                        onTap: _endCall,
                        child: Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFEF4444).withValues(alpha: 0.5),
                                blurRadius: 16,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.call_end_rounded,
                            color: Colors.white,
                            size: 26,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required bool isActive,
    Color? activeColor,
    Color? activeIconColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isActive
                  ? (activeColor ?? Colors.white)
                  : const Color(0xFF312E81).withValues(alpha: 0.6),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white12),
            ),
            child: Icon(
              icon,
              size: 22,
              color: isActive ? (activeIconColor ?? Colors.black) : Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: Color(0xFFCBD5E1),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
