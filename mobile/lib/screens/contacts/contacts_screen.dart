import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:chattrix/core/models/contact_model.dart';
import 'package:chattrix/core/models/conversation_model.dart';
import 'package:chattrix/core/models/user_model.dart';
import 'package:chattrix/core/services/api_service.dart';
import 'package:chattrix/core/services/socket_service.dart';
import 'package:chattrix/screens/contacts/widgets/contacts_header.dart';
import 'package:chattrix/screens/contacts/widgets/your_people_banner.dart';
import 'package:chattrix/screens/contacts/widgets/add_contact_card.dart';
import 'package:chattrix/screens/contacts/widgets/contact_filter_chips.dart';
import 'package:chattrix/screens/contacts/widgets/contact_list_item.dart';
import 'package:chattrix/screens/contacts/widgets/contact_request_item.dart';
import 'package:chattrix/screens/contacts/widgets/contact_profile_modal.dart';
import 'package:chattrix/screens/contacts/widgets/add_contact_fab.dart';
import 'package:chattrix/screens/splash/widgets/bottom_wave.dart';
import 'package:chattrix/screens/chats/widgets/chattrix_bottom_nav.dart';
import 'package:chattrix/screens/chats/chats_screen.dart';
import 'package:chattrix/screens/calls/calls_screen.dart';
import 'package:chattrix/screens/contacts/widgets/friend_request_success_dialog.dart';
import 'package:dio/dio.dart';
import 'package:chattrix/features/chat/chat_room_screen.dart';
import 'package:chattrix/features/settings/settings_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chattrix/core/services/navigation_badge_provider.dart';

class ContactsScreen extends ConsumerStatefulWidget {
  final bool isTabMode;

  const ContactsScreen({
    super.key,
    this.isTabMode = false,
  });

