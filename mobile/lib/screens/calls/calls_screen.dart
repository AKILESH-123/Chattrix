import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:chattrix/core/models/call_model.dart';
import 'package:chattrix/core/services/api_service.dart';
import 'package:chattrix/core/services/socket_service.dart';
import 'package:chattrix/features/calls/active_call_screen.dart';
import 'package:chattrix/features/contacts/contacts_screen.dart';
import 'package:chattrix/features/settings/settings_screen.dart';
import 'package:chattrix/screens/chats/chats_screen.dart';
import 'package:chattrix/screens/chats/widgets/chattrix_bottom_nav.dart';
import 'package:chattrix/screens/splash/widgets/bottom_wave.dart';
import 'package:chattrix/core/services/navigation_badge_provider.dart';

import 'new_call_screen.dart';
import 'widgets/call_action_sheet.dart';
import 'widgets/call_filter_chips.dart';
import 'widgets/call_list_item.dart';
import 'widgets/calls_header.dart';
import 'widgets/make_call_fab.dart';
import 'widgets/stay_connected_banner.dart';

/// Production-Grade Calls Screen for Chattrix Mobile Application
/// - Matches the reference design with pixel-accurate layout, typography, and palette
/// - Top header with Chatt (navy) + rix (purple), search, more options, profile avatar with online dot
/// - Stay Connected promotional banner with rounded card, 3D character, and speech bubble
/// - Filter tabs: All, Missed, Incoming, Outgoing
/// - Recent Calls header with Clear All action & confirmation dialog
/// - Vertically scrollable call history list with rich indicators (direction, duration, missed in red, incoming in blue, outgoing in green)
/// - Floating Make a Call action button
/// - Bottom navigation bar (Chats, Calls, Contacts, Settings) with active purple indicator on Calls
/// - Real-time Socket.IO call listeners and REST API integration with real backend
class CallsScreen extends ConsumerStatefulWidget {
  final List<CallModel>? initialCalls;
  final bool isTabMode;

  const CallsScreen({super.key, this.initialCalls, this.isTabMode = false});

  @override
  ConsumerState<CallsScreen> createState() => _CallsScreenState();
}

class _CallsScreenState extends ConsumerState<CallsScreen> with WidgetsBindingObserver {
  int _currentTabIndex = 1; // 1 = Calls tab
  CallFilterType _selectedFilter = CallFilterType.all;
  final TextEditingController _searchController = TextEditingController();
  bool _isSearchOpen = false;

  late List<CallModel> _calls;
  bool _isLoading = true;
  bool _isRefreshing = false;
  String? _error;
  bool _isOffline = false;

