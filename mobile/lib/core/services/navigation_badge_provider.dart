import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/models/call_model.dart';
import '../../core/models/conversation_model.dart';
import '../../core/services/api_service.dart';
import '../../core/services/socket_service.dart';

class NavBadgesState {
  final int unreadChatsCount;
  final int pendingContactRequestsCount;
  final int missedCallsCount;

  const NavBadgesState({
    this.unreadChatsCount = 0,
    this.pendingContactRequestsCount = 0,
    this.missedCallsCount = 0,
  });

  NavBadgesState copyWith({
    int? unreadChatsCount,
    int? pendingContactRequestsCount,
    int? missedCallsCount,
  }) {
    return NavBadgesState(
      unreadChatsCount: unreadChatsCount ?? this.unreadChatsCount,
      pendingContactRequestsCount:
          pendingContactRequestsCount ?? this.pendingContactRequestsCount,
      missedCallsCount: missedCallsCount ?? this.missedCallsCount,
    );
  }
}

class NavBadgesNotifier extends StateNotifier<NavBadgesState> {
  final ApiService _api = ApiService();
  final SocketService _socket = SocketService();

  NavBadgesNotifier() : super(const NavBadgesState()) {
    init();
  }

  void init() {
    refreshAll();
    _setupSocketListeners();
  }

  Future<void> refreshAll() async {
    await Future.wait([
      refreshUnreadChats(),
      refreshContactRequests(),
      refreshMissedCalls(),
    ]);
  }

  Future<void> refreshUnreadChats() async {
    try {
      final res = await _api.getConversations();
      if (res.data != null && res.data['success'] == true) {
        final List list = res.data['data']['conversations'] ?? [];
        final conversations = list.map((c) => ConversationModel.fromJson(c)).toList();
        final totalUnread = conversations.fold<int>(
          0,
          (sum, c) => sum + (c.isArchived ? 0 : c.unreadCount),
        );
        state = state.copyWith(unreadChatsCount: totalUnread);
      }
    } catch (_) {}
  }

  void updateUnreadChatsCount(int count) {
    state = state.copyWith(unreadChatsCount: count);
  }

  Future<void> refreshContactRequests() async {
    try {
      final res = await _api.getContactRequests();
      final reqData = res.data?['data'] ?? res.data;
      if (res.data != null && res.data['success'] == true && reqData != null) {
        final List incoming = List.from(reqData['incoming'] ?? []);
        state = state.copyWith(pendingContactRequestsCount: incoming.length);
      }
    } catch (_) {}
  }

  void updateContactRequestsCount(int count) {
    state = state.copyWith(pendingContactRequestsCount: count);
  }

  void updateMissedCallsCount(int count) {
    state = state.copyWith(missedCallsCount: count);
  }

  Future<void> refreshMissedCalls() async {
    try {
      final res = await _api.getCallHistory();
      if (res.data != null && res.data['success'] == true) {
        final List list = res.data['data']['calls'] ?? [];
        final calls = list.map((c) => CallModel.fromJson(c)).toList();
        final missed = calls.where((c) => c.isMissed).length;
        state = state.copyWith(missedCallsCount: missed);
      }
    } catch (_) {}
  }

  void _setupSocketListeners() {
    // Listen for new messages / read status
    _socket.onMessageNew.listen((_) => refreshUnreadChats());
    _socket.onMessageRead.listen((_) => refreshUnreadChats());

    // Listen for contact request events
    _socket.on('contact_request_received', (_) {
      refreshContactRequests();
    });
    _socket.on('contact_request_accepted', (_) {
      refreshContactRequests();
    });
    _socket.on('contact_request_rejected', (_) {
      refreshContactRequests();
    });
    _socket.on('contact_request_cancelled', (_) {
      refreshContactRequests();
    });

    // Listen for calls
    _socket.onCallEvent.listen((_) => refreshMissedCalls());
  }
}

final navBadgesProvider =
    StateNotifierProvider<NavBadgesNotifier, NavBadgesState>((ref) {
  return NavBadgesNotifier();
});
