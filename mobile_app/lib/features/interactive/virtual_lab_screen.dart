import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/state/app_controller.dart';
import '../../core/widgets/glass_card.dart';

class VirtualLabScreen extends StatefulWidget {
  const VirtualLabScreen({super.key});

  @override
  State<VirtualLabScreen> createState() => _VirtualLabScreenState();
}

class _VirtualLabScreenState extends State<VirtualLabScreen> {
  // Lab 1: pH Simulator
  double _ph = 7.0;

  // Lab 2: Ohm's Law Simulator
  double _voltage = 12.0;
  double _resistance = 6.0;

  // Lab 3: Density & Buoyancy Simulator
  double _massGrams = 100.0;
  double _volumeCm3 = 120.0;
  bool _xpAwarded = false;

  void _markUsed() {
    if (!_xpAwarded) {
      _xpAwarded = true;
      context.read<AppController>().awardXp(25, 'lab_used');
    }
  }

  Color _phColor(double ph) {
    if (ph < 3) return const Color(0xFFDC2626);
    if (ph < 5.5) return const Color(0xFFF97316);
    if (ph < 6.7) return const Color(0xFFEAB308);
    if (ph <= 7.3) return const Color(0xFF10B981);
    if (ph < 9.5) return const Color(0xFF06B6D4);
    if (ph < 12) return const Color(0xFF3B82F6);
    return const Color(0xFF7C3AED);
  }

  String _phDescription(double ph, bool isFa) {
    if (ph < 6.5) {
      return isFa ? 'محلول اسیدی است (مثل لیموترش یا سرکه)' : 'Acidic solution';
    }
    if (ph <= 7.5) {
      return isFa ? 'محلول خنثی است (مثل آب خالص)' : 'Neutral solution';
    }
    return isFa
        ? 'محلول بازی / قلیایی است (مثل آب صابون)'
        : 'Basic / Alkaline solution';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final currentAmp = _voltage / _resistance;
    final powerWatt = _voltage * currentAmp;
    final density = _massGrams / _volumeCm3;
    final floats = density < 1.0;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.t('virtual_lab')),
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.isFa ? 'مقیاس pH' : 'pH Scale'),
              Tab(text: l10n.isFa ? 'قانون اهم' : "Ohm's Law"),
              Tab(text: l10n.isFa ? 'چگالی و شناوری' : 'Density'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // TAB 1: pH Scale
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ScienceCard(
                  gradient: LinearGradient(
                    colors: [
                      _phColor(_ph),
                      _phColor(_ph).withValues(alpha: 0.72),
                    ],
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 38),
                  child: Column(
                    children: [
                      Text(
                        'pH = ${_ph.toStringAsFixed(1)}',
                        style: const TextStyle(
                          fontSize: 42,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _phDescription(_ph, l10n.isFa),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                ScienceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.isFa
                            ? 'اسلایدر را حرکت بده و تغییر رنگ شناساگر را ببین:'
                            : 'Move the slider to observe the indicator color:',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Slider(
                        value: _ph,
                        min: 0,
                        max: 14,
                        divisions: 28,
                        label: _ph.toStringAsFixed(1),
                        onChanged: (v) {
                          setState(() => _ph = v);
                          _markUsed();
                        },
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _presetChip('سرکه (2.5)', 2.5),
                          _presetChip('قهوه (5.0)', 5.0),
                          _presetChip('آب خالص (7.0)', 7.0),
                          _presetChip('جوش شیرین (9.0)', 9.0),
                          _presetChip('صابون (11.5)', 11.5),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // TAB 2: Ohm's Law Circuit
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ScienceCard(
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _metric('V (ولتاژ)', '${_voltage.toStringAsFixed(1)} V',
                              const Color(0xFF2563EB)),
                          _metric(
                              'I (جریان)',
                              '${currentAmp.toStringAsFixed(2)} A',
                              const Color(0xFF059669)),
                          _metric('P (توان)', '${powerWatt.toStringAsFixed(1)} W',
                              const Color(0xFFF59E0B)),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Icon(
                        Icons.lightbulb_rounded,
                        size: 72,
                        color: Color.lerp(
                          Colors.grey.shade400,
                          const Color(0xFFFACC15),
                          (currentAmp / 5.0).clamp(0.0, 1.0),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        currentAmp > 3.5
                            ? 'جریان بالا: روشنایی بسیار زیاد (مراقب سوختن لامپ باش!)'
                            : currentAmp > 1.0
                                ? 'روشنایی مناسب مدار'
                                : 'جریان ضعیف: روشنایی کم',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ScienceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('ولتاژ باتری (V): ${_voltage.toStringAsFixed(1)} ولت',
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      Slider(
                        value: _voltage,
                        min: 1,
                        max: 24,
                        divisions: 23,
                        onChanged: (v) {
                          setState(() => _voltage = v);
                          _markUsed();
                        },
                      ),
                      const SizedBox(height: 10),
                      Text(
                          'مقاومت مدار (R): ${_resistance.toStringAsFixed(1)} اهم',
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      Slider(
                        value: _resistance,
                        min: 1,
                        max: 20,
                        divisions: 19,
                        onChanged: (v) {
                          setState(() => _resistance = v);
                          _markUsed();
                        },
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'فرمول:  I = V ÷ R   |   P = V × I',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // TAB 3: Density & Buoyancy Tank
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ScienceCard(
                  child: Column(
                    children: [
                      Text(
                        'چگالی جسم: ${density.toStringAsFixed(2)} g/cm³',
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        height: 180,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFFBAE6FD), Color(0xFF0284C7)],
                          ),
                          border: Border.all(
                            color: const Color(0xFF0369A1),
                            width: 2,
                          ),
                        ),
                        child: AnimatedAlign(
                          duration: const Duration(milliseconds: 420),
                          curve: Curves.easeOutCubic,
                          alignment: Alignment(
                            0,
                            floats
                                ? -0.55
                                : density == 1.0
                                    ? 0.0
                                    : 0.78,
                          ),
                          child: Container(
                            width: 68,
                            height: 52,
                            decoration: BoxDecoration(
                              color: floats
                                  ? const Color(0xFFF59E0B)
                                  : const Color(0xFF334155),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: const [
                                BoxShadow(color: Colors.black26, blurRadius: 8),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              floats ? 'شناور' : 'غرق',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        floats
                            ? 'چون چگالی جسم از آب (1.0 g/cm³) کمتر است، روی آب شناور می‌ماند!'
                            : 'چون چگالی جسم از آب (1.0 g/cm³) بیشتر است، در آب فرومی‌رود!',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ScienceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('جرم جسم (m): ${_massGrams.toStringAsFixed(0)} گرم',
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      Slider(
                        value: _massGrams,
                        min: 10,
                        max: 300,
                        onChanged: (v) {
                          setState(() => _massGrams = v);
                          _markUsed();
                        },
                      ),
                      Text('حجم جسم (V): ${_volumeCm3.toStringAsFixed(0)} cm³',
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      Slider(
                        value: _volumeCm3,
                        min: 20,
                        max: 300,
                        onChanged: (v) {
                          setState(() => _volumeCm3 = v);
                          _markUsed();
                        },
                      ),
                      const Text('فرمول:  ρ = m ÷ V',
                          style: TextStyle(fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _presetChip(String label, double val) {
    return ActionChip(
      label: Text(label),
      onPressed: () {
        setState(() => _ph = val);
        _markUsed();
      },
    );
  }

  Widget _metric(String label, String value, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 12)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
              fontSize: 18, fontWeight: FontWeight.w900, color: color),
        ),
      ],
    );
  }
}
