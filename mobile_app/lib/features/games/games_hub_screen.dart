import 'package:flutter/material.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/widgets/glass_card.dart';
import '../gamification/gamification_screen.dart';
import '../interactive/virtual_lab_screen.dart';
import 'element_match_game.dart';
import 'food_chain_game.dart';
import 'lab_sorter_game.dart';

class GamesHubScreen extends StatelessWidget {
  const GamesHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.t('games'),
                  style: theme.textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w900),
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const GamificationScreen()),
                ),
                icon: const Icon(Icons.leaderboard_rounded, size: 18),
                label: Text(l10n.isFa ? 'جدول امتیازات' : 'Leaderboard'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _GameCard(
            title: l10n.isFa ? 'جفت‌سازی عناصر شیمیایی' : 'Element Symbol Match',
            description: l10n.isFa
                ? 'نماد شیمیایی هر عنصر را پیدا کن و زنجیره امتیاز بساز!'
                : 'Match chemical symbols with their element names and build a streak.',
            icon: Icons.hexagon_rounded,
            color: const Color(0xFF0EA5A4),
            xp: 25,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ElementMatchGame()),
            ),
          ),
          const SizedBox(height: 12),
          _GameCard(
            title: l10n.isFa ? 'چالش زنجیره غذایی' : 'Food Chain Challenge',
            description: l10n.isFa
                ? 'جانداران را از تولیدکننده تا مصرف‌کننده نهایی مرتب کن.'
                : 'Order organisms from producer to apex consumer.',
            icon: Icons.eco_rounded,
            color: const Color(0xFF10B981),
            xp: 30,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const FoodChainGame()),
            ),
          ),
          const SizedBox(height: 12),
          _GameCard(
            title: l10n.isFa
                ? 'طبقه‌بندی حالت‌های ماده'
                : 'States of Matter Sorter',
            description: l10n.isFa
                ? 'سرعت عمل! هر ماده را در دسته جامد، مایع یا گاز قرار بده.'
                : 'Sort substances rapidly into Solid, Liquid, or Gas.',
            icon: Icons.bubble_chart_rounded,
            color: const Color(0xFF7C3AED),
            xp: 25,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const LabSorterGame()),
            ),
          ),
          const SizedBox(height: 20),
          ScienceCard(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const VirtualLabScreen()),
            ),
            gradient: const LinearGradient(
              colors: [Color(0xFF059669), Color(0xFF0EA5A4)],
            ),
            child: Row(
              children: [
                const Icon(Icons.science_rounded, color: Colors.white, size: 42),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.t('virtual_lab'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.isFa
                            ? '۳ آزمایش تعاملی: pH، قانون اهم و چگالی/شناوری'
                            : "3 interactive sims: pH scale, Ohm's Law & Buoyancy",
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_left_rounded, color: Colors.white),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GameCard extends StatelessWidget {
  const _GameCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.xp,
    required this.onTap,
  });

  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final int xp;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ScienceCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: color, size: 30),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        height: 1.5,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '+$xp XP',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w900,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
