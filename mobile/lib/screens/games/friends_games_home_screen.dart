import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:chattrix/core/services/api_service.dart';
import 'package:chattrix/screens/games/tic_tac_toe_screen.dart';
import 'package:chattrix/screens/games/rps_screen.dart';
import 'package:chattrix/screens/games/quiz_battle_screen.dart';
import 'package:chattrix/screens/games/draw_guess_screen.dart';
import 'package:chattrix/screens/games/game_detail_screen.dart';

class _GameMeta {
  final String key;
  final String name;
  final String description;
  final int minPlayers;
  final int maxPlayers;
  final IconData icon;
  final Color color;

  const _GameMeta({
    required this.key,
    required this.name,
    required this.description,
    required this.minPlayers,
    required this.maxPlayers,
    required this.icon,
    required this.color,
  });
}

const _defaultGames = <_GameMeta>[
  _GameMeta(
    key: 'tic_tac_toe',
    name: 'Tic-Tac-Toe',
    description: 'Classic 2-player X & O turn-based battle',
    minPlayers: 2,
    maxPlayers: 2,
    icon: Icons.grid_3x3_rounded,
    color: Color(0xFF7047EB),
  ),
  _GameMeta(
    key: 'rock_paper_scissors',
    name: 'Rock Paper Scissors',
    description: 'Simultaneous secret picks — Best of 3 or 5',
    minPlayers: 2,
    maxPlayers: 2,
    icon: Icons.front_hand_rounded,
    color: Color(0xFFEC4899),
  ),
  _GameMeta(
    key: 'quiz_battle',
    name: 'Quiz Battle',
    description: 'Fast-paced multiple-choice trivia for 2–8 friends',
    minPlayers: 2,
    maxPlayers: 8,
    icon: Icons.quiz_rounded,
    color: Color(0xFFF59E0B),
  ),
  _GameMeta(
    key: 'ludo',
    name: 'Ludo',
    description: 'Classic board game with dice rolls & captures',
    minPlayers: 2,
    maxPlayers: 4,
    icon: Icons.casino_rounded,
    color: Color(0xFF10B981),
  ),
  _GameMeta(
    key: 'draw_and_guess',
    name: 'Draw and Guess',
    description: 'One friend draws, everyone else races to guess',
    minPlayers: 2,
    maxPlayers: 8,
    icon: Icons.brush_rounded,
    color: Color(0xFF3B82F6),
  ),
];

/// Chattrix Friends Multiplayer Games Hub displayed inside the existing Games navbar tab.
class FriendsGamesHomeScreen extends StatefulWidget {
  const FriendsGamesHomeScreen({super.key});

  @override
  State<FriendsGamesHomeScreen> createState() => _FriendsGamesHomeScreenState();
}

class _FriendsGamesHomeScreenState extends State<FriendsGamesHomeScreen> {
  int _tab = 0; // 0: Games, 1: Invitations, 2: History
  bool _loadingInvites = false;
  bool _loadingHistory = false;
  List<dynamic> _invitations = [];
  List<dynamic> _history = [];

  @override
  void initState() {
    super.initState();
    _loadInvitations();
    _loadHistory();
  }

  Future<void> _loadInvitations() async {
    setState(() => _loadingInvites = true);
    try {
      final res = await ApiService().dio.get('/games/invitations');
      if (mounted && res.data?['success'] == true) {
        setState(() => _invitations = res.data['data']['invitations'] ?? []);
      }
    } catch (_) {
      // Offline / not yet deployed
    } finally {
      if (mounted) setState(() => _loadingInvites = false);
    }
  }

  Future<void> _loadHistory() async {
    setState(() => _loadingHistory = true);
    try {
      final res = await ApiService().dio.get('/games/history');
      if (mounted && res.data?['success'] == true) {
        setState(() => _history = res.data['data']['history'] ?? []);
      }
    } catch (_) {
    } finally {
      if (mounted) setState(() => _loadingHistory = false);
    }
  }

