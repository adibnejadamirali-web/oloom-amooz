import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/widgets/glass_card.dart';

class SmartToolsScreen extends StatefulWidget {
  const SmartToolsScreen({super.key});

  @override
  State<SmartToolsScreen> createState() => _SmartToolsScreenState();
}

class _SmartToolsScreenState extends State<SmartToolsScreen> {
  // Unit converter state
  final _valCtrl = TextEditingController(text: '100');
  String _convType = 'c_to_f';

  // Formula calculator state (Speed / Density / Force)
  final _aCtrl = TextEditingController(text: '60');
  final _bCtrl = TextEditingController(text: '2');
  String _formula = 'speed';

  // Periodic table quick search
  String _elemQuery = '';
  static const _periodic = [
    (1, 'H', 'هیدروژن', '1.008', 'نافلز'),
    (2, 'He', 'هلیوم', '4.003', 'گاز نجیب'),
    (6, 'C', 'کربن', '12.01', 'نافلز'),
    (7, 'N', 'نیتروژن', '14.01', 'نافلز'),
    (8, 'O', 'اکسیژن', '16.00', 'نافلز'),
    (11, 'Na', 'سدیم', '22.99', 'فلز قلیایی'),
    (12, 'Mg', 'منیزیم', '24.31', 'فلز'),
    (13, 'Al', 'آلومینیوم', '26.98', 'فلز'),
    (14, 'Si', 'سیلیسیم', '28.09', 'شبه‌فلز'),
    (16, 'S', 'گوگرد', '32.06', 'نافلز'),
    (17, 'Cl', 'کلر', '35.45', 'هالوژن'),
    (19, 'K', 'پتاسیم', '39.10', 'فلز قلیایی'),
    (20, 'Ca', 'کلسیم', '40.08', 'فلز'),
    (26, 'Fe', 'آهن', '55.85', 'فلز واسطه'),
    (29, 'Cu', 'مس', '63.55', 'فلز واسطه'),
    (47, 'Ag', 'نقره', '107.87', 'فلز واسطه'),
    (79, 'Au', 'طلا', '196.97', 'فلز واسطه'),
  ];

  // Study Stopwatch
  Timer? _timer;
  int _elapsedSec = 0;
  bool _running = false;

  double _convertResult() {
    final v = double.tryParse(_valCtrl.text.trim()) ?? 0;
    switch (_convType) {
      case 'c_to_f':
        return (v * 9 / 5) + 32;
      case 'c_to_k':
        return v + 273.15;
      case 'kmh_to_ms':
        return v / 3.6;
      case 'g_to_kg':
        return v / 1000.0;
      case 'cm_to_m':
        return v / 100.0;
      default:
        return v;
    }
  }

  String _formulaResult() {
    final a = double.tryParse(_aCtrl.text.trim()) ?? 0;
    final b = double.tryParse(_bCtrl.text.trim()) ?? 1;
    if (b == 0 && _formula != 'force') return 'تقسیم بر صفر مجاز نیست';
    switch (_formula) {
      case 'speed':
        return 'سرعت v = d ÷ t = ${(a / b).toStringAsFixed(2)} m/s';
      case 'density':
        return 'چگالی ρ = m ÷ V = ${(a / b).toStringAsFixed(2)} g/cm³';
      case 'force':
        return 'نیرو F = m × a = ${(a * b).toStringAsFixed(2)} N';
      default:
        return '';
    }
  }

