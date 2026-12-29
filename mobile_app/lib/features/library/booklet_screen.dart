import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/models/grade_models.dart';
import '../../core/state/app_controller.dart';
import '../../core/widgets/empty_state_card.dart';
import '../../core/widgets/glass_card.dart';

class BookletScreen extends StatelessWidget {
  const BookletScreen({super.key, required this.chapter});
  final ChapterModel chapter;

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<AppController>();
    final l10n = AppLocalizations.of(context);
    final isSaved = ctrl.savedBookletIds.contains(chapter.id);

    final hasContent = chapter.bookletSummaryMd.isNotEmpty ||
        chapter.bookletExamTipsMd.isNotEmpty ||
        chapter.bookletDefinitions.isNotEmpty ||
        chapter.bookletQuestions.isNotEmpty ||
        chapter.bookletRecapMd.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.isFa ? 'جزوه ${chapter.titleFa}' : chapter.titleFa),
        actions: [
          IconButton(
            icon: Icon(
              isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
            ),
            onPressed: () {
              ctrl.toggleSaveBooklet(chapter.id);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.t('saved'))),
              );
            },
          ),
        ],
      ),
      body: !hasContent
          ? Padding(
              padding: const EdgeInsets.all(20),
              child: EmptyStateCard.pendingAdmin(context),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (chapter.bookletSummaryMd.isNotEmpty)
                  _BookletSection(
                    title: l10n.isFa ? 'خلاصه درس' : 'Lesson Summary',
                    icon: Icons.summarize_rounded,
                    color: const Color(0xFF0EA5A4),
                    body: chapter.bookletSummaryMd,
                  ),
                if (chapter.bookletExamTipsMd.isNotEmpty)
                  _BookletSection(
                    title: l10n.isFa ? 'نکات مهم امتحانی' : 'Exam Key Points',
                    icon: Icons.lightbulb_rounded,
                    color: const Color(0xFFF59E0B),
                    body: chapter.bookletExamTipsMd,
                  ),
                if (chapter.bookletDefinitions.isNotEmpty)
                  _BookletDefinitions(items: chapter.bookletDefinitions),
                if (chapter.bookletQuestions.isNotEmpty)
                  _BookletQuestions(items: chapter.bookletQuestions),
                if (chapter.bookletRecapMd.isNotEmpty)
                  _BookletSection(
                    title: l10n.isFa ? 'جمع‌بندی فصل' : 'Chapter Recap',
                    icon: Icons.fact_check_rounded,
                    color: const Color(0xFF7C3AED),
                    body: chapter.bookletRecapMd,
                  ),
              ],
            ),
    );
  }
}

class _BookletSection extends StatelessWidget {
  const _BookletSection({
    required this.title,
    required this.icon,
    required this.color,
    required this.body,
  });

  final String title;
  final IconData icon;
  final Color color;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: ScienceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                      fontWeight: FontWeight.w900, fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(body, style: const TextStyle(height: 1.8)),
          ],
        ),
      ),
    );
  }
}

class _BookletDefinitions extends StatelessWidget {
  const _BookletDefinitions({required this.items});
  final List<Map<String, dynamic>> items;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: ScienceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.menu_book_rounded, color: Color(0xFF2563EB)),
                SizedBox(width: 8),
                Text(
                  'تعاریف علمی',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...items.map(
              (d) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: RichText(
                  text: TextSpan(
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(height: 1.65),
                    children: [
                      TextSpan(
                        text: '${d['term'] ?? ''}: ',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      TextSpan(text: '${d['definition'] ?? ''}'),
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

class _BookletQuestions extends StatelessWidget {
  const _BookletQuestions({required this.items});
  final List<Map<String, dynamic>> items;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: ScienceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.help_outline_rounded, color: Color(0xFF059669)),
                SizedBox(width: 8),
                Text(
                  'سؤالات مهم',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...items.map(
              (q) => ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text('${q['q'] ?? ''}'),
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text('${q['a'] ?? ''}',
                          style: const TextStyle(height: 1.6)),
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
