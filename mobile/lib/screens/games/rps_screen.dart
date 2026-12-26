import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class RpsScreen extends StatefulWidget {
  const RpsScreen({super.key});

  @override
  State<RpsScreen> createState() => _RpsScreenState();
}

class _RpsScreenState extends State<RpsScreen> {
  String? _p1Pick;
  String? _p2Pick;
  int _p1Score = 0;
  int _p2Score = 0;
  String _result = 'Player 1, pick secretly!';
  bool _revealed = false;

  static const _options = [
    ('rock', '🪨', 'Rock'),
    ('paper', '📄', 'Paper'),
    ('scissors', '✂️', 'Scissors'),
  ];

  void _choose(String choice) {
    setState(() {
      if (_revealed) return;
      if (_p1Pick == null) {
        _p1Pick = choice;
        _result = 'Player 2, pick secretly!';
      } else if (_p2Pick == null) {
        _p2Pick = choice;
        _revealed = true;
        if (_p1Pick == _p2Pick) {
          _result = "Round Draw! Both picked $_p1Pick";
        } else if ((_p1Pick == 'rock' && _p2Pick == 'scissors') ||
            (_p1Pick == 'paper' && _p2Pick == 'rock') ||
            (_p1Pick == 'scissors' && _p2Pick == 'paper')) {
          _p1Score++;
          _result = 'Player 1 Wins Round! 🎉';
        } else {
          _p2Score++;
          _result = 'Player 2 Wins Round! 🎉';
        }
      }
    });
  }

  void _nextRound() {
    setState(() {
      _p1Pick = null;
      _p2Pick = null;
      _revealed = false;
      _result = 'Player 1, pick secretly!';
    });
  }

  void _resetMatch() {
    setState(() {
      _p1Score = 0;
      _p2Score = 0;
      _nextRound();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF191F2D) : Colors.white;
    final borderColor = isDark ? const Color(0xFF2B3247) : const Color(0xFFEDE7FF);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Rock Paper Scissors', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700)),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Scoreboard
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _scoreCol('Player 1', _p1Score, const Color(0xFF7047EB)),
                  Text('VS', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, color: Colors.grey)),
                  _scoreCol('Player 2', _p2Score, const Color(0xFFEC4899)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              _result,
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF7047EB),
              ),
            ),
            const SizedBox(height: 28),
            if (!_revealed)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: _options.map((o) {
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => _choose(o.$1),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 5),
                        padding: const EdgeInsets.symmetric(vertical: 22),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: borderColor, width: 1.5),
                        ),
                        child: Column(
                          children: [
                            Text(o.$2, style: const TextStyle(fontSize: 34)),
                            const SizedBox(height: 8),
                            Text(o.$3, style: GoogleFonts.inter(fontSize: 12.5, fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              )
            else
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _revealCard('Player 1', _p1Pick!, cardColor, borderColor),
                  _revealCard('Player 2', _p2Pick!, cardColor, borderColor),
                ],
              ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _revealed ? _nextRound : _resetMatch,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7047EB),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: Text(_revealed ? 'Next Round' : 'Reset Match', style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _scoreCol(String label, int score, Color color) => Column(
        children: [
          Text(label, style: GoogleFonts.inter(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 4),
          Text('$score', style: GoogleFonts.plusJakartaSans(fontSize: 30, fontWeight: FontWeight.w800, color: color)),
        ],
      );

  Widget _revealCard(String label, String pick, Color bg, Color border) {
    final emoji = pick == 'rock' ? '🪨' : pick == 'paper' ? '📄' : '✂️';
    return Container(
      width: 130,
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border),
      ),
      child: Column(
        children: [
          Text(label, style: GoogleFonts.inter(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 8),
          Text(emoji, style: const TextStyle(fontSize: 40)),
          const SizedBox(height: 6),
          Text(pick.toUpperCase(), style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
