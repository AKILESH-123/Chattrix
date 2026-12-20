import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/models/user_model.dart';
import '../../core/services/socket_service.dart';
import 'active_call_screen.dart';

/// Global Manager for Incoming Call UI and Listeners
class CallManager {
  static final CallManager _instance = CallManager._internal();
  factory CallManager() => _instance;
  CallManager._internal();

  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  StreamSubscription? _callSub;
  bool _isCallActive = false;
  bool get isCallActive => _isCallActive;

  void setCallActive(bool active) {
    _isCallActive = active;
  }

  void init() {
    _callSub?.cancel();
    _callSub = SocketService().onCallEvent.listen((event) {
      final type = event['type'];
      if (type == 'incoming') {
        _handleIncomingCall(event);
      }
    });
  }

  void _handleIncomingCall(Map<String, dynamic> data) {
    // If user is already on a call, emit busy back to caller
    if (_isCallActive) {
      final callId = data['callId'];
      final callerId = data['callerId'];
      SocketService().socket?.emit('call:decline', {
        'callId': callId,
        'callerId': callerId,
        'reason': 'busy',
      });
      return;
    }

    final context = navigatorKey.currentContext;
    if (context == null) return;

    final callId = data['callId'];
    final callerId = data['callerId'] is int
        ? data['callerId']
        : int.tryParse(data['callerId']?.toString() ?? '0') ?? 0;
    final callerInfo = data['callerInfo'] is Map ? Map<String, dynamic>.from(data['callerInfo']) : {};
    final callType = (data['callType'] ?? 'VOICE').toString().toUpperCase();
    final sdpOffer = data['sdpOffer'];

    final callerUser = UserModel(
      id: callerId,
      uuid: '',
      email: callerInfo['email']?.toString() ?? '@chattrix.app',
      role: 'USER',
      fullName: callerInfo['fullName']?.toString() ?? 'Chattrix User',
      username: callerInfo['username']?.toString(),
      profileImage: callerInfo['profileImage']?.toString(),
    );

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => IncomingCallDialog(
        callId: callId,
        callerUser: callerUser,
        callType: callType,
        sdpOffer: sdpOffer,
      ),
    );
  }

  void dispose() {
    _callSub?.cancel();
  }
}

class IncomingCallDialog extends StatefulWidget {
  final dynamic callId;
  final UserModel callerUser;
  final String callType;
  final dynamic sdpOffer;

  const IncomingCallDialog({
    super.key,
    required this.callId,
    required this.callerUser,
    required this.callType,
    required this.sdpOffer,
  });

  @override
  State<IncomingCallDialog> createState() => _IncomingCallDialogState();
}

class _IncomingCallDialogState extends State<IncomingCallDialog> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  StreamSubscription? _callSub;
  Timer? _timeoutTimer;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    // Auto timeout after 45 seconds if unhandled
    _timeoutTimer = Timer(const Duration(seconds: 45), () {
      _declineCall(reason: 'timeout');
    });

    // Listen for cancel/timeout from caller
    _callSub = SocketService().onCallEvent.listen((event) {
      final type = event['type'];
      final eventCallId = event['callId'];
      if (eventCallId != null && eventCallId.toString() == widget.callId.toString()) {
        if (type == 'cancelled' || type == 'timeout' || type == 'ended') {
          _closeDialog();
        }
      }
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    _callSub?.cancel();
    _timeoutTimer?.cancel();
    super.dispose();
  }

  void _closeDialog() {
    if (mounted) {
      Navigator.of(context, rootNavigator: true).pop();
    }
  }

  void _declineCall({String reason = 'declined'}) {
    _timeoutTimer?.cancel();
    SocketService().socket?.emit('call:decline', {
      'callId': widget.callId,
      'callerId': widget.callerUser.id,
      'reason': reason,
    });
    _closeDialog();
  }

  void _acceptCall() {
    _timeoutTimer?.cancel();
    _closeDialog();
    CallManager().setCallActive(true);

    final navCtx = CallManager.navigatorKey.currentContext;
    if (navCtx != null) {
      Navigator.of(navCtx).push(
        MaterialPageRoute(
          builder: (_) => ActiveCallScreen(
            callId: widget.callId,
            targetUser: widget.callerUser,
            callType: widget.callType,
            isCaller: false,
            initialSdpOffer: widget.sdpOffer,
          ),
        ),
      ).then((_) {
        CallManager().setCallActive(false);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isVideo = widget.callType == 'VIDEO';

    return PopScope(
      canPop: false,
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF1E1B4B), Color(0xFF0F172A)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: const Color(0xFF7C3AED).withValues(alpha: 0.4), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF7C3AED).withValues(alpha: 0.3),
                blurRadius: 30,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Call Type Pill
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF7C3AED).withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFA78BFA).withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isVideo ? Icons.videocam_rounded : Icons.phone_in_talk_rounded,
                      size: 16,
                      color: const Color(0xFFA78BFA),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isVideo ? 'Incoming Video Call' : 'Incoming Audio Call',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFA78BFA),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // Pulsing Profile Avatar
              ScaleTransition(
                scale: Tween<double>(begin: 0.95, end: 1.05).animate(
                  CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
                ),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF7C3AED).withValues(alpha: 0.4),
                        blurRadius: 20,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: CircleAvatar(
                    radius: 46,
                    backgroundColor: const Color(0xFF312E81),
                    backgroundImage: (widget.callerUser.profileImage != null &&
                            widget.callerUser.profileImage!.isNotEmpty)
                        ? NetworkImage(widget.callerUser.profileImage!)
                        : null,
                    child: (widget.callerUser.profileImage == null ||
                            widget.callerUser.profileImage!.isEmpty)
                        ? const Icon(Icons.person_rounded, size: 48, color: Colors.white)
                        : null,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Caller Name
              Text(
                widget.callerUser.fullName ?? 'Chattrix User',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: -0.3,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 6),

              // Caller Email
              Text(
                widget.callerUser.email,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF94A3B8),
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 36),

              // Action Buttons: Decline & Accept
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Decline Button
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onTap: () => _declineCall(reason: 'declined'),
                        child: Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: const Color(0xFFEF4444),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFEF4444).withValues(alpha: 0.4),
                                blurRadius: 14,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.call_end_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Decline',
                        style: TextStyle(
                          color: Color(0xFFCBD5E1),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),

                  // Accept Button
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onTap: _acceptCall,
                        child: Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF10B981).withValues(alpha: 0.4),
                                blurRadius: 14,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Icon(
                            isVideo ? Icons.videocam_rounded : Icons.call_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Accept',
                        style: TextStyle(
                          color: Color(0xFFCBD5E1),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
