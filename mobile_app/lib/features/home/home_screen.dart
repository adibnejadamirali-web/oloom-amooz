import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/state/app_controller.dart';
import '../../core/widgets/animated_entry.dart';
import '../../core/widgets/atom_logo.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/grade_picker_dialog.dart';
import '../assessment/flashcards_screen.dart';
import '../assessment/quizzes_screen.dart';
import '../gamification/gamification_screen.dart';
import '../interactive/ai_tutor_screen.dart';
import '../interactive/models_3d_screen.dart';
import '../interactive/smart_tools_screen.dart';
import '../interactive/virtual_lab_screen.dart';
import '../library/notes_screen.dart';
import '../library/pdf_viewer_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onSwitchTab});
  final void Function(int index) onSwitchTab;

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<AppController>();
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final reduce = ctrl.settings.reduceAnimations;
    final studentName = ctrl.profile.fullName.isEmpty
        ? l10n.t('student_default')
        : ctrl.profile.fullName;
    final xpInLevel = ctrl.profile.xpTotal % 100;

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () => ctrl.refreshContentForGrade(ctrl.profile.gradeId),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
          children: [
            // Top Greeting & Grade Chip
            AnimatedEntry(
              enabled: !reduce,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${l10n.t('hello')}، $studentName 👋',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              ctrl.isConnected
                                  ? Icons.cloud_done_rounded
                                  : Icons.offline_pin_rounded,
                              size: 14,
                              color: ctrl.isConnected
                                  ? const Color(0xFF10B981)
                                  : scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              ctrl.isConnected
                                  ? l10n.t('online_mode')
                                  : l10n.t('offline_mode'),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.school_rounded, size: 18),
                    label: Text(l10n.gradeLabel(ctrl.profile.gradeId)),
                    onPressed: () async {
                      final g = await GradePickerDialog.show(
                        context,
                        initialGrade: ctrl.profile.gradeId,
                      );
                      if (g != null) await ctrl.changeGrade(g);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Hero Progress Banner
            AnimatedEntry(
              enabled: !reduce,
              delayMs: 50,
              child: ScienceCard(
                reduceMotion: reduce,
                gradient: LinearGradient(
                  colors: [scheme.primary, scheme.secondary],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const GamificationScreen()),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.t('slogan'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${l10n.t('level')} ${ctrl.profile.level}  •  ${ctrl.profile.xpTotal} ${l10n.t('xp')}',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: xpInLevel / 100.0,
                              minHeight: 8,
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.25),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l10n.isFa
                                ? '${100 - xpInLevel} امتیاز تا سطح بعدی'
                                : '${100 - xpInLevel} XP to next level',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.8),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    AtomLogo(
                      size: 74,
                      animate: !reduce,
                      primaryColor: Colors.white,
                      secondaryColor: const Color(0xFFFDE047),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Continue Studying Card
            AnimatedEntry(
              enabled: !reduce,
              delayMs: 90,
              child: ScienceCard(
                reduceMotion: reduce,
                onTap: () => onSwitchTab(1),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: scheme.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(Icons.play_lesson_rounded,
                          color: scheme.primary),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.t('continue_study'),
                            style: theme.textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            ctrl.lastStudyTitle ??
                                (l10n.isFa
                                    ? 'کتابخانه ${l10n.gradeLabel(ctrl.profile.gradeId)} را باز کن'
                                    : 'Open ${l10n.gradeLabel(ctrl.profile.gradeId)} library'),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_left_rounded),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Core Dashboard Grid (All requested modules)
            Text(
              l10n.isFa ? 'بخش‌های یادگیری' : 'Learning Modules',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 12),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 3,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.96,
              children: [
                _ModuleTile(
                  icon: Icons.menu_book_rounded,
                  label: l10n.t('my_science_book'),
                  color: const Color(0xFF0EA5A4),
                  onTap: () {
                    final book =
                        ctrl.books.isNotEmpty ? ctrl.books.first : null;
                    if (book != null) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => PdfViewerScreen(book: book),
                        ),
                      );
                    } else {
                      onSwitchTab(1);
                    }
                  },
                ),
                _ModuleTile(
                  icon: Icons.layers_rounded,
                  label: l10n.t('chapters'),
                  color: const Color(0xFF2563EB),
                  onTap: () => onSwitchTab(1),
                ),
                _ModuleTile(
                  icon: Icons.ondemand_video_rounded,
                  label: l10n.t('videos'),
                  color: const Color(0xFFEF4444),
                  onTap: () => onSwitchTab(1),
                ),
                _ModuleTile(
                  icon: Icons.description_rounded,
                  label: l10n.t('booklets'),
                  color: const Color(0xFF7C3AED),
                  onTap: () => onSwitchTab(1),
                ),
                _ModuleTile(
                  icon: Icons.quiz_rounded,
                  label: l10n.t('quizzes'),
                  color: const Color(0xFFF59E0B),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const QuizzesScreen()),
                  ),
                ),
                _ModuleTile(
                  icon: Icons.sports_esports_rounded,
                  label: l10n.t('games'),
                  color: const Color(0xFFEC4899),
                  onTap: () => onSwitchTab(2),
                ),
                _ModuleTile(
                  icon: Icons.science_rounded,
                  label: l10n.t('virtual_lab'),
                  color: const Color(0xFF059669),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const VirtualLabScreen()),
                  ),
                ),
                _ModuleTile(
                  icon: Icons.view_in_ar_rounded,
                  label: l10n.t('education_3d'),
                  color: const Color(0xFF6366F1),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const Models3dScreen()),
                  ),
                ),
                _ModuleTile(
                  icon: Icons.calculate_rounded,
                  label: l10n.t('smart_tools'),
                  color: const Color(0xFF0284C7),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SmartToolsScreen()),
                  ),
                ),
                _ModuleTile(
                  icon: Icons.edit_note_rounded,
                  label: l10n.t('notebook'),
                  color: const Color(0xFF0D9488),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const NotesScreen()),
                  ),
                ),
                _ModuleTile(
                  icon: Icons.style_rounded,
                  label: l10n.t('flashcards'),
                  color: const Color(0xFFEA580C),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const FlashcardsScreen()),
                  ),
                ),
                _ModuleTile(
                  icon: Icons.auto_awesome_rounded,
                  label: l10n.t('ai_assistant'),
                  color: const Color(0xFF9333EA),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AiTutorScreen()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),

            // Daily Missions Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.t('daily_missions'),
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w900),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) => const GamificationScreen()),
                  ),
                  child: Text(l10n.t('progress')),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...ctrl.missions.take(3).map(
                  (m) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ScienceCard(
                      reduceMotion: reduce,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      child: Row(
                        children: [
                          Icon(
                            m.isCompleted
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            color: m.isCompleted
                                ? const Color(0xFF10B981)
                                : scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              l10n.isFa ? m.titleFa : m.titleEn,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                decoration: m.isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: scheme.primary.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '+${m.xpReward} XP',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: scheme.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            const SizedBox(height: 16),

            // Recommended Section
            Text(
              l10n.t('recommended'),
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 10),
            ScienceCard(
              reduceMotion: reduce,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const VirtualLabScreen()),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF059669).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.biotech_rounded,
                      color: Color(0xFF059669),
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.isFa
                              ? 'آزمایشگاه مجازی تعاملی (آفلاین)'
                              : 'Interactive Virtual Lab (Offline)',
                          style: theme.textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.isFa
                              ? 'شبیه‌ساز pH، مدار قانون اهم و شناوری چگالی — آماده برای آزمایش!'
                              : "pH scale, Ohm's Law circuit & density buoyancy simulators.",
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModuleTile extends StatelessWidget {
  const _ModuleTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ScienceCard(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 25),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.25,
                ),
          ),
        ],
      ),
    );
  }
}
