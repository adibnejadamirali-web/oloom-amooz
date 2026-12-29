import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/state/app_controller.dart';
import '../../core/widgets/glass_card.dart';

class LabSorterGame extends StatefulWidget {
  const LabSorterGame({super.key});

  @override
  State<LabSorterGame> createState() => _LabSorterGameState();
}

class _LabSorterGameState extends State<LabSorterGame> {
  static const _items = [
    ('یخ', 'جامد'),
    ('اکسیژن', 'گاز'),
    ('آب', 'مایع'),
    ('سنگ', 'جامد'),
    ('شیر', 'مایع'),
    ('بخار آب', 'گاز'),
    ('آهن', 'جامد'),
    ('جیوه', 'مایع'),
    ('هلیوم', 'گاز'),
  ];

  late List<(String, String)> _deck;
  int _idx = 0;
  int _score = 0;
  bool _done = false;
  String? _status;

  @override
  void initState() {
    super.initState();
    _restart();
  }

  void _restart() {
    _deck = List.of(_items)..shuffle();
    _idx = 0;
    _score = 0;
    _done = false;
    _status = null;
  }

  Future<void> _guess(String category) async {
    final correct = _deck[_idx].$2;
    final ok = category == correct;
    setState(() {
      if (ok) _score++;
      _status = ok ? 'درست! 🎉' : 'در حالت عادی «$correct» است.';
    });
    await Future<void>.delayed(const Duration(milliseconds: 520));
    if (!mounted) return;
    if (_idx + 1 < _deck.length) {
      setState(() {
        _idx++;
        _status = null;
      });
    } else {
      await context.read<AppController>().awardXp(25, 'game_played');
      if (mounted) setState(() => _done = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('طبقه‌بندی حالت‌های ماده')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: _done
            ? Center(
                child: ScienceCard(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.bubble_chart_rounded,
                          size: 64, color: Color(0xFF7C3AED)),
                      const SizedBox(height: 12),
                      Text(
                        'نتیجه: $_score از ${_deck.length}',
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 6),
                      const Text('+25 XP به حسابت اضافه شد!'),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => setState(_restart),
                        child: const Text('بازی مجدد'),
                      ),
                    ],
                  ),
                ),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('${_idx + 1} / ${_deck.length}',
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 16),
                  ScienceCard(
                    padding: const EdgeInsets.symmetric(
                        vertical: 48, horizontal: 20),
                    child: Center(
                      child: Text(
                        _deck[_idx].$1,
                        style: const TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_status != null)
                    Text(_status!,
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 15)),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed:
                              _status != null ? null : () => _guess('جامد'),
                          child: const Text('جامد'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
                          onPressed:
                              _status != null ? null : () => _guess('مایع'),
                          child: const Text('مایع'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
                          onPressed:
                              _status != null ? null : () => _guess('گاز'),
                          child: const Text('گاز'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}
