import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:chattrix/core/models/conversation_model.dart';
import 'package:chattrix/core/services/api_service.dart';
import 'package:chattrix/core/services/socket_service.dart';
import 'package:chattrix/features/auth/auth_provider.dart';
import 'package:chattrix/features/chat/chat_room_screen.dart';
import 'package:chattrix/features/contacts/contacts_screen.dart';
import 'package:chattrix/features/settings/settings_screen.dart';
import 'package:chattrix/core/services/navigation_badge_provider.dart';
import 'package:chattrix/core/services/navbar_config_provider.dart';
import 'package:chattrix/core/services/update_checker.dart';
import 'package:chattrix/screens/common/coming_soon_tab_screen.dart';
import 'package:chattrix/screens/games/friends_games_home_screen.dart';

import 'widgets/chat_action_sheet.dart';
import 'widgets/chat_filter_chips.dart';
import 'widgets/chat_list_item.dart';
import 'widgets/chat_list_skeleton.dart';
import 'widgets/chat_search_bar.dart';
import 'widgets/chats_header.dart';
import 'widgets/chattrix_bottom_nav.dart';
import 'widgets/new_chat_fab.dart';

/// Production-quality Chats Page for Chattrix Mobile Application
/// - Recreates exact composition, visual hierarchy, typography, colors, and layout from reference image
/// - Top header with "Chattrix", tagline, search, new chat, more, and profile avatar with green online badge
/// - Search bar with filter for chats, contacts, messages, groups
/// - Horizontal filter chips: All, Unread, Groups, Favorites, Archived
/// - Vertical conversation list with online indicators, group badges, typing/media previews, ticks, pin, mute, unread badges
/// - Floating Action Button for composing new chats
/// - Bottom navigation bar: Chats, Calls, Contacts, Settings
/// - Real-time Socket.IO and REST API integration with graceful sample data fallback for development
/// - Swipe gestures (swipe to archive/delete) and long-press bottom sheet actions
class ChatsScreen extends ConsumerStatefulWidget {
  final List<ConversationModel>? initialConversations;
  const ChatsScreen({super.key, this.initialConversations});

