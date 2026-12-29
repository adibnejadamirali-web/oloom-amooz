import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/state/app_controller.dart';
import '../../core/widgets/glass_card.dart';

class FoodChainGame extends StatefulWidget {
  const FoodChainGame({super.key});

  @override
  State<FoodChainGame> createState() => _FoodChainGameState();
}

class _FoodChainGameState extends State<FoodChainGame> {
  static const _correctOrder = [
    'گیاه سبز (تولیدکننده)',
    'ملخ (مصرف‌کننده اول)',
    'قورباغه (مصرف‌کننده دوم)',
    'مار (مصرف‌کننده سوم)',
    'عقاب (مصرف‌کننده نهایی)',
  ];

  late List<String> _items;
  bool _checked = false;
  bool _won = false;

  @override
  void initState() {
    super.initState();
    _reset();
  }

  void _reset() {
    _items = List.of(_correctOrder)..shuffle();
    _checked = false;
    _won = false;
  }

  Future<void> _check() async {
    bool ok = true;
    for (int i = 0; i < _correctOrder.length; i++) {
      if (_items[i] != _correctOrder[i]) {
        ok = false;
        break;
      }
    }
    setState(() {
      _checked = true;
      _won = ok;
    });
    if (ok) {
      await context.read<AppController>().awardXp(30, 'game_played');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('چالش زنجیره غذایی')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const ScienceCard(
              child: Text(
                'موارد زیر را با کشیدن و رهاکردن (Drag & Drop) از تولیدکننده به مصرف‌کننده نهایی مرتب کن:',
                style: TextStyle(fontWeight: FontWeight.w700, height: 1.5),
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: ReorderableListView.builder(
                itemCount: _items.length,
                onReorder: (oldIdx, newIdx) {
                  setState(() {
                    if (newIdx > oldIdx) newIdx -= 1;
                    final moved = _items.removeAt(oldIdx);
                    _items.insert(newIdx, moved);
                    _checked = false;
                  });
                },
                itemBuilder: (_, i) {
                  final rightSpot = _checked && _items[i] == _correctOrder[i];
                  return Padding(
                    key: ValueKey(_items[i]),
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ScienceCard(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 14),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 14,
                            backgroundColor: _checked
                                ? (rightSpot
                                    ? const Color(0xFF10B981)
                                    : Colors.redAccent)
                                : null,
                            child: Text('${i + 1}',
                                style: const TextStyle(fontSize: 12)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(_items[i],
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                          ),
                          const Icon(Icons.drag_handle_rounded),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            if (_checked)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  _won
                      ? 'عالی! زنجیره غذایی کاملاً درست است! (+30 XP)'
                      : 'هنوز چند مورد جابه‌جاست؛ کارت‌های قرمز را دوباره مرتب کن!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: _won ? const Color(0xFF10B981) : Colors.redAccent,
                  ),
                ),
              ),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => setState(_reset),
                    child: const Text('شروع مجدد'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _check,
                    child: const Text('بررسی ترتیب'),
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
