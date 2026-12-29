import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/models/gamification_models.dart';
import '../../core/state/app_controller.dart';
import '../../core/widgets/glass_card.dart';

class GamificationScreen extends StatelessWidget {
  const GamificationScreen({super.key});

  IconData _badgeIcon(String name) {
    switch (name) {
      case 'auto_awesome':
        return Icons.auto_awesome_rounded;
      case 'edit_note':
        return Icons.edit_note_rounded;
      case 'quiz':
        return Icons.quiz_rounded;
      case 'science':
        return Icons.science_rounded;
      case 'sports_esports':
        return Icons.sports_esports_rounded;
      default:
        return Icons.military_tech_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<AppController>();
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final xp = ctrl.profile.xpTotal;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.t('gamification'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ScienceCard(
            gradient: LinearGradient(
              colors: [scheme.primary, scheme.secondary],
            ),
            child: Column(
              children: [
                Text(
                  '${l10n.t('level')} ${ctrl.profile.level}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$xp ${l10n.t('xp')}',
                  style: const TextStyle(color: Colors.white70, fontSize: 15),
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: (xp % 100) / 100.0,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(8),
                  backgroundColor: Colors.white24,
                  valueColor: const AlwaysStoppedAnimation(Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          Text(
            l10n.isFa ? 'نشان‌های افتخار' : 'Badges',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.25,
            ),
            itemCount: BadgeItem.catalog.length,
            itemBuilder: (_, i) {
              final b = BadgeItem.catalog[i];
              final unlocked = xp >= b.requiredXp;
              return ScienceCard(
                padding: const EdgeInsets.all(12),
                child: Opacity(
                  opacity: unlocked ? 1.0 : 0.48,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _badgeIcon(b.iconName),
                        size: 30,
                        color: unlocked ? Colors.amber.shade700 : null,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n.isFa ? b.titleFa : b.titleEn,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 13),
                      ),
                      Text(
                        '${b.requiredXp} XP',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 20),

          Text(
            l10n.t('daily_missions'),
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
          ...ctrl.missions.map(
            (m) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ScienceCard(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    Icon(
                      m.isCompleted
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      color: m.isCompleted ? const Color(0xFF10B981) : null,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(l10n.isFa ? m.titleFa : m.titleEn),
                    ),
                    Text('+${m.xpReward} XP',
                        style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: scheme.primary)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          Text(
            l10n.isFa ? 'جدول امتیازات' : 'Leaderboard',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
          ...List.generate(ctrl.leaderboard.length, (i) {
            final row = ctrl.leaderboard[i];
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ScienceCard(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 15,
                      child: Text('${i + 1}'),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '${row.displayName} (${l10n.gradeLabel(row.gradeId)})',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Text('${row.xpTotal} XP',
                        style: const TextStyle(fontWeight: FontWeight.w900)),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
