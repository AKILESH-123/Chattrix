import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:chattrix/core/services/api_service.dart';

/// Individual Game Page with game-specific Invite Friends flow,
/// Play button, and invitations filtered strictly to this game.
class GameDetailScreen extends StatefulWidget {
  final String gameKey;
  final String name;
  final String description;
  final int minPlayers;
  final int maxPlayers;
  final IconData icon;
  final Color color;
  final Widget? playScreen;
  final VoidCallback onInviteFriends;

  const GameDetailScreen({
    super.key,
    required this.gameKey,
    required this.name,
    required this.description,
    required this.minPlayers,
    required this.maxPlayers,
    required this.icon,
    required this.color,
    required this.playScreen,
    required this.onInviteFriends,
  });

  @override
  State<GameDetailScreen> createState() => _GameDetailScreenState();
}

class _GameDetailScreenState extends State<GameDetailScreen> {
  bool _loading = true;
  List<dynamic> _invitations = [];

  @override
  void initState() {
    super.initState();
    _loadGameInvitations();
  }

  Future<void> _loadGameInvitations() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService().dio.get('/games/invitations');
      if (mounted && res.data?['success'] == true) {
        final all = (res.data['data']['invitations'] as List?) ?? [];
        setState(() {
          _invitations =
              all.where((i) => i['game_key'] == widget.gameKey).toList();
        });
      }
    } catch (_) {
      // Offline / backend unavailable
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _respond(int id, String action) async {
    try {
      await ApiService().dio.post('/games/invitations/$id/$action');
      await _loadGameInvitations();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Invitation ${action}ed.')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not update invitation.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF191F2D) : Colors.white;
    final borderColor =
        isDark ? const Color(0xFF2B3247) : const Color(0xFFEDE7FF);
    final textMain = Theme.of(context).colorScheme.onSurface;
    final textSub = isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);
    final playerLabel = widget.minPlayers == widget.maxPlayers
        ? '${widget.minPlayers} Players'
        : '${widget.minPlayers}–${widget.maxPlayers} Players';

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          widget.name,
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        ),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadGameInvitations,
            tooltip: 'Refresh invitations',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadGameInvitations,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Hero Game Card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: borderColor),
              ),
              child: Column(
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: widget.color.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(widget.icon, size: 40, color: widget.color),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.name,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: textMain,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.description,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(fontSize: 13, color: textSub),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: widget.color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      playerLabel,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: widget.color,
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: widget.onInviteFriends,
                      icon: const Icon(Icons.person_add_alt_1_rounded),
                      label: Text(
                        'Invite Friends',
                        style: GoogleFonts.inter(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7047EB),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                  if (widget.playScreen != null) ...[
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => widget.playScreen!,
                            ),
                          );
                        },
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: Text(
                          'Play Now',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: widget.color,
                          side: BorderSide(color: widget.color),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 22),

            // Game-Specific Invitations
            Text(
              'Invitations for ${widget.name}',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
                color: textMain,
              ),
            ),
            const SizedBox(height: 10),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_invitations.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderColor),
                ),
                child: Text(
                  'No invitations for ${widget.name} yet.\nTap "Invite Friends" to start a private room!',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(fontSize: 12.5, color: textSub),
                ),
              )
            else
              ..._invitations.map((inv) {
                final status = (inv['status'] ?? 'pending').toString();
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: borderColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${inv['sender_name'] ?? 'Friend'} • Room ${inv['room_code'] ?? '-'}',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: textMain,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Status: ${status.toUpperCase()}',
                        style: GoogleFonts.inter(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: status == 'accepted'
                              ? const Color(0xFF10B981)
                              : status == 'pending'
                                  ? const Color(0xFFF59E0B)
                                  : textSub,
                        ),
                      ),
                      if (status == 'pending') ...[
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () =>
                                    _respond(inv['id'] as int, 'accept'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF10B981),
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                ),
                                child: const Text('Accept'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () =>
                                    _respond(inv['id'] as int, 'reject'),
                                child: const Text('Decline'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