  @override
  ConsumerState<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends ConsumerState<ContactsScreen> with WidgetsBindingObserver {
  final ScrollController _scrollController = ScrollController();
  final FocusNode _emailFocusNode = FocusNode();

  List<ContactModel> _contacts = [];
  List<ContactModel> _filteredContacts = [];
  List<Map<String, dynamic>> _incomingRequests = [];
  List<Map<String, dynamic>> _sentRequests = [];
  final Set<int> _processingRequestIds = {}; // tracks which request IDs are mid-action

  bool _isLoading = true;
  bool _isRefreshing = false;
  String _selectedFilter = 'All'; // 'All', 'My Contacts', 'Requests', 'Blocked'
  bool _isAscending = true;
  String _searchQuery = '';
  bool _isSearching = false;

  Map<String, dynamic>? _currentUser;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadInitialData();
    _setupSocketListeners();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scrollController.dispose();
    _emailFocusNode.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      refreshData();
    }
  }

  Future<void> refreshData({bool isPull = false}) async {
    if (_isRefreshing) return;
    _isRefreshing = true;

    try {
      await Future.wait([
        _loadCurrentUser(),
        _loadContacts(),
        _loadRequests(),
      ]);
    } catch (e) {
      if (mounted && isPull) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to refresh contacts. Please try again.'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
      _isRefreshing = false;
    }
  }

  void _setupSocketListeners() {
    final socket = SocketService();
    socket.on('contact_request_received', (data) {
      if (mounted) {
        _loadRequests();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'New contact request from ${data?['sender']?['fullName'] ?? 'someone'}',
              style: const TextStyle(fontFamily: 'Inter'),
            ),
            backgroundColor: const Color(0xFF6C4DF6),
          ),
        );
      }
    });

    socket.on('contact_request_accepted', (data) {
      if (mounted) {
        _loadContacts();
        _loadRequests();
      }
    });

    socket.on('user_online', (data) {
      final userId = data?['userId'];
      if (userId != null && mounted) {
        setState(() {
          for (var i = 0; i < _contacts.length; i++) {
            if (_contacts[i].id == userId || _contacts[i].userId == userId) {
              _contacts[i] = _contacts[i].copyWith(
                onlineStatus: 'ONLINE',
                isOnline: true,
              );
            }
          }
          _applyFilterAndSort();
        });
      }
    });

    socket.on('user_offline', (data) {
      final userId = data?['userId'];
      if (userId != null && mounted) {
        setState(() {
          for (var i = 0; i < _contacts.length; i++) {
            if (_contacts[i].id == userId || _contacts[i].userId == userId) {
              _contacts[i] = _contacts[i].copyWith(
                onlineStatus: 'OFFLINE',
                isOnline: false,
                lastSeen: DateTime.now(),
              );
            }
          }
          _applyFilterAndSort();
        });
      }
    });
  }

  Future<void> _loadInitialData() async {
    setState(() => _isLoading = true);
    await Future.wait([
      _loadCurrentUser(),
      _loadContacts(),
      _loadRequests(),
    ]);
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadCurrentUser() async {
    try {
      final res = await ApiService().getMe();
      if (res.data != null && res.data['success'] == true && res.data['data']?['user'] != null) {
        _currentUser = res.data['data']['user'];
      } else if (res.data != null && res.data['user'] != null) {
        _currentUser = res.data['user'];
      }
    } catch (_) {}
  }

  Future<void> _loadContacts() async {
    try {
      final res = await ApiService().getContacts();
      final contactsData = res.data?['data']?['contacts'] ?? res.data?['contacts'];
      if (res.data != null && res.data['success'] == true && contactsData != null) {
        _contacts = (contactsData as List)
            .map((c) => ContactModel.fromJson(c as Map<String, dynamic>))
            .toList();
      } else {
        _contacts = [];
      }
    } catch (_) {
      _contacts = [];
    }
    _applyFilterAndSort();
  }

  Future<void> _loadRequests() async {
    try {
      final res = await ApiService().getContactRequests();
      final reqData = res.data?['data'] ?? res.data;
      if (res.data != null && res.data['success'] == true && reqData != null) {
        _incomingRequests = List<Map<String, dynamic>>.from(reqData['incoming'] ?? []);
        _sentRequests = List<Map<String, dynamic>>.from(reqData['sent'] ?? []);
        // Debug: log shape so we know actual field names
        if (_incomingRequests.isNotEmpty) {
          debugPrint('[Contacts] Incoming request sample: ${_incomingRequests.first}');
        }
      } else {
        _incomingRequests = [];
        _sentRequests = [];
      }
      ref.read(navBadgesProvider.notifier).updateContactRequestsCount(_incomingRequests.length);
    } catch (e) {
      debugPrint('[Contacts] Error loading requests: $e');
      _incomingRequests = [];
      _sentRequests = [];
      ref.read(navBadgesProvider.notifier).updateContactRequestsCount(0);
    }
    if (mounted) setState(() {});
  }

  /// Safely parse a dynamic value to int (handles both int and numeric String)
  int? _parseId(dynamic value) {
    if (value is int) return value;
    if (value == null) return null;
    return int.tryParse(value.toString());
  }

  void _applyFilterAndSort() {
    List<ContactModel> list = List.from(_contacts);

    if (_selectedFilter == 'My Contacts') {
      list = list.where((c) => !c.isBlocked).toList();
    } else if (_selectedFilter == 'Blocked') {
      list = list.where((c) => c.isBlocked).toList();
    } else {
      list = list.where((c) => !c.isBlocked).toList();
    }

    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list.where((c) {
        return c.fullName.toLowerCase().contains(q) ||
            (c.username?.toLowerCase().contains(q) ?? false) ||
            c.email.toLowerCase().contains(q);
      }).toList();
    }

    list.sort((a, b) {
      final comp = a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase());
      return _isAscending ? comp : -comp;
    });

    _filteredContacts = list;
    if (mounted) setState(() {});
  }

  Future<bool> _handleAddContact(String email) async {
    try {
      final res = await ApiService().addContactByEmail(email);
      if (!mounted) return false;

      if (res.data != null && res.data['success'] == true) {
        // Refresh requests so sent list and badges are instantly up to date
        _loadRequests();

        // Show the premium Friend Request Sent dialog
        showFriendRequestSuccessDialog(
          context: context,
          onOkay: () {
            _loadRequests();
          },
        );
        return true;
      } else {
        final errorMsg = res.data?['message'] ??
            res.data?['error'] ??
            'Could not add contact';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              errorMsg,
              style: GoogleFonts.inter(),
            ),
            backgroundColor: const Color(0xFFDC2626),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return false;
      }
    } catch (e) {
      if (!mounted) return false;
      String errorMsg = 'Failed to send request. Please try again.';
      if (e is DioException) {
        final data = e.response?.data;
        if (data is Map && data['message'] != null) {
          errorMsg = data['message'].toString();
        } else if (data is Map && data['error'] != null) {
          errorMsg = data['error'].toString();
        } else if (e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.connectionError) {
          errorMsg = 'Network error. Please check your connection.';
        }
      } else {
        errorMsg = e.toString().replaceAll('Exception: ', '');
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            errorMsg,
            style: GoogleFonts.inter(),
          ),
          backgroundColor: const Color(0xFFDC2626),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return false;
    }
  }

  Future<void> _handleAcceptRequest(int requestId, {Map<String, dynamic>? request}) async {
    if (_processingRequestIds.contains(requestId)) return; // prevent double-tap
    setState(() => _processingRequestIds.add(requestId));
    try {
      final res = await ApiService().acceptContactRequest(requestId);
      if (!mounted) return;
      if (res.data != null && res.data['success'] == true) {
        await _loadContacts();
        await _loadRequests();

        final senderMap = request?['sender'] as Map<String, dynamic>?;
        final senderName = ((senderMap?['fullName'] ?? senderMap?['full_name'] ?? request?['full_name'] ?? request?['fullName']) as String?)?.trim() ?? 'User';
        final senderUserId = request?['user_id'] ?? senderMap?['userId'] ?? senderMap?['id'];

        if (mounted) {
          showContactRequestAcceptedDialog(
            context: context,
            name: senderName,
            onMessage: senderUserId != null
                ? () {
                    final photo = senderMap?['profileImage'] ?? senderMap?['profile_image'] ?? request?['profile_image'] ?? request?['profileImage'];
                    final contact = _contacts.firstWhere(
                      (c) => c.userId == senderUserId || c.id == senderUserId,
                      orElse: () => ContactModel(
                        id: _parseId(senderUserId) ?? 0,
                        userId: _parseId(senderUserId) ?? 0,
                        fullName: senderName,
                        email: request?['email'] ?? '',
                        profilePhoto: photo?.toString(),
                        profileImage: photo?.toString(),
                      ),
                    );
                    _openChat(contact);
                  }
                : null,
            onOkay: () {
              _loadContacts();
              _loadRequests();
            },
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(res.data?['message'] ?? 'Unable to accept contact request. Please try again.'),
            backgroundColor: const Color(0xFFDC2626),
          ),
        );
      }
    } catch (e) {
      debugPrint('[Contacts] Accept error: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to accept contact request. Please try again.'),
          backgroundColor: Color(0xFFDC2626),
        ),
      );
    } finally {
      if (mounted) setState(() => _processingRequestIds.remove(requestId));
    }
  }

  Future<void> _handleRejectRequest(int requestId, {Map<String, dynamic>? request}) async {
    if (_processingRequestIds.contains(requestId)) return;
    setState(() => _processingRequestIds.add(requestId));
    try {
      final res = await ApiService().rejectContactRequest(requestId);
      if (!mounted) return;
      if (res.data != null && res.data['success'] == true) {
        await _loadRequests();

        final senderMap = request?['sender'] as Map<String, dynamic>?;
        final senderName = ((senderMap?['fullName'] ?? senderMap?['full_name'] ?? request?['full_name'] ?? request?['fullName']) as String?)?.trim() ?? 'User';

        if (mounted) {
          showContactRequestRejectedDialog(
            context: context,
            name: senderName,
            onOkay: () {
              _loadRequests();
            },
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(res.data?['message'] ?? 'Unable to reject contact request. Please try again.'),
            backgroundColor: const Color(0xFFDC2626),
          ),
        );
      }
    } catch (e) {
      debugPrint('[Contacts] Reject error: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to reject contact request. Please try again.'),
          backgroundColor: Color(0xFFDC2626),
        ),
      );
    } finally {
      if (mounted) setState(() => _processingRequestIds.remove(requestId));
    }
  }

  Future<void> _handleCancelRequest(int requestId, {Map<String, dynamic>? request}) async {
    try {
      final res = await ApiService().cancelContactRequest(requestId);
      if (!mounted) return;
      if (res.data != null && res.data['success'] == true) {
        await _loadRequests();

        final receiverMap = request?['receiver'] as Map<String, dynamic>?;
        final receiverName = ((receiverMap?['fullName'] ?? receiverMap?['full_name'] ?? request?['full_name'] ?? request?['fullName']) as String?)?.trim() ?? 'User';

        if (mounted) {
          showContactRequestCancelledDialog(
            context: context,
            name: receiverName,
            onOkay: () {
              _loadRequests();
            },
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(res.data?['message'] ?? 'Could not cancel request'),
            backgroundColor: const Color(0xFFDC2626),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed: $e')),
      );
    }
  }

  Future<void> _openChat(ContactModel contact) async {
    // We must first get or create the real conversation from the backend.
    // contact.id = contacts table row id (NOT a conversation id)
    // contact.userId = the other user's actual user id (needed for recipientId)
    final recipientId = contact.userId > 0 ? contact.userId : contact.id;

    // Show a brief loading indicator
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Opening chat...'),
        duration: Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );

    try {
      final res = await ApiService().createConversation({
        'type': 'DIRECT',
        'recipientId': recipientId,
      });

      if (!mounted) return;

      final data = res.data?['data'];
      if (data == null || data['conversationId'] == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open chat. Please try again.'),
            backgroundColor: Color(0xFFDC2626),
          ),
        );
        return;
      }

      final convId = data['conversationId'] is int
          ? data['conversationId'] as int
          : int.tryParse(data['conversationId'].toString()) ?? 0;

      if (convId == 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Invalid conversation. Please try again.'),
            backgroundColor: Color(0xFFDC2626),
          ),
        );
        return;
      }

      final conv = ConversationModel(
        id: convId,
        uuid: data['uuid']?.toString() ?? 'conv-$convId',
        conversationType: 'DIRECT',
        name: contact.fullName,
        image: contact.profilePhoto ?? contact.profileImage,
        directUser: UserModel(
          id: recipientId,
          uuid: contact.uuid ?? '',
          email: contact.email,
          role: 'USER',
          fullName: contact.fullName,
          username: contact.username,
          phoneNumber: contact.phoneNumber,
          profileImage: contact.profilePhoto ?? contact.profileImage,
          isOnline: contact.isOnline,
          lastSeen: contact.lastSeen,
        ),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ChatRoomScreen(conversation: conv),
        ),
      );
    } catch (e) {
      debugPrint('[Contacts] _openChat error: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open chat. Please try again.'),
          backgroundColor: Color(0xFFDC2626),
        ),
      );
    }
  }

  void _startCall(ContactModel contact, {bool isVideo = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Starting ${isVideo ? 'video' : 'voice'} call with ${contact.fullName}...',
          style: GoogleFonts.inter(),
        ),
        backgroundColor: const Color(0xFF6C4DF6),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showProfileModal(ContactModel contact) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ContactProfileModal(
        contact: contact,
        onMessage: () => _openChat(contact),
        onVoiceCall: () => _startCall(contact, isVideo: false),
        onVideoCall: () => _startCall(contact, isVideo: true),
        onRemove: () => _confirmRemove(contact),
        onBlock: () => _confirmBlock(contact),
      ),
    );
  }

  void _confirmRemove(ContactModel contact) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Remove Contact', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700)),
        content: Text('Are you sure you want to remove ${contact.fullName} from your contacts?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Color(0xFF6B7280))),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {
                _contacts.removeWhere((c) => c.id == contact.id);
                _applyFilterAndSort();
              });
              try {
                ApiService().deleteContact(contact.userId > 0 ? contact.userId : contact.id);
              } catch (_) {}
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${contact.fullName} removed')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFDC2626)),
            child: const Text('Remove', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _confirmBlock(ContactModel contact) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Block Contact', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700)),
        content: Text('Are you sure you want to block ${contact.fullName}? They will not be able to message or call you.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Color(0xFF6B7280))),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {
                for (var i = 0; i < _contacts.length; i++) {
                  if (_contacts[i].id == contact.id) {
                    _contacts[i] = _contacts[i].copyWith(
                      relationshipStatus: 'BLOCKED',
                      isBlocked: true,
                    );
                  }
                }
                _applyFilterAndSort();
              });
              try {
                ApiService().blockUser(contact.userId > 0 ? contact.userId : contact.id);
              } catch (_) {}
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${contact.fullName} has been blocked')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFDC2626)),
            child: const Text('Block', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _unblockContact(ContactModel contact) {
    setState(() {
      for (var i = 0; i < _contacts.length; i++) {
        if (_contacts[i].id == contact.id) {
          _contacts[i] = _contacts[i].copyWith(
            relationshipStatus: 'ACCEPTED',
            isBlocked: false,
          );
        }
      }
      _applyFilterAndSort();
    });
    try {
      ApiService().unblockUser(contact.userId > 0 ? contact.userId : contact.id);
    } catch (_) {}
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${contact.fullName} unblocked')),
    );
  }

  Map<String, List<ContactModel>> _getGroupedContacts() {
    final Map<String, List<ContactModel>> map = {};
    for (final c in _filteredContacts) {
      final letter = c.fullName.isNotEmpty
          ? c.fullName[0].toUpperCase()
          : '#';
      if (!map.containsKey(letter)) {
        map[letter] = [];
      }
      map[letter]!.add(c);
    }
    return map;
  }

  Widget _buildContactsContent() {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Stack(
      children: [
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isDark
                    ? [
                        Colors.black,
                        Colors.black,
                        Colors.black,
                      ]
                    : [
                        const Color(0xFFFFFFFF),
                        const Color(0xFFFCFBFF),
                        const Color(0xFFF7F4FF),
                      ],
              ),
            ),
          ),
        ),
        // Decorative flowing lavender waves at bottom behind content
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 140,
          child: const BottomLavenderWaves(),
        ),
        SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!widget.isTabMode)
                ContactsHeader(
                userAvatarUrl: _currentUser?['profilePhoto'],
                isOnline: true,
                onSearchTap: () {
                  setState(() {
                    _isSearching = !_isSearching;
                    if (!_isSearching) {
                      _searchQuery = '';
                      _applyFilterAndSort();
                    }
                  });
                },
                onMoreTap: _showMoreMenu,
                onProfileTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  );
                },
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => refreshData(isPull: true),
                  color: const Color(0xFF6C4DF6),
                  child: CustomScrollView(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                    slivers: [
              if (_isSearching)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: TextField(
                      autofocus: true,
                      decoration: InputDecoration(
                        hintText: 'Search contacts by name, username, email...',
                        hintStyle: GoogleFonts.inter(
                          fontSize: 14,
                          color: const Color(0xFF9CA3AF),
                        ),
                        prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF6C4DF6)),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded, size: 18),
                                onPressed: () {
                                  setState(() {
                                    _searchQuery = '';
                                    _applyFilterAndSort();
                                  });
                                },
                              )
                            : null,
                        filled: true,
                        fillColor: isDark ? const Color(0xFF161616) : const Color(0xFFF7F4FF),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onChanged: (val) {
                        _searchQuery = val;
                        _applyFilterAndSort();
                      },
                    ),
                  ),
                ),
              const SliverToBoxAdapter(
                child: YourPeopleBanner(),
              ),
              SliverToBoxAdapter(
                child: AddContactCard(
                  onAddContact: _handleAddContact,
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 14)),
              SliverToBoxAdapter(
                child: ContactFilterChips(
                  selectedFilter: _selectedFilter,
                  requestCount: _incomingRequests.length,
                  onFilterSelected: (filter) {
                    setState(() {
                      _selectedFilter = filter;
                      _applyFilterAndSort();
                    });
                  },
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 18)),
              if (_selectedFilter != 'Requests')
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _selectedFilter == 'Blocked'
                              ? 'Blocked (${_filteredContacts.length})'
                              : 'Contacts (${_filteredContacts.length})',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            setState(() {
                              _isAscending = !_isAscending;
                              _applyFilterAndSort();
                            });
                          },
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: Row(
                              children: [
                                Icon(
                                  _isAscending
                                      ? Icons.arrow_downward_rounded
                                      : Icons.arrow_upward_rounded,
                                  size: 16,
                                  color: const Color(0xFF6C4DF6),
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  _isAscending ? 'A-Z' : 'Z-A',
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF6C4DF6),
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
              if (_selectedFilter == 'Requests') ...[
                if (_incomingRequests.isEmpty && _sentRequests.isEmpty)
                  SliverToBoxAdapter(
                    child: _buildEmptyState(
                      title: 'No pending requests',
                      subtitle: 'When people send you contact requests, they will appear here.',
                    ),
                  )
                else ...[
                  if (_incomingRequests.isNotEmpty) ...[
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        child: Text(
                          'Incoming Requests',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF6B7280),
                          ),
                        ),
                      ),
                    ),
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final req = _incomingRequests[index];
                          // Backend returns 'request_id' (aliased from cr.id)
                          final requestId = _parseId(req['request_id']);
                          final isProcessing = requestId != null && _processingRequestIds.contains(requestId);
                          return ContactRequestItem(
                            request: req,
                            isIncoming: true,
                            isProcessing: isProcessing,
                            onAccept: () {
                              if (requestId == null) {
                                debugPrint('[Contacts] Cannot accept: request_id is null. Full object: $req');
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Unable to accept: invalid request data.'),
                                    backgroundColor: Color(0xFFDC2626),
                                  ),
                                );
                                return;
                              }
                                _handleAcceptRequest(requestId, request: req);
                            },
                            onReject: () {
                              if (requestId == null) {
                                debugPrint('[Contacts] Cannot reject: request_id is null. Full object: $req');
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Unable to reject: invalid request data.'),
                                    backgroundColor: Color(0xFFDC2626),
                                  ),
                                );
                                return;
                              }
                              _handleRejectRequest(requestId, request: req);
                            },
                          );
                        },
                        childCount: _incomingRequests.length,
                      ),
                    ),
                  ],
                  if (_sentRequests.isNotEmpty) ...[
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                        child: Text(
                          'Sent Requests',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF6B7280),
                          ),
                        ),
                      ),
                    ),
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final req = _sentRequests[index];
                          // Backend returns 'request_id' (aliased from cr.id)
                          final requestId = _parseId(req['request_id']);
                          return ContactRequestItem(
                            request: req,
                            isIncoming: false,
                            isProcessing: false,
                            onAccept: () {},
                            onReject: () {},
                            onCancel: () {
                              if (requestId == null) return;
                              _handleCancelRequest(requestId, request: req);
                            },
                          );
                        },
                        childCount: _sentRequests.length,
                      ),
                    ),
                  ],
                ],
              ] else if (_selectedFilter == 'Blocked') ...[
                if (_filteredContacts.isEmpty)
                  SliverToBoxAdapter(
                    child: _buildEmptyState(
                      title: 'No blocked users',
                      subtitle: 'Blocked contacts will be listed here.',
                    ),
                  )
                else
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final contact = _filteredContacts[index];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: const Color(0xFFEDE7FF),
                            child: Text(contact.fullName[0]),
                          ),
                          title: Text(contact.fullName),
                          subtitle: Text(contact.displayUsername),
                          trailing: TextButton(
                            onPressed: () => _unblockContact(contact),
                            child: const Text('Unblock', style: TextStyle(color: Color(0xFF6C4DF6), fontWeight: FontWeight.bold)),
                          ),
                        );
                      },
                      childCount: _filteredContacts.length,
                    ),
                  ),
              ] else ...[
                if (_isLoading)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF6C4DF6),
                          strokeWidth: 2.5,
                        ),
                      ),
                    ),
                  )
                else if (_filteredContacts.isEmpty)
                  SliverToBoxAdapter(
                    child: _buildEmptyState(
                      title: 'No contacts found',
                      subtitle: 'Add people using their email address to start chatting.',
                      showAddBtn: true,
                    ),
                  )
                else
                  _buildGroupedContactsSliver(),
              ],
              const SliverToBoxAdapter(
                child: SizedBox(height: 120),
              ),
            ],
          ),
        ),
      ),
    ],
  ),
),
        Positioned(
          bottom: 24,
          right: 20,
          child: AddContactFab(
            onPressed: () {
              _scrollController.animateTo(
                150,
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOut,
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isTabMode) {
      return _buildContactsContent();
    }
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: _buildContactsContent(),
      bottomNavigationBar: ChattrixBottomNav(
        currentIndex: 2,
        unreadChatsCount: 0,
        onTap: (index) {
          if (index == 2) return;
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const ChatsScreen()),
            );
          } else if (index == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const CallsScreen()),
            );
          } else if (index == 3) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            );
          }
        },
      ),
    );
  }

  Widget _buildGroupedContactsSliver() {
    final grouped = _getGroupedContacts();
    final letters = grouped.keys.toList();

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final letter = letters[index];
          final contactsInLetter = grouped[letter] ?? [];

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 20, top: 12, bottom: 4),
                child: Text(
                  letter,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),
              ...contactsInLetter.map((contact) {
                return ContactListItem(
                  contact: contact,
                  onMessage: () => _openChat(contact),
                  onVoiceCall: () => _startCall(contact, isVideo: false),
                  onVideoCall: () => _startCall(contact, isVideo: true),
                  onViewProfile: () => _showProfileModal(contact),
                  onRemove: () => _confirmRemove(contact),
                  onBlock: () => _confirmBlock(contact),
                );
              }),
            ],
          );
        },
        childCount: letters.length,
      ),
    );
  }

  Widget _buildEmptyState({
    required String title,
    required String subtitle,
    bool showAddBtn = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 40),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFF161616)
                  : const Color(0xFFF7F4FF),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.people_outline_rounded,
              size: 48,
              color: Color(0xFF6C4DF6),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 13,
              color: const Color(0xFF6B7280),
            ),
          ),
          if (showAddBtn) ...[
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                _scrollController.animateTo(
                  150,
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeOut,
                );
              },
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text('Add Contact', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C4DF6),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showMoreMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.refresh_rounded, color: Color(0xFF6C4DF6)),
                title: Text('Refresh Contacts', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                onTap: () {
                  Navigator.pop(ctx);
                  _loadInitialData();
                },
              ),
              ListTile(
                leading: const Icon(Icons.sort_by_alpha_rounded, color: Color(0xFF6C4DF6)),
                title: Text('Sort Contacts (A-Z)', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                onTap: () {
                  Navigator.pop(ctx);
                  setState(() {
                    _isAscending = !_isAscending;
                    _applyFilterAndSort();
                  });
                },
              ),
              ListTile(
                leading: const Icon(Icons.share_rounded, color: Color(0xFF6C4DF6)),
                title: Text('Invite Friends to Chattrix', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                onTap: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Invite link copied!')),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
