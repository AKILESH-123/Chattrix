import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TicTacToeScreen extends StatefulWidget {
  const TicTacToeScreen({super.key});

  @override
  State<TicTacToeScreen> createState() => _TicTacToeScreenState();
}

class _TicTacToeScreenState extends State<TicTacToeScreen> {
  List<String?> _board = List.filled(9, null);
  String _turn = 'X';
  String? _winner;
  bool _draw = false;
  List<int> _winLine = const [];

  static const _lines = [
    [0, 1, 2], [3, 4, 5], [6, 7, 8],
    [0, 3, 6], [1, 4, 7], [2, 5, 8],
    [0, 4, 8], [2, 4, 6],
  ];

  void _tap(int i) {
    if (_board[i] != null || _winner != null || _draw) return;
    setState(() {
      _board[i] = _turn;
      for (final l in _lines) {
        if (_board[l[0]] != null &&
            _board[l[0]] == _board[l[1]] &&
            _board[l[0]] == _board[l[2]]) {
          _winner = _turn;
          _winLine = l;
          return;
        }
      }
      if (!_board.contains(null)) {
        _draw = true;
        return;
      }
      _turn = _turn == 'X' ? 'O' : 'X';
    });
  }

  void _reset() {
    setState(() {
      _board = List.filled(9, null);
      _turn = 'X';
      _winner = null;
      _draw = false;
      _winLine = const [];
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textMain = Theme.of(context).colorScheme.onSurface;
    final cardColor = isDark ? const Color(0xFF191F2D) : Colors.white;
    final status = _winner != null
        ? 'Player $_winner Wins! 🎉'
        : _draw
            ? "It's a Draw!"
            : 'Turn: Player $_turn';

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Tic-Tac-Toe', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700)),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF7047EB).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                status,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF7047EB),
                ),
              ),
            ),
            const SizedBox(height: 28),
            AspectRatio(
              aspectRatio: 1,
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                ),
                itemCount: 9,
                itemBuilder: (_, i) {
                  final val = _board[i];
                  final isWin = _winLine.contains(i);
                  return GestureDetector(
                    onTap: () => _tap(i),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isWin
                            ? const Color(0xFF10B981).withValues(alpha: 0.18)
                            : cardColor,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isWin
                              ? const Color(0xFF10B981)
                              : (isDark ? const Color(0xFF2B3247) : const Color(0xFFEDE7FF)),
                          width: isWin ? 2.5 : 1.5,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          val ?? '',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 44,
                            fontWeight: FontWeight.w800,
                            color: val == 'X' ? const Color(0xFF7047EB) : const Color(0xFFEC4899),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _reset,
                icon: const Icon(Icons.replay_rounded),
                label: Text('Rematch', style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7047EB),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Pass & play locally or invite a friend from Games tab.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(fontSize: 12, color: textMain.withValues(alpha: 0.6)),
            ),
          ],
        ),
      ),
    );
  }
}
