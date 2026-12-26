import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class _QuizQ {
  final String question;
  final List<String> options;
  final int answer;
  const _QuizQ(this.question, this.options, this.answer);
}

const _questions = <_QuizQ>[
  _QuizQ('Which planet is known as the Red Planet?', ['Venus', 'Mars', 'Jupiter', 'Saturn'], 1),
  _QuizQ('How many players are on a cricket team?', ['9', '10', '11', '12'], 2),
  _QuizQ('What is the capital of Japan?', ['Seoul', 'Beijing', 'Tokyo', 'Bangkok'], 2),
  _QuizQ('Which language powers Flutter apps?', ['Kotlin', 'Dart', 'Swift', 'Java'], 1),
  _QuizQ('What is the largest ocean on Earth?', ['Atlantic', 'Indian', 'Arctic', 'Pacific'], 3),
];

class QuizBattleScreen extends StatefulWidget {
  const QuizBattleScreen({super.key});

  @override
  State<QuizBattleScreen> createState() => _QuizBattleScreenState();
}

class _QuizBattleScreenState extends State<QuizBattleScreen> {
  int _index = 0;
  int _score = 0;
  int _timer = 15;
  int? _picked;
  bool _finished = false;
  Timer? _countdown;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _countdown?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _countdown?.cancel();
    _timer = 15;
    _countdown = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_timer <= 1) {
        t.cancel();
        _nextQuestion();
      } else {
        setState(() => _timer--);
      }
    });
  }

  void _select(int optIndex) {
    if (_picked != null) return;
    _countdown?.cancel();
    setState(() {
      _picked = optIndex;
      if (optIndex == _questions[_index].answer) {
        _score += 10;
      }
    });
    Future.delayed(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      _nextQuestion();
    });
  }

  void _nextQuestion() {
    if (_index + 1 >= _questions.length) {
      setState(() => _finished = true);
    } else {
      setState(() {
        _index++;
        _picked = null;
      });
      _startTimer();
    }
  }

  void _restart() {
    setState(() {
      _index = 0;
      _score = 0;
      _picked = null;
      _finished = false;
    });
    _startTimer();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF191F2D) : Colors.white;
    final borderColor = isDark ? const Color(0xFF2B3247) : const Color(0xFFEDE7FF);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Quiz Battle', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700)),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: _finished
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.emoji_events_rounded, size: 72, color: Color(0xFFF59E0B)),
                    const SizedBox(height: 16),
                    Text('Quiz Complete!', style: GoogleFonts.plusJakartaSans(fontSize: 24, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Text('Your Score: $_score / ${_questions.length * 10}',
                        style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700, color: const Color(0xFF7047EB))),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: _restart,
                      icon: const Icon(Icons.replay_rounded),
                      label: const Text('Play Again'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7047EB),
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Question ${_index + 1}/${_questions.length}',
                          style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: Colors.grey)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          color: _timer <= 5 ? const Color(0xFFEF4444) : const Color(0xFF7047EB),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text('${_timer}s • $_score pts',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: borderColor),
                    ),
                    child: Text(
                      _questions[_index].question,
                      style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...List.generate(4, (i) {
                    final q = _questions[_index];
                    Color bg = cardColor;
                    Color bdr = borderColor;
                    if (_picked != null) {
                      if (i == q.answer) {
                        bg = const Color(0xFF10B981).withValues(alpha: 0.16);
                        bdr = const Color(0xFF10B981);
                      } else if (i == _picked) {
                        bg = const Color(0xFFEF4444).withValues(alpha: 0.16);
                        bdr = const Color(0xFFEF4444);
                      }
                    }
                    return GestureDetector(
                      onTap: () => _select(i),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: bdr, width: 1.5),
                        ),
                        child: Text(q.options[i], style: GoogleFonts.inter(fontSize: 14.5, fontWeight: FontWeight.w600)),
                      ),
                    );
                  }),
                ],
              ),
      ),
    );
  }
}
