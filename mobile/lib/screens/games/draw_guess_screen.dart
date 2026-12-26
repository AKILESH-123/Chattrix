import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class _StrokePoint {
  final Offset offset;
  final Color color;
  const _StrokePoint(this.offset, this.color);
}

class DrawGuessScreen extends StatefulWidget {
  const DrawGuessScreen({super.key});

  @override
  State<DrawGuessScreen> createState() => _DrawGuessScreenState();
}

class _DrawGuessScreenState extends State<DrawGuessScreen> {
  static const _words = ['APPLE', 'HOUSE', 'SMILE', 'SUN', 'TREE', 'CAR'];
  final List<_StrokePoint?> _points = [];
  final TextEditingController _guessCtrl = TextEditingController();
  Color _color = const Color(0xFF7047EB);
  int _wordIdx = 0;
  int _score = 0;
  String _feedback = '';

  @override
  void dispose() {
    _guessCtrl.dispose();
    super.dispose();
  }

  void _checkGuess() {
    final g = _guessCtrl.text.trim().toUpperCase();
    if (g.isEmpty) return;
    if (g == _words[_wordIdx]) {
      setState(() {
        _score += 20;
        _feedback = 'Correct! +20 pts 🎉';
        _wordIdx = (_wordIdx + 1) % _words.length;
        _points.clear();
        _guessCtrl.clear();
      });
    } else {
      setState(() => _feedback = 'Try again!');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = [
      const Color(0xFF7047EB),
      const Color(0xFFEF4444),
      const Color(0xFF10B981),
      const Color(0xFF111827),
    ];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Draw and Guess • $_score pts', style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w700)),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () => setState(() => _points.clear()),
            tooltip: 'Clear Canvas',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF7047EB).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                'Draw this word: ${_words[_wordIdx]}',
                style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, color: const Color(0xFF7047EB)),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: isDark ? const Color(0xFF2B3247) : const Color(0xFFEDE7FF), width: 2),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: GestureDetector(
                    onPanUpdate: (d) => setState(() => _points.add(_StrokePoint(d.localPosition, _color))),
                    onPanEnd: (_) => setState(() => _points.add(null)),
                    child: CustomPaint(
                      painter: _DrawPainter(_points),
                      size: Size.infinite,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: colors.map((c) {
                final sel = _color == c;
                return GestureDetector(
                  onTap: () => setState(() => _color = c),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    width: sel ? 32 : 26,
                    height: sel ? 32 : 26,
                    decoration: BoxDecoration(
                      color: c,
                      shape: BoxShape.circle,
                      border: Border.all(color: sel ? const Color(0xFFFBBF24) : Colors.black12, width: sel ? 3 : 1),
                    ),
                  ),
                );
              }).toList(),
            ),
            if (_feedback.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(_feedback, style: GoogleFonts.inter(fontWeight: FontWeight.w700, color: const Color(0xFF10B981))),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _guessCtrl,
                    decoration: InputDecoration(
                      hintText: 'Type your guess...',
                      filled: true,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                    ),
                    onSubmitted: (_) => _checkGuess(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _checkGuess,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7047EB),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Guess'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawPainter extends CustomPainter {
  final List<_StrokePoint?> points;
  _DrawPainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < points.length - 1; i++) {
      final a = points[i];
      final b = points[i + 1];
      if (a != null && b != null) {
        final p = Paint()
          ..color = a.color
          ..strokeWidth = 4.5
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(a.offset, b.offset, p);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DrawPainter oldDelegate) => true;
}
