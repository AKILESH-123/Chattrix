import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:chattrix/core/models/user_model.dart';
import 'package:chattrix/core/services/api_service.dart';
import 'package:chattrix/features/calls/active_call_screen.dart';

class NewCallScreen extends StatefulWidget {
  const NewCallScreen({super.key});

  @override
  State<NewCallScreen> createState() => _NewCallScreenState();
}

class _NewCallScreenState extends State<NewCallScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<UserModel> _contacts = [];
  List<UserModel> _searchResults = [];
  bool _isLoading = true;
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _fetchContacts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchContacts() async {
    try {
      setState(() => _isLoading = true);
      final res = await ApiService().getContacts();
      if (res.data != null && res.data['success'] == true) {
        final List list = res.data['data']['contacts'] ?? [];
        final items = list.map((c) {
          final u = c['contact_user'] ?? c;
          return UserModel.fromJson(u);
        }).toList();

        setState(() {
          _contacts = items;
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _performSearch(String query) async {
    final q = query.trim();
    if (q.isEmpty) {
      setState(() {
        _isSearching = false;
        _searchResults = [];
      });
      return;
    }

    setState(() => _isSearching = true);
    try {
      final res = await ApiService().searchUsers(q);
      if (res.data != null && res.data['success'] == true) {
        final List list = res.data['data']['users'] ?? [];
        setState(() {
          _searchResults = list.map((u) => UserModel.fromJson(u)).toList();
        });
      }
    } catch (_) {}
  }

  void _startCall(UserModel user, String callType) async {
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
        );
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

  @override
  Widget build(BuildContext context) {
    final list = _isSearching ? _searchResults : _contacts;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: Theme.of(context).colorScheme.onSurface, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'New Call',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ),
      body: Column(
        children: [
          // Search input
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFF7F4FF),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFEDE7FF)),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: _performSearch,
                style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF111827)),
                decoration: InputDecoration(
                  hintText: 'Search contacts, username, email...',
                  hintStyle: GoogleFonts.inter(fontSize: 13.5, color: const Color(0xFF9CA3AF)),
                  prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF6C4DF6), size: 20),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                ),
              ),
            ),
          ),

          const SizedBox(height: 8),

          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF6C4DF6)))
                : list.isEmpty
                    ? Center(
                        child: Text(
                          _isSearching ? 'No users found' : 'No contacts yet',
                          style: GoogleFonts.inter(color: const Color(0xFF667085), fontSize: 14),
                        ),
                      )
                    : ListView.separated(
                        itemCount: list.length,
                        separatorBuilder: (context, index) => const Divider(height: 1, indent: 76, color: Color(0xFFF3F4F6)),
                        itemBuilder: (context, index) {
                          final user = list[index];
                          return ListTile(
                            leading: CircleAvatar(
                              radius: 22,
                              backgroundColor: const Color(0xFFEDE7FF),
                              child: Text(
                                user.fullName?.isNotEmpty == true
                                    ? user.fullName![0].toUpperCase()
                                    : (user.username?.isNotEmpty == true ? user.username![0].toUpperCase() : 'U'),
                                style: GoogleFonts.plusJakartaSans(
                                  color: const Color(0xFF6C4DF6),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            title: Text(
                              user.fullName ?? user.username ?? 'User',
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                            subtitle: Text(
                              user.username != null ? '@' : (user.email),
                              style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF667085)),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.phone_rounded, color: Color(0xFF6C4DF6), size: 20),
                                  onPressed: () => _startCall(user, 'VOICE'),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.videocam_rounded, color: Color(0xFF6C4DF6), size: 22),
                                  onPressed: () => _startCall(user, 'VIDEO'),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