  @override
  ConsumerState<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends ConsumerState<ChatsScreen>
    with WidgetsBindingObserver {
  int _currentTabIndex = 0;
  ChatFilterType _selectedFilter = ChatFilterType.all;
  final TextEditingController _searchController = TextEditingController();
  final PageController _pageController = PageController();

  late List<ConversationModel> _conversations;
  bool _isLoading = true;
  String? _error;
  bool _isOffline = false;

  StreamSubscription? _msgSub;
  StreamSubscription? _deliveredSub;
  StreamSubscription? _readSub;
  StreamSubscription? _presenceSub;

  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _conversations = widget.initialConversations ?? [];
    _isLoading = widget.initialConversations == null;
    _fetchConversations();
    ref.read(navbarConfigProvider.notifier).refresh();
    _setupRealtimeListeners();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) AppUpdateChecker.check(context);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _msgSub?.cancel();
    _deliveredSub?.cancel();
    _readSub?.cancel();
    _presenceSub?.cancel();
    _searchController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _fetchConversations();
      ref.read(navbarConfigProvider.notifier).refresh();
    }
  }

  Future<void> _fetchConversations() async {
    if (_isRefreshing) return;
    _isRefreshing = true;
    await ref.read(navbarConfigProvider.notifier).refresh();

    try {
      final res = await ApiService().getConversations();
      if (res.data != null && res.data['success'] == true) {
        final List list = res.data['data']['conversations'] ?? [];
        final fetched = list.map((c) => ConversationModel.fromJson(c)).toList();

        if (mounted) {
          setState(() {
            _conversations = fetched;
            _isLoading = false;
            _isOffline = false;
            _error = null;
          });
          ref
              .read(navBadgesProvider.notifier)
              .updateUnreadChatsCount(_totalUnreadCount);
        }
      } else {
        if (mounted) {
          setState(() {
            _isLoading = false;
            if (_conversations.isEmpty) {
              _error = res.data?['message'] ?? 'Failed to load conversations';
            }
          });
          if (_conversations.isNotEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Unable to refresh conversations. Please try again.',
                ),
                duration: Duration(seconds: 2),
              ),
            );
          }
        }
      }
    } catch (e) {
      debugPrint('[ChatsScreen] Failed to load conversations: $e');
      final isNetworkError =
          e.toString().contains('SocketException') ||
          e.toString().contains('connectionTimeout') ||
          e.toString().contains('connectionError');
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isOffline = isNetworkError;
          if (_conversations.isEmpty && widget.initialConversations == null) {
            _error = isNetworkError
                ? 'Unable to connect to server'
                : 'Failed to load chats: $e';
          }
        });
        if (_conversations.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'No internet connection. Viewing cached conversations.',
              ),
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    } finally {
      _isRefreshing = false;
    }
  }

  void _setupRealtimeListeners() {
    final socket = SocketService();
    _msgSub = socket.onMessageNew.listen((data) {
      _fetchConversations();
    });
    _deliveredSub = socket.onMessageDelivered.listen((data) {
      final convId = data['conversationId'] is int
          ? data['conversationId']
          : int.tryParse(data['conversationId']?.toString() ?? '');
      if (convId != null) {
        setState(() {
          final index = _conversations.indexWhere((c) => c.id == convId);
          if (index != -1) {
            final currentConv = _conversations[index];
            if (currentConv.lastMessage != null &&
                currentConv.lastMessage!.status == 'SENT') {
              _conversations[index] = currentConv.copyWith(
                lastMessage: currentConv.lastMessage!.copyWith(
                  status: 'DELIVERED',
                ),
              );
            }
          }
        });
      }
      _fetchConversations();
    });
    _readSub = socket.onMessageRead.listen((data) {
      final convId = data['conversationId'] is int
          ? data['conversationId']
          : int.tryParse(data['conversationId']?.toString() ?? '');
      final readBy = data['readBy'] is int
          ? data['readBy']
          : int.tryParse(data['readBy']?.toString() ?? '');
      final myUser = ref.read(authProvider).user;

      if (convId != null) {
        setState(() {
          final index = _conversations.indexWhere((c) => c.id == convId);
          if (index != -1) {
            final currentConv = _conversations[index];
            final bool isReadByMe =
                (readBy != null && myUser != null && readBy == myUser.id);
            final int newUnread = isReadByMe ? 0 : currentConv.unreadCount;

            // Only mark lastMessage as READ if the recipient (other user) read our sent message
            var updatedLastMsg = currentConv.lastMessage;
            if (readBy != null && myUser != null && readBy != myUser.id) {
              if (updatedLastMsg != null &&
                  updatedLastMsg.senderId == myUser.id) {
                updatedLastMsg = updatedLastMsg.copyWith(status: 'READ');
              }
            }

            _conversations[index] = currentConv.copyWith(
              unreadCount: newUnread,
              lastMessage: updatedLastMsg,
            );
          }
        });
      }
      _fetchConversations();
    });
    _presenceSub = socket.onPresence.listen((data) {
      _fetchConversations();
    });
  }

  List<ConversationModel> get _filteredConversations {
    final query = _searchController.text.trim().toLowerCase();

    return _conversations.where((conv) {
        // 1. Search Query Filter
        if (query.isNotEmpty) {
          final matchesName = conv.name.toLowerCase().contains(query);
          final matchesMsg =
              conv.lastMessage?.text?.toLowerCase().contains(query) ?? false;
          final matchesUser =
              conv.directUser?.username?.toLowerCase().contains(query) ?? false;
          if (!matchesName && !matchesMsg && !matchesUser) return false;
        }

        // 2. Tab / Chip Filters
        switch (_selectedFilter) {
          case ChatFilterType.all:
            return !conv.isArchived;
          case ChatFilterType.unread:
            return conv.unreadCount > 0 && !conv.isArchived;
          case ChatFilterType.groups:
            return conv.conversationType == 'GROUP' && !conv.isArchived;
          case ChatFilterType.favorites:
            return conv.isFavorite && !conv.isArchived;
          case ChatFilterType.archived:
            return conv.isArchived;
        }
      }).toList()
      // Sort pinned to top, then by recent message
      ..sort((a, b) {
        if (a.isPinned && !b.isPinned) return -1;
        if (!a.isPinned && b.isPinned) return 1;
        final aTime = a.lastMessage?.createdAt ?? a.updatedAt;
        final bTime = b.lastMessage?.createdAt ?? b.updatedAt;
        return bTime.compareTo(aTime);
      });
  }

  int get _totalUnreadCount {
    return _conversations.fold<int>(
      0,
      (sum, c) => sum + (c.isArchived ? 0 : c.unreadCount),
    );
  }

  void _onChatAction(ConversationModel conv, String action) {
    setState(() {
      final index = _conversations.indexWhere((c) => c.id == conv.id);
      if (index == -1) return;

      switch (action) {
        case 'toggle_read':
          final newCount = conv.unreadCount > 0 ? 0 : 1;
          _conversations[index] = conv.copyWith(unreadCount: newCount);
          break;
        case 'toggle_pin':
          _conversations[index] = conv.copyWith(isPinned: !conv.isPinned);
          break;
        case 'toggle_mute':
          _conversations[index] = conv.copyWith(isMuted: !conv.isMuted);
          break;
        case 'toggle_favorite':
          _conversations[index] = conv.copyWith(isFavorite: !conv.isFavorite);
          break;
        case 'toggle_archive':
          _conversations[index] = conv.copyWith(isArchived: !conv.isArchived);
          break;
        case 'delete':
          _conversations.removeAt(index);
          _deleteConversationOnServer(conv, index);
          break;
      }
    });
  }

  Future<void> _deleteConversationOnServer(
    ConversationModel conv,
    int originalIndex,
  ) async {
    try {
      await ApiService().deleteConversation(conv.id);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        final insertIndex = originalIndex.clamp(0, _conversations.length);
        _conversations.insert(insertIndex, conv);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to delete conversation. Please try again.'),
        ),
      );
    }
  }

  void _openChatRoom(ConversationModel conversation) async {
    // 1. Optimistically reset unreadCount to 0 for this conversation in local state
    setState(() {
      final index = _conversations.indexWhere((c) => c.id == conversation.id);
      if (index != -1) {
        _conversations[index] = _conversations[index].copyWith(unreadCount: 0);
      }
    });

    // 2. Push to ChatRoomScreen and await return
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChatRoomScreen(conversation: conversation),
      ),
    );

    // 3. Upon returning from ChatRoomScreen, refresh from database source of truth
    if (mounted) {
      _fetchConversations();
    }
  }

  void _navigateToTab(int index) {
    if (_currentTabIndex == index) return;
    setState(() => _currentTabIndex = index);
    if (_pageController.hasClients) {
      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _openContacts() {
    _navigateToTab(2);
  }

  void _openSettings() {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const SettingsScreen()));
  }

  void _showMoreMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(
                Icons.group_add_rounded,
                color: Color(0xFF6C4DF6),
              ),
              title: const Text(
                'New Group',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              onTap: () {
                Navigator.of(ctx).pop();
                _openContacts();
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.done_all_rounded,
                color: Color(0xFF6C4DF6),
              ),
              title: const Text(
                'Mark all as read',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              onTap: () {
                Navigator.of(ctx).pop();
                setState(() {
                  _conversations = _conversations
                      .map((c) => c.copyWith(unreadCount: 0))
                      .toList();
                });
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.settings_outlined,
                color: Color(0xFF6C4DF6),
              ),
              title: const Text(
                'Settings',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              onTap: () {
                Navigator.of(ctx).pop();
                _openSettings();
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final navItems = ref.watch(navbarConfigProvider);
    final safeIndex = navItems.isEmpty
        ? 0
        : _currentTabIndex.clamp(0, navItems.length - 1);
    final pages = navItems.map((item) {
      final dest = item.destination.toLowerCase().replaceAll('/', '');
      final key = item.navKey.toLowerCase();
      if (dest == 'chats' || key == 'chats') {
        return _KeepAlivePage(child: _buildChatsTab());
      } else if (dest == 'calls' || key == 'calls') {
        return const _KeepAlivePage(
          child: ComingSoonTabScreen(
            title: 'Calls',
            icon: Icons.call_rounded,
            description:
                'Voice and video calling with crystal-clear audio is coming soon to Chattrix!',
          ),
        );
      } else if (dest == 'contacts' || key == 'contacts') {
        return const _KeepAlivePage(child: ContactsScreen(isTabMode: true));
      } else if (dest == 'settings' || key == 'settings') {
        return const _KeepAlivePage(child: SettingsScreen(isTabMode: true));
      } else if (dest == 'games' || key == 'games') {
        return const _KeepAlivePage(child: FriendsGamesHomeScreen());
      }
      return _KeepAlivePage(
        child: ComingSoonTabScreen(title: item.label, icon: item.iconData),
      );
    }).toList();

    final isChatsTab =
        navItems.isNotEmpty &&
        navItems[safeIndex].destination.toLowerCase() == 'chats';

    return Scaffold(
      extendBody: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Permanent, static global header across all main tabs
            ChatsHeader(
              onSearchTap: () {},
              onNewChatTap: _openContacts,
              onMoreTap: _showMoreMenu,
              onProfileTap: _openSettings,
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) {
                  if (_currentTabIndex != index) {
                    setState(() => _currentTabIndex = index);
                  }
                  if (index >= 0 && index < navItems.length) {
                    final dest = navItems[index].destination.toLowerCase().replaceAll('/', '');
                    if (dest == 'calls' || navItems[index].navKey.toLowerCase() == 'calls') {
                      ref.read(navBadgesProvider.notifier).updateMissedCallsCount(0);
                    }
                  }
                },
                children: pages,
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: isChatsTab
          ? NewChatFab(onPressed: _openContacts)
          : null,
      bottomNavigationBar: ChattrixBottomNav(
        currentIndex: safeIndex,
        unreadChatsCount: _totalUnreadCount,
        onTap: _navigateToTab,
        items: navItems,
      ),
    );
  }

  Widget _buildChatsTab() {
    final list = _filteredConversations;

    return Stack(
      children: [
        // Main Content
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 3. Search Bar
            ChatSearchBar(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              onClear: () => setState(() => _searchController.clear()),
            ),

            const SizedBox(height: 6),

            // 4. Horizontal Filter Chips
            ChatFilterChips(
              selectedFilter: _selectedFilter,
              unreadCount: _totalUnreadCount,
              onFilterChanged: (filter) =>
                  setState(() => _selectedFilter = filter),
            ),

            const SizedBox(height: 4),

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
                      "You're offline. Viewing cached conversations.",
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: const Color(0xFF4F35C9),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

            // 5. Conversation List or Skeleton / Empty State
            Expanded(
              child: _isLoading
                  ? const ChatListSkeleton()
                  : _error != null
                  ? _buildErrorState()
                  : list.isEmpty
                  ? _buildEmptyState()
                  : RefreshIndicator(
                      onRefresh: _fetchConversations,
                      color: const Color(0xFF6C4DF6),
                      child: ListView.separated(
                        padding: const EdgeInsets.only(top: 4, bottom: 84),
                        itemCount: list.length,
                        separatorBuilder: (context, index) => const Divider(
                          height: 1,
                          indent: 84,
                          endIndent: 20,
                          color: Color(0xFFF3F4F6),
                        ),
                        itemBuilder: (context, index) {
                          final conv = list[index];
                          final currentUserId = ref
                              .watch(authProvider)
                              .user
                              ?.id;
                          return ChatListItem(
                            conversation: conv,
                            currentUserId: currentUserId,
                            onTap: () => _openChatRoom(conv),
                            onLongPress: () {
                              ChatActionSheet.show(
                                context,
                                conversation: conv,
                                onAction: (action) =>
                                    _onChatAction(conv, action),
                              );
                            },
                            onSwipeArchive: () =>
                                _onChatAction(conv, 'toggle_archive'),
                            onSwipeDelete: () => _onChatAction(conv, 'delete'),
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
      onRefresh: _fetchConversations,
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
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEDE7FF),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF6C4DF6)
                              .withValues(alpha: 0.15),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.chat_bubble_outline_rounded,
                      size: 40,
                      color: Color(0xFF6C4DF6),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'No conversations yet',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Find a contact to start messaging.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: const Color(0xFF667085),
                    ),
                  ),
                  const SizedBox(height: 22),
                  ElevatedButton.icon(
                    onPressed: _openContacts,
                    icon: const Icon(Icons.person_add_rounded, size: 18),
                    label: const Text('Find Users'),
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
      onRefresh: _fetchConversations,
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
                  'Unable to load your chats',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: _fetchConversations,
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

class _KeepAlivePage extends StatefulWidget {
  final Widget child;
  const _KeepAlivePage({required this.child});

  @override
  State<_KeepAlivePage> createState() => _KeepAlivePageState();
}

class _KeepAlivePageState extends State<_KeepAlivePage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