  void _toggleTimer() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
    } else {
      setState(() => _running = true);
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _elapsedSec++);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _valCtrl.dispose();
    _aCtrl.dispose();
    _bCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final filteredElem = _periodic.where((e) {
      if (_elemQuery.trim().isEmpty) return true;
      final q = _elemQuery.trim().toLowerCase();
      return e.$2.toLowerCase().contains(q) ||
          e.$3.contains(q) ||
          '${e.$1}' == q;
    }).toList();

    final mm = (_elapsedSec ~/ 60).toString().padLeft(2, '0');
    final ss = (_elapsedSec % 60).toString().padLeft(2, '0');

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.t('smart_tools')),
          bottom: TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: l10n.isFa ? 'تبدیل واحد' : 'Units'),
              Tab(text: l10n.isFa ? 'جدول تناوبی' : 'Elements'),
              Tab(text: l10n.isFa ? 'ماشین فرمول' : 'Formulas'),
              Tab(text: l10n.isFa ? 'کرنومتر مطالعه' : 'Timer'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Units Converter
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ScienceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DropdownButtonFormField<String>(
                        value: _convType,
                        decoration: const InputDecoration(labelText: 'نوع تبدیل'),
                        items: const [
                          DropdownMenuItem(
                              value: 'c_to_f',
                              child: Text('سلسیوس به فارنهایت (°C → °F)')),
                          DropdownMenuItem(
                              value: 'c_to_k',
                              child: Text('سلسیوس به کلوین (°C → K)')),
                          DropdownMenuItem(
                              value: 'kmh_to_ms',
                              child: Text('سرعت (km/h → m/s)')),
                          DropdownMenuItem(
                              value: 'g_to_kg',
                              child: Text('جرم (g → kg)')),
                          DropdownMenuItem(
                              value: 'cm_to_m',
                              child: Text('طول (cm → m)')),
                        ],
                        onChanged: (v) =>
                            setState(() => _convType = v ?? 'c_to_f'),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _valCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: const InputDecoration(labelText: 'مقدار ورودی'),
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 18),
                      Center(
                        child: Text(
                          'نتیجه: ${_convertResult().toStringAsFixed(2)}',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // Periodic Table Explorer
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextField(
                  onChanged: (v) => setState(() => _elemQuery = v),
                  decoration: const InputDecoration(
                    hintText: 'جست‌وجو با نام، نماد یا عدد اتمی...',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                ),
                const SizedBox(height: 14),
                ...filteredElem.map(
                  (e) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ScienceCard(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .colorScheme
                                  .primary
                                  .withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              e.$2,
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 18,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${e.$3} (عدد اتمی ${e.$1})',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w800)),
                                Text('جرم اتمی: ${e.$4} • ${e.$5}',
                                    style:
                                        Theme.of(context).textTheme.bodySmall),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // Formula Calculator
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ScienceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DropdownButtonFormField<String>(
                        value: _formula,
                        decoration:
                            const InputDecoration(labelText: 'انتخاب فرمول'),
                        items: const [
                          DropdownMenuItem(
                              value: 'speed',
                              child: Text('سرعت متوسط (v = d ÷ t)')),
                          DropdownMenuItem(
                              value: 'density',
                              child: Text('چگالی (ρ = m ÷ V)')),
                          DropdownMenuItem(
                              value: 'force',
                              child: Text('نیرو - قانون دوم نیوتن (F = m × a)')),
                        ],
                        onChanged: (v) =>
                            setState(() => _formula = v ?? 'speed'),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _aCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: InputDecoration(
                          labelText: _formula == 'speed'
                              ? 'مسافت d (متر)'
                              : 'جرم m',
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _bCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: InputDecoration(
                          labelText: _formula == 'speed'
                              ? 'زمان t (ثانیه)'
                              : _formula == 'density'
                                  ? 'حجم V'
                                  : 'شتاب a (m/s²)',
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 18),
                      Center(
                        child: Text(
                          _formulaResult(),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // Study Timer
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: ScienceCard(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$mm:$ss',
                        style: const TextStyle(
                          fontSize: 58,
                          fontWeight: FontWeight.w900,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ElevatedButton.icon(
                            onPressed: _toggleTimer,
                            icon: Icon(_running
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded),
                            label: Text(_running ? 'توقف' : 'شروع'),
                          ),
                          const SizedBox(width: 12),
                          OutlinedButton.icon(
                            onPressed: () {
                              _timer?.cancel();
                              setState(() {
                                _running = false;
                                _elapsedSec = 0;
                              });
                            },
                            icon: const Icon(Icons.restart_alt_rounded),
                            label: const Text('صفر'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