  Future<void> _openFriendPicker(_GameMeta game) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? const Color(0xFF171326) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _FriendInviteSheet(
        game: game,
        onInvited: () {
          _loadInvitations();
          setState(() => _tab = 1);
        },
      ),
    );
  }

  Future<void> _respondInvite(int id, String action) async {
    try {
      await ApiService().dio.post('/games/invitations/$id/$action');
      await _loadInvitations();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Invitation ${action}ed.'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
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
    final textMain = Theme.of(context).colorScheme.onSurface;
    final textSub = isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);
    final cardColor = isDark ? const Color(0xFF191F2D) : Colors.white;
    final borderColor =
        isDark ? const Color(0xFF2B3247) : const Color(0xFFEDE7FF);
    final pendingCount =
        _invitations.where((i) => i['status'] == 'pending').length;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Games',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: textMain,
                      ),
                    ),
                    Text(
                      'Play together, have fun.',
                      style: GoogleFonts.inter(fontSize: 12.5, color: textSub),
                    ),
                  ],
                ),
                if (pendingCount > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFF7047EB),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '$pendingCount pending',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Tabs: Games | Invitations | History
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF191F2D)
                    : const Color(0xFFF3EFFF),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  _tabChip('Games', 0, isDark),
                  _tabChip('Invitations', 1, isDark),
                  _tabChip('History', 2, isDark),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          Expanded(
            child: _tab == 0
                ? _buildGamesList(cardColor, borderColor, textMain, textSub)
                : _tab == 1
                    ? _buildInvitationsList(
                        cardColor, borderColor, textMain, textSub)
                    : _buildHistoryList(
                        cardColor, borderColor, textMain, textSub),
          ),
        ],
      ),
    );
  }

  Widget _tabChip(String label, int index, bool isDark) {
    final active = _tab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: active ? const Color(0xFF7047EB) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 12.5,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                color: active
                    ? Colors.white
                    : (isDark ? Colors.white60 : const Color(0xFF6B7280)),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGamesList(
      Color cardColor, Color borderColor, Color textMain, Color textSub) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 185),
      itemCount: _defaultGames.length,
      itemBuilder: (_, i) {
        final g = _defaultGames[i];
        Widget? playScreen;
        if (g.key == 'tic_tac_toe') {
          playScreen = const TicTacToeScreen();
        } else if (g.key == 'rock_paper_scissors') {
          playScreen = const RpsScreen();
        } else if (g.key == 'quiz_battle') {
          playScreen = const QuizBattleScreen();
        } else if (g.key == 'draw_and_guess') {
          playScreen = const DrawGuessScreen();
        }
        return InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => GameDetailScreen(
                  gameKey: g.key,
                  name: g.name,
                  description: g.description,
                  minPlayers: g.minPlayers,
                  maxPlayers: g.maxPlayers,
                  icon: g.icon,
                  color: g.color,
                  playScreen: playScreen,
                  onInviteFriends: () => _openFriendPicker(g),
                ),
              ),
            );
          },
          child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: g.color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(g.icon, color: g.color, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      g.name,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: textMain,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      g.description,
                      style: GoogleFonts.inter(fontSize: 12, color: textSub),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      g.minPlayers == g.maxPlayers
                          ? '${g.minPlayers} Players'
                          : '${g.minPlayers}–${g.maxPlayers} Players',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: g.color,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (g.key == 'tic_tac_toe' ||
                      g.key == 'rock_paper_scissors' ||
                      g.key == 'quiz_battle' ||
                      g.key == 'draw_and_guess')
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: SizedBox(
                        width: 72,
                        height: 32,
                        child: OutlinedButton(
                          onPressed: () {
                            Widget screen;
                            if (g.key == 'tic_tac_toe') {
                              screen = const TicTacToeScreen();
                            } else if (g.key == 'rock_paper_scissors') {
                              screen = const RpsScreen();
                            } else if (g.key == 'quiz_battle') {
                              screen = const QuizBattleScreen();
                            } else {
                              screen = const DrawGuessScreen();
                            }
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => screen),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.zero,
                            side: const BorderSide(color: Color(0xFF7047EB)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: Text(
                            'Play',
                            style: GoogleFonts.inter(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF7047EB),
                            ),
                          ),
                        ),
                      ),
                    ),
                  SizedBox(
                    width: 72,
                    height: 32,
                    child: ElevatedButton(
                      onPressed: () => _openFriendPicker(g),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7047EB),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        'Invite',
                        style: GoogleFonts.inter(
                            fontSize: 11.5, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          ),
        );
      },
    );
  }

  Widget _buildInvitationsList(
      Color cardColor, Color borderColor, Color textMain, Color textSub) {
    if (_loadingInvites) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_invitations.isEmpty) {
      return Center(
        child: Text(
          'No game invitations yet.\nInvite a Chattrix friend to play!',
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(fontSize: 13.5, color: textSub),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _loadInvitations,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 185),
        itemCount: _invitations.length,
        itemBuilder: (_, i) {
          final inv = _invitations[i];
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
                  '${inv['sender_name'] ?? 'Friend'} invited you to ${inv['game_name'] ?? 'Game'}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: textMain,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Room: ${inv['room_code'] ?? '-'} • Status: ${status.toUpperCase()}',
                  style: GoogleFonts.inter(fontSize: 11.5, color: textSub),
                ),
                if (status == 'pending') ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () =>
                              _respondInvite(inv['id'] as int, 'accept'),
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
                              _respondInvite(inv['id'] as int, 'reject'),
                          child: const Text('Decline'),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHistoryList(
      Color cardColor, Color borderColor, Color textMain, Color textSub) {
    if (_loadingHistory) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_history.isEmpty) {
      return Center(
        child: Text(
          'No matches played yet.',
          style: GoogleFonts.inter(fontSize: 13.5, color: textSub),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _loadHistory,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 185),
        itemCount: _history.length,
        itemBuilder: (_, i) {
          final h = _history[i];
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  h['game_name'] ?? 'Game',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: textMain,
                  ),
                ),
                Text(
                  '${(h['result_status'] ?? 'draw').toString().toUpperCase()} • ${h['score'] ?? 0} pts',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF7047EB),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _FriendInviteSheet extends StatefulWidget {
  final _GameMeta game;
  final VoidCallback onInvited;
  const _FriendInviteSheet({required this.game, required this.onInvited});

  @override
  State<_FriendInviteSheet> createState() => _FriendInviteSheetState();
}

class _FriendInviteSheetState extends State<_FriendInviteSheet> {
  bool _loading = true;
  bool _sending = false;
  List<dynamic> _friends = [];
  final Set<int> _selected = {};
  String _query = '';

  @override
  void initState() {
    super.initState();
    _fetchFriends();
  }

  Future<void> _fetchFriends() async {
    try {
      // Reuse existing live Chattrix Contacts endpoint first
      final res = await ApiService().dio.get('/contacts');
      if (mounted && res.data?['success'] == true) {
        final data = res.data['data'];
        final list = (data is Map
                ? (data['contacts'] ?? data['friends'] ?? data['items'])
                : data) as List? ??
            [];
        setState(() => _friends = list);
      }
    } catch (_) {
      // Fallback to /games/friends if available
      try {
        final res = await ApiService().dio.get('/games/friends');
        if (mounted && res.data?['success'] == true) {
          setState(() => _friends = res.data['data']['friends'] ?? []);
        }
      } catch (_) {}
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _send() async {
    if (_selected.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      final res = await ApiService().dio.post('/games/invitations', data: {
        'gameKey': widget.game.key,
        'recipientIds': _selected.toList(),
      });
      if (mounted) {
        Navigator.pop(context);
        widget.onInvited();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(res.data?['message'] ?? 'Invitation sent!'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to send invitation.')),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxInvite = widget.game.maxPlayers - 1;
    final filtered = _friends.where((f) {
      final name = (f['display_name'] ?? f['username'] ?? '').toString().toLowerCase();
      return name.contains(_query.trim().toLowerCase());
    }).toList();

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.65,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Invite Friends • ${widget.game.name}',
              style: GoogleFonts.plusJakartaSans(
                  fontSize: 17, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              'Select up to $maxInvite friend${maxInvite == 1 ? '' : 's'}',
              style: GoogleFonts.inter(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Search Chattrix friends...',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : filtered.isEmpty
                      ? const Center(
                          child: Text('No Chattrix contacts found.'))
                      : ListView.builder(
                          itemCount: filtered.length,
                          itemBuilder: (_, i) {
                            final f = filtered[i] is Map ? filtered[i] as Map : <String, dynamic>{};
                            final rawId = f['contact_user_id'] ?? f['user_id'] ?? f['id'];
                            final id = rawId is int ? rawId : int.tryParse('$rawId') ?? 0;
                            final displayName = (f['display_name'] ??
                                    f['full_name'] ??
                                    f['contact_name'] ??
                                    f['name'] ??
                                    f['username'] ??
                                    f['email'] ??
                                    'User')
                                .toString();
                            final isOnline = f['is_online'] == true || f['is_online'] == 1;
                            final checked = _selected.contains(id);
                            return CheckboxListTile(
                              value: checked,
                              activeColor: const Color(0xFF7047EB),
                              onChanged: id == 0
                                  ? null
                                  : (val) {
                                      setState(() {
                                        if (val == true && _selected.length < maxInvite) {
                                          _selected.add(id);
                                        } else {
                                          _selected.remove(id);
                                        }
                                      });
                                    },
                              title: Text(
                                displayName,
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                              subtitle: Text(
                                isOnline ? 'Online' : 'Offline',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: isOnline ? Colors.green : Colors.grey,
                                ),
                              ),
                            );
                          },
                        ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _selected.isEmpty || _sending ? null : _send,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7047EB),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: Text(
                  _sending
                      ? 'Sending...'
                      : 'Send Invitation (${_selected.length})',
                  style: GoogleFonts.inter(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
