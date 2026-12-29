import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/state/app_controller.dart';
import '../../core/widgets/glass_card.dart';

class ElementMatchGame extends StatefulWidget {
  const ElementMatchGame({super.key});

  @override
  State<ElementMatchGame> createState() => _ElementMatchGameState();
}

class _ElementMatchGameState extends State<ElementMatchGame> {
  static const _elements = [
    ('H', 'هیدروژن'),
    ('O', 'اکسیژن'),
    ('C', 'کربن'),
    ('N', 'نیتروژن'),
    ('Fe', 'آهن'),
    ('Au', 'طلا'),
    ('Ag', 'نقره'),
    ('Cu', 'مس'),
    ('Na', 'سدیم'),
    ('Cl', 'کلر'),
    ('Ca', 'کلسیم'),
    ('He', 'هلیوم'),
  ];

  final _rng = Random();
  late List<(String, String)> _roundPool;
  int _round = 0;
  int _score = 0;
  String? _feedback;
  bool _done = false;
  late List<String> _options;

  @override
  void initState() {
    super.initState();
    _startNewGame();
  }

  void _startNewGame() {
    _roundPool = List.of(_elements)..shuffle(_rng);
    _roundPool = _roundPool.take(6).toList();
    _round = 0;
    _score = 0;
    _done = false;
    _feedback = null;
    _buildOptions();
  }

  void _buildOptions() {
    final correct = _roundPool[_round].$2;
    final distractors = _elements
        .map((e) => e.$2)
        .where((name) => name != correct)
        .toList()
      ..shuffle(_rng);
    _options = [correct, ...distractors.take(3)]..shuffle(_rng);
  }

  Future<void> _pick(String choice) async {
    final correct = _roundPool[_round].$2;
    final isRight = choice == correct;
    setState(() {
      if (isRight) _score++;
      _feedback = isRight ? 'آفرین! درست بود ✅' : 'پاسخ صحیح: $correct';
    });
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;
    if (_round + 1 < _roundPool.length) {
      setState(() {
        _round++;
        _feedback = null;
        _buildOptions();
      });
    } else {
      await context.read<AppController>().awardXp(25, 'game_played');
      if (mounted) setState(() => _done = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('جفت‌سازی عناصر شیمیایی')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: _done
            ? Center(
                child: ScienceCard(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.emoji_events_rounded,
                          size: 64, color: Colors.amber),
                      const SizedBox(height: 12),
                      Text(
                        'امتیاز شما: $_score از ${_roundPool.length}',
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 6),
                      const Text('+25 XP یادگیری ثبت شد!'),
                      const SizedBox(height: 18),
                      ElevatedButton(
                        onPressed: () => setState(_startNewGame),
                        child: const Text('بازی دوباره'),
                      ),
                    ],
                  ),
                ),
              )
            : Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('سؤال ${_round + 1} از ${_roundPool.length}',
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      Chip(label: Text('امتیاز: $_score')),
                    ],
                  ),
                  const SizedBox(height: 24),
                  ScienceCard(
                    gradient: LinearGradient(
                      colors: [scheme.primary, scheme.secondary],
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 42),
                    child: Center(
                      child: Column(
                        children: [
                          const Text(
                            'این نماد متعلق به کدام عنصر است؟',
                            style: TextStyle(color: Colors.white70),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _roundPool[_round].$1,
                            style: const TextStyle(
                              fontSize: 64,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (_feedback != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        _feedback!,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  GridView.count(
                    shrinkWrap: true,
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 2.2,
                    children: _options
                        .map(
                          (opt) => ElevatedButton(
                            onPressed: _feedback != null ? null : () => _pick(opt),
                            child: Text(opt, style: const TextStyle(fontSize: 16)),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
      ),
    );
  }
}
