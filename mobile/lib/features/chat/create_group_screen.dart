import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/services/api_service.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/models/conversation_model.dart';
import 'chat_room_screen.dart';

class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _groupNameController = TextEditingController();
  List<Map<String, dynamic>> _contacts = [];
  final List<Map<String, dynamic>> _selectedContacts = [];
  bool _isLoading = true;
  bool _isCreating = false;
  bool _isStepTwo = false; // Step 1: select contacts, Step 2: group name & photo

  @override
  void initState() {
    super.initState();
    _fetchContacts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _groupNameController.dispose();
    super.dispose();
  }

  Future<void> _fetchContacts() async {
    try {
      final res = await ApiService().getContacts();
      if (res.data != null && res.data['success'] == true) {
        final List raw = res.data['data']?['contacts'] ?? [];
        if (mounted) {
          setState(() {
            _contacts = raw.map((e) => Map<String, dynamic>.from(e)).toList();
            _isLoading = false;
          });
        }
      } else {
        if (mounted) setState(() => _isLoading = false);
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _resolveAvatar(String? path) {
    if (path == null || path.trim().isEmpty) return '';
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    final base = AppConstants.baseMediaUrl.endsWith('/')
        ? AppConstants.baseMediaUrl.substring(0, AppConstants.baseMediaUrl.length - 1)
        : AppConstants.baseMediaUrl;
    return '$base${path.startsWith('/') ? path : '/$path'}';
  }

  void _toggleContact(Map<String, dynamic> contact) {
    final contactId = contact['user_id'];
    setState(() {
      final idx = _selectedContacts.indexWhere((c) => c['user_id'] == contactId);
      if (idx >= 0) {
        _selectedContacts.removeAt(idx);
      } else {
        _selectedContacts.add(contact);
      }
    });
  }

  Future<void> _createGroup() async {
    final name = _groupNameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a group name')),
      );
      return;
    }

    setState(() => _isCreating = true);

    try {
      final memberIds = _selectedContacts.map((c) => c['user_id']).toList();
      final res = await ApiService().createConversation({
        'type': 'GROUP',
        'name': name,
        'memberIds': memberIds,
      });

      if (res.data != null && res.data['success'] == true) {
        final convId = res.data['data']?['conversationId'];
        // Fetch full conversation details to navigate
        final convRes = await ApiService().getConversationById(convId);
        if (convRes.data != null && convRes.data['success'] == true) {
          final convData = convRes.data['data']['conversation'];
          final model = ConversationModel.fromJson(convData);
          if (mounted) {
            Navigator.pop(context); // Close CreateGroupScreen
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ChatRoomScreen(conversation: model)),
            );
          }
          return;
        }
        if (mounted) Navigator.pop(context, true);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(res.data?['message'] ?? 'Failed to create group')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error creating group: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isCreating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;
    final textMain = theme.colorScheme.onSurface;
    final textSecondary = isDark ? const Color(0xFFA7B0C0) : const Color(0xFF64748B);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0B0F19) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: theme.colorScheme.surface,
        elevation: 0.5,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: textMain),
          onPressed: () {
            if (_isStepTwo) {
              setState(() => _isStepTwo = false);
            } else {
              Navigator.pop(context);
            }
          },
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'New group',
              style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: textMain),
            ),
            Text(
              _isStepTwo
                  ? 'Add subject'
                  : (_selectedContacts.isEmpty
                      ? 'Add participants'
                      : '${_selectedContacts.length} of ${_contacts.length} selected'),
              style: GoogleFonts.inter(fontSize: 12, color: textSecondary),
            ),
          ],
        ),
      ),
      floatingActionButton: _selectedContacts.isEmpty
          ? null
          : FloatingActionButton(
              backgroundColor: primaryColor,
              onPressed: () {
                if (!_isStepTwo) {
                  setState(() => _isStepTwo = true);
                } else {
                  _createGroup();
                }
              },
              child: _isCreating
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                    )
                  : Icon(_isStepTwo ? Icons.check_rounded : Icons.arrow_forward_rounded, color: Colors.white),
            ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF6366F1)))
          : _isStepTwo
              ? _buildStepTwo(context, isDark, primaryColor, textMain, textSecondary)
              : _buildStepOne(context, isDark, primaryColor, textMain, textSecondary),
    );
  }

  Widget _buildStepOne(
    BuildContext context,
    bool isDark,
    Color primaryColor,
    Color textMain,
    Color textSecondary,
  ) {
    final query = _searchController.text.trim().toLowerCase();
    final filteredContacts = _contacts.where((c) {
      final name = (c['custom_name'] ?? c['full_name'] ?? '').toString().toLowerCase();
      final phone = (c['phone_number'] ?? c['email'] ?? '').toString().toLowerCase();
      return name.contains(query) || phone.contains(query);
    }).toList();

    return Column(
      children: [
        // Selected contacts chips
        if (_selectedContacts.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: isDark ? const Color(0xFF131927) : Colors.white,
            child: SizedBox(
              height: 76,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _selectedContacts.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final contact = _selectedContacts[index];
                  final name = (contact['custom_name'] ?? contact['full_name'] ?? 'User').toString();
                  final photo = _resolveAvatar(contact['profile_image']);

                  return SizedBox(
                    width: 58,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Stack(
                          children: [
                            CircleAvatar(
                              radius: 22,
                              backgroundColor: primaryColor.withValues(alpha: 0.15),
                              backgroundImage: photo.isNotEmpty ? NetworkImage(photo) : null,
                              child: photo.isEmpty
                                  ? Text(
                                      name.isNotEmpty ? name[0].toUpperCase() : 'U',
                                      style: TextStyle(
                                        color: primaryColor,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    )
                                  : null,
                            ),
                            Positioned(
                              top: -2,
                              right: -2,
                              child: GestureDetector(
                                onTap: () => _toggleContact(contact),
                                child: Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFEF4444),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.close_rounded, size: 14, color: Colors.white),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          name,
                          style: TextStyle(fontSize: 11, color: textMain),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),

        // Search Field
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _searchController,
            onChanged: (val) => setState(() {}),
            style: TextStyle(color: textMain, fontSize: 14),
            decoration: InputDecoration(
              hintText: 'Search contacts...',
              hintStyle: TextStyle(color: textSecondary, fontSize: 14),
              prefixIcon: Icon(Icons.search_rounded, color: textSecondary, size: 20),
              filled: true,
              fillColor: isDark ? const Color(0xFF1E2433) : Colors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: isDark ? const Color(0xFF2E384D) : const Color(0xFFE2E8F0)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: isDark ? const Color(0xFF2E384D) : const Color(0xFFE2E8F0)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: primaryColor),
              ),
            ),
          ),
        ),

        // Contacts List
        Expanded(
          child: filteredContacts.isEmpty
              ? Center(
                  child: Text(
                    'No contacts found',
                    style: TextStyle(color: textSecondary),
                  ),
                )
              : ListView.builder(
                  itemCount: filteredContacts.length,
                  itemBuilder: (context, index) {
                    final contact = filteredContacts[index];
                    final contactId = contact['user_id'];
                    final isSelected = _selectedContacts.any((c) => c['user_id'] == contactId);
                    final name = (contact['custom_name'] ?? contact['full_name'] ?? 'User').toString();
                    final subtitle = (contact['about'] ?? contact['phone_number'] ?? contact['email'] ?? '').toString();
                    final photo = _resolveAvatar(contact['profile_image']);

                    return ListTile(
                      onTap: () => _toggleContact(contact),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                      leading: Stack(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: primaryColor.withValues(alpha: 0.15),
                            backgroundImage: photo.isNotEmpty ? NetworkImage(photo) : null,
                            child: photo.isEmpty
                                ? Text(
                                    name.isNotEmpty ? name[0].toUpperCase() : 'U',
                                    style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold, fontSize: 18),
                                  )
                                : null,
                          ),
                          if (isSelected)
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                padding: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  color: primaryColor,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 1.5),
                                ),
                                child: const Icon(Icons.check_rounded, size: 12, color: Colors.white),
                              ),
                            ),
                        ],
                      ),
                      title: Text(
                        name,
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: textMain),
                      ),
                      subtitle: subtitle.isNotEmpty
                          ? Text(
                              subtitle,
                              style: TextStyle(fontSize: 13, color: textSecondary),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            )
                          : null,
                      trailing: Checkbox(
                        value: isSelected,
                        activeColor: primaryColor,
                        shape: const CircleBorder(),
                        onChanged: (_) => _toggleContact(contact),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildStepTwo(
    BuildContext context,
    bool isDark,
    Color primaryColor,
    Color textMain,
    Color textSecondary,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Group avatar placeholder
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.camera_alt_rounded, color: primaryColor, size: 28),
              ),
              const SizedBox(width: 16),
              // Group subject input
              Expanded(
                child: TextField(
                  controller: _groupNameController,
                  autofocus: true,
                  style: TextStyle(color: textMain, fontSize: 16, fontWeight: FontWeight.w500),
                  decoration: InputDecoration(
                    hintText: 'Type group name here...',
                    hintStyle: TextStyle(color: textSecondary, fontSize: 15),
                    border: UnderlineInputBorder(
                      borderSide: BorderSide(color: primaryColor),
                    ),
                    focusedBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: primaryColor, width: 2),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Provide a group subject and optional group icon',
            style: TextStyle(fontSize: 13, color: textSecondary),
          ),
          const SizedBox(height: 28),
          Text(
            'Participants: ${_selectedContacts.length}',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: textMain),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _selectedContacts.map((c) {
              final name = (c['custom_name'] ?? c['full_name'] ?? 'User').toString();
              return Chip(
                backgroundColor: isDark ? const Color(0xFF1E2433) : const Color(0xFFEFF6FF),
                label: Text(name, style: TextStyle(color: textMain, fontSize: 13)),
                avatar: CircleAvatar(
                  backgroundColor: primaryColor,
                  child: Text(
                    name.isNotEmpty ? name[0].toUpperCase() : 'U',
                    style: const TextStyle(color: Colors.white, fontSize: 11),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