  StreamSubscription? _callSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _calls = widget.initialCalls ?? [];
    _isLoading = widget.initialCalls == null;
    _fetchCallHistory();
    _setupSocketListeners();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _callSub?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _fetchCallHistory();
    }
  }

  Future<void> _fetchCallHistory({bool isPull = false}) async {
    if (_isRefreshing) return;
    _isRefreshing = true;

    try {
      final res = await ApiService().getCallHistory();
      if (res.data != null && res.data['success'] == true) {
        final List list = res.data['data']['calls'] ?? [];
        final fetched = list.map((c) => CallModel.fromJson(c)).toList();

        if (mounted) {
          setState(() {
            _calls = fetched;
            _isLoading = false;
            _isOffline = false;
            _error = null;
          });
          ref.read(navBadgesProvider.notifier).refreshMissedCalls();
        }
      } else {
        if (mounted) {
          setState(() {
            _isLoading = false;
            if (_calls.isEmpty) {
              _error = res.data?['message'] ?? 'Failed to load call history';
            }
          });
          if (_calls.isNotEmpty && isPull) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Unable to refresh calls. Please try again.'),
                duration: Duration(seconds: 2),
              ),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isOffline = true;
          if (_calls.isEmpty && widget.initialCalls == null) {
            _error = 'Unable to connect to server';
          }
        });
        if (_calls.isNotEmpty && isPull) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No internet connection. Viewing cached calls.'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    } finally {
      _isRefreshing = false;
    }
  }

  void _setupSocketListeners() {
    final socket = SocketService();
    _callSub = socket.onCallEvent.listen((event) {
      final type = event['type'];
      if (type == 'ended' || type == 'rejected' || type == 'answered') {
        _fetchCallHistory();
      }
    });
  }

  List<CallModel> get _filteredCalls {
    final query = _searchController.text.trim().toLowerCase();

    return _calls.where((call) {
      // 1. Search Query Filter
      if (query.isNotEmpty) {
        final matchesName = call.displayName.toLowerCase().contains(query);
        final matchesUsername =
            call.displayUsername?.toLowerCase().contains(query) ?? false;
        if (!matchesName && !matchesUsername) return false;
      }

      // 2. Chip Filters
      switch (_selectedFilter) {
        case CallFilterType.all:
          return true;
        case CallFilterType.missed:
          return call.isMissed;
        case CallFilterType.incoming:
          return !call.isOutgoing && !call.isMissed;
        case CallFilterType.outgoing:
          return call.isOutgoing;
      }
    }).toList()..sort((a, b) => b.startedAt.compareTo(a.startedAt));
  }

  void _confirmClearAll() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Clear call history?',
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        content: Text(
          'This will permanently remove all call logs for your account.',
          style: GoogleFonts.inter(
            fontSize: 14,
            color: const Color(0xFF667085),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w600,
                color: const Color(0xFF667085),
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              setState(() => _calls.clear());
              try {
                await ApiService().clearCallHistory();
              } catch (_) {}
            },
            child: Text(
              'Clear',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w700,
                color: const Color(0xFFEF4444),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _deleteCall(CallModel call) async {
    setState(() => _calls.removeWhere((c) => c.id == call.id));
    try {
      await ApiService().deleteCall(call.id);
    } catch (_) {}
  }

  void _startCall(CallModel call, String callType) async {
    final user = call.toUserModel();
    if (user.id <= 0) return;

    try {
      final res = await ApiService().initiateCall(user.id, callType);
      if (res.data != null && res.data['success'] == true && mounted) {
        final callId = res.data['data']['callId'] ?? res.data['data']['uuid'];
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ActiveCallScreen(
              callId: callId,
              targetUser: user,
              callType: callType,
              isCaller: true,
            ),
          ),
        ).then((_) => _fetchCallHistory());
      } else if (mounted) {
        final msg = res.data?['message'] ?? 'Could not initiate call.';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Call failed: ${e.toString()}')),
        );
      }
    }
  }

  void _openChatRoom(CallModel call) {
    setState(() => _currentTabIndex = 2);
  }

  void _openNewCall() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const NewCallScreen()),
    ).then((_) => _fetchCallHistory());
  }

  void _showMoreMenu() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE5E7EB),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              ListTile(
                leading: const Icon(
                  Icons.settings_phone_rounded,
                  color: Color(0xFF6C4DF6),
                ),
                title: Text(
                  'Call settings',
                  style: GoogleFonts.inter(fontWeight: FontWeight.w500),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  setState(() => _currentTabIndex = 3);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.delete_sweep_rounded,
                  color: Color(0xFFEF4444),
                ),
                title: Text(
                  'Clear call history',
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFFEF4444),
                  ),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _confirmClearAll();
                },
              ),
              ListTile(
                leading: Icon(
                  Icons.block_rounded,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                title: Text(
                  'Blocked contacts',
                  style: GoogleFonts.inter(fontWeight: FontWeight.w500),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  setState(() => _currentTabIndex = 2);
                },
              ),
              ListTile(
                leading: Icon(
                  Icons.security_rounded,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                title: Text(
                  'Privacy settings',
                  style: GoogleFonts.inter(fontWeight: FontWeight.w500),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  setState(() => _currentTabIndex = 3);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isTabMode) {
      return _buildCallsTab();
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: _currentTabIndex == 1
            ? _buildCallsTab()
            : _currentTabIndex == 2
            ? const ContactsScreen(isTabMode: true)
            : const SettingsScreen(isTabMode: true),
      ),

      floatingActionButton: _currentTabIndex == 1
          ? MakeCallFab(onPressed: _openNewCall)
          : null,
      bottomNavigationBar: ChattrixBottomNav(
        currentIndex: _currentTabIndex,
        unreadChatsCount: 0,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const ChatsScreen()),
            );
          } else {
            setState(() => _currentTabIndex = index);
          }
        },
      ),
    );
  }

  Widget _buildCallsTab() {
    final list = _filteredCalls;

    return Stack(
      children: [
        // Lavender decorative wave background at bottom
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 140,
          child: const BottomLavenderWaves(),
        ),

        // Main vertically scrollable content
        Column(
          children: [
            // 1. Top Header
            if (!widget.isTabMode)
              CallsHeader(
              onSearchTap: () => setState(() => _isSearchOpen = !_isSearchOpen),
              onMoreTap: _showMoreMenu,
              onProfileTap: () => setState(() => _currentTabIndex = 3),
            ),

            // Optional Search bar if search icon clicked
            if (_isSearchOpen)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Container(
                  height: 46,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F4FF),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFEDE7FF)),
                  ),
                  child: TextField(
                    controller: _searchController,
                    autofocus: true,
                    onChanged: (_) => setState(() {}),
                    style: GoogleFonts.inter(
                      fontSize: 13.5,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Search calls...',
                      hintStyle: GoogleFonts.inter(
                        fontSize: 13,
                        color: const Color(0xFF9CA3AF),
                      ),
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: Color(0xFF6C4DF6),
                        size: 20,
                      ),
                      suffixIcon: IconButton(
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: Color(0xFF667085),
                        ),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _isSearchOpen = false);
                        },
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
              ),

            // 2. Stay Connected Promotional Banner
            const StayConnectedBanner(),

            // 3. Call Filter Chips (All, Missed, Incoming, Outgoing)
            CallFilterChips(
              selectedFilter: _selectedFilter,
              onFilterChanged: (filter) =>
                  setState(() => _selectedFilter = filter),
            ),

            const SizedBox(height: 12),

            // 4. Recent Calls Sub-header with Clear All
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent Calls',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  if (list.isNotEmpty)
                    GestureDetector(
                      onTap: _confirmClearAll,
                      child: Text(
                        'Clear All',
                        style: GoogleFonts.inter(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF6C4DF6),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 6),

            // Offline Banner if applicable
            if (_isOffline)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEDE7FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.cloud_off_rounded,
                      size: 16,
                      color: Color(0xFF6C4DF6),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "You're offline. Viewing cached call logs.",
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: const Color(0xFF4F35C9),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

            // 5. Vertically Scrollable Call List or Empty State
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF6C4DF6),
                      ),
                    )
                  : _error != null
                  ? _buildErrorState()
                  : list.isEmpty
                  ? _buildEmptyState()
                  : RefreshIndicator(
                      onRefresh: _fetchCallHistory,
                      color: const Color(0xFF6C4DF6),
                      child: ListView.separated(
                        padding: const EdgeInsets.only(top: 4, bottom: 84),
                        itemCount: list.length,
                        separatorBuilder: (context, index) => const Divider(
                          height: 1,
                          indent: 82,
                          endIndent: 20,
                          color: Color(0xFFF3F4F6),
                        ),
                        itemBuilder: (context, index) {
                          final call = list[index];
                          return CallListItem(
                            call: call,
                            onTap: () => _startCall(call, call.callType),
                            onVoiceCall: () => _startCall(call, 'VOICE'),
                            onVideoCall: () => _startCall(call, 'VIDEO'),
                            onMoreOptions: () {
                              CallActionSheet.show(
                                context,
                                call: call,
                                onCallBack: () => _startCall(call, 'VOICE'),
                                onVideoCall: () => _startCall(call, 'VIDEO'),
                                onMessage: () => _openChatRoom(call),
                                onViewContact: () => _openChatRoom(call),
                                onDelete: () => _deleteCall(call),
                                onBlock: () => _deleteCall(call),
                              );
                            },
                            onSwipeDelete: () => _deleteCall(call),
                            onSwipeCallBack: () => _startCall(call, 'VOICE'),
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return RefreshIndicator(
      onRefresh: () => _fetchCallHistory(isPull: true),
      color: const Color(0xFF6C4DF6),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.15),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEDE7FF),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF6C4DF6).withValues(alpha: 0.15),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.phone_missed_rounded,
                      size: 38,
                      color: Color(0xFF6C4DF6),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'No recent calls',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Your recent calls will appear here.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 13.5,
                      color: const Color(0xFF667085),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: _openNewCall,
                    icon: const Icon(Icons.phone_in_talk_rounded, size: 18),
                    label: const Text('Make a Call'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6C4DF6),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      elevation: 0,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return RefreshIndicator(
      onRefresh: () => _fetchCallHistory(isPull: true),
      color: const Color(0xFF6C4DF6),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.15),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  color: Color(0xFFEF4444),
                  size: 44,
                ),
                const SizedBox(height: 12),
                Text(
                  'Unable to load call history',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: () => _fetchCallHistory(isPull: true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6C4DF6),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text('Try Again'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
