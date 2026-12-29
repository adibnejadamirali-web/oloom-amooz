import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/models/grade_models.dart';
import '../../core/state/app_controller.dart';
import '../../core/widgets/glass_card.dart';
import '../assessment/quizzes_screen.dart';
import '../games/games_hub_screen.dart';
import '../interactive/models_3d_screen.dart';
import '../interactive/virtual_lab_screen.dart';
import 'booklet_screen.dart';
import 'notes_screen.dart';
import 'pdf_viewer_screen.dart';
import 'video_player_screen.dart';

class ChapterDetailScreen extends StatelessWidget {
  const ChapterDetailScreen({super.key, required this.chapter});
  final ChapterModel chapter;

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<AppController>();
    final l10n = AppLocalizations.of(context);
    final chapterVideos =
        ctrl.videos.where((v) => v.chapterId == chapter.id).toList();
    final matchingBook = ctrl.books.isNotEmpty ? ctrl.books.first : null;

    // All 11 required chapter sections
    final sections = [
      _SectionItem(
        number: '1',
        title: l10n.isFa ? 'آموزش کامل درس' : 'Full Lesson Guide',
        icon: Icons.auto_stories_rounded,
        color: const Color(0xFF0EA5A4),
        onTap: () => _showMarkdownSheet(
          context,
          l10n.isFa ? 'آموزش کامل درس' : 'Full Lesson Guide',
          chapter.lessonBodyMd.isNotEmpty
              ? chapter.lessonBodyMd
              : l10n.t('pending_admin_content'),
        ),
      ),
      _SectionItem(
        number: '2',
        title: l10n.isFa ? 'کتاب درسی PDF' : 'Textbook PDF',
        icon: Icons.picture_as_pdf_rounded,
        color: const Color(0xFFEF4444),
        onTap: () {
          if (matchingBook != null) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => PdfViewerScreen(
                  book: matchingBook,
                  initialPage: chapter.startPage,
                ),
              ),
            );
          } else {
            _toast(context, l10n.t('pending_admin_content'));
          }
        },
      ),
      _SectionItem(
        number: '3',
        title: l10n.isFa ? 'فیلم آموزشی' : 'Educational Video',
        icon: Icons.ondemand_video_rounded,
        color: const Color(0xFFDC2626),
        subtitle: chapterVideos.isNotEmpty
            ? '${chapterVideos.length} ویدئو'
            : (l10n.isFa ? 'در انتظار بارگذاری مدیر' : 'Pending upload'),
        onTap: () {
          if (chapterVideos.isNotEmpty) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => VideoPlayerScreen(video: chapterVideos.first),
              ),
            );
          } else {
            _toast(context, l10n.t('pending_admin_content'));
          }
        },
      ),
      _SectionItem(
        number: '4',
        title: l10n.isFa ? 'جزوه آموزشی' : 'Study Booklet',
        icon: Icons.description_rounded,
        color: const Color(0xFF7C3AED),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => BookletScreen(chapter: chapter)),
        ),
      ),
      _SectionItem(
        number: '5',
        title: l10n.isFa ? 'بازی علمی' : 'Science Game',
        icon: Icons.sports_esports_rounded,
        color: const Color(0xFFEC4899),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const GamesHubScreen()),
        ),
      ),
      _SectionItem(
        number: '6',
        title: l10n.isFa ? 'آزمون تستی' : 'Multiple-Choice Quiz',
        icon: Icons.check_box_rounded,
        color: const Color(0xFFF59E0B),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const QuizzesScreen()),
        ),
      ),
      _SectionItem(
        number: '7',
        title: l10n.isFa ? 'آزمون تشریحی' : 'Descriptive Quiz',
        icon: Icons.rate_review_rounded,
        color: const Color(0xFFD97706),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const QuizzesScreen()),
        ),
      ),
      _SectionItem(
        number: '8',
        title: l10n.isFa ? 'دفتر یادداشت شخصی' : 'Personal Notebook',
        icon: Icons.edit_note_rounded,
        color: const Color(0xFF0D9488),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => NotesScreen(defaultChapterLabel: chapter.titleFa),
          ),
        ),
      ),
      _SectionItem(
        number: '9',
        title: l10n.isFa ? 'آموزش سه‌بعدی' : '3D Education',
        icon: Icons.view_in_ar_rounded,
        color: const Color(0xFF6366F1),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const Models3dScreen()),
        ),
      ),
      _SectionItem(
        number: '10',
        title: l10n.isFa ? 'آزمایشگاه مجازی' : 'Virtual Lab',
        icon: Icons.science_rounded,
        color: const Color(0xFF059669),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const VirtualLabScreen()),
        ),
      ),
      _SectionItem(
        number: '11',
        title: l10n.isFa ? 'مطالب تکمیلی' : 'Supplementary Material',
        icon: Icons.library_add_rounded,
        color: const Color(0xFF2563EB),
        onTap: () => _showMarkdownSheet(
          context,
          l10n.isFa ? 'مطالب تکمیلی' : 'Supplementary Material',
          chapter.supplementaryMd.isNotEmpty
              ? chapter.supplementaryMd
              : l10n.t('pending_admin_content'),
        ),
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(chapter.titleFa)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          if (chapter.summaryFa.isNotEmpty) ...[
            ScienceCard(
              child: Text(
                chapter.summaryFa,
                style: const TextStyle(height: 1.7),
              ),
            ),
            const SizedBox(height: 14),
          ],
          ...sections.map(
            (s) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ScienceCard(
                onTap: s.onTap,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: s.color.withValues(alpha: 0.13),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(s.icon, color: s.color, size: 22),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${s.number}. ${s.title}',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          if (s.subtitle != null)
                            Text(
                              s.subtitle!,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_left_rounded),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _toast(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _showMarkdownSheet(BuildContext context, String title, String content) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        builder: (_, scroll) => Padding(
          padding: const EdgeInsets.all(20),
          child: ListView(
            controller: scroll,
            children: [
              Text(
                title,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 14),
              Text(content, style: const TextStyle(height: 1.8, fontSize: 15)),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionItem {
  const _SectionItem({
    required this.number,
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
    this.subtitle,
  });

  final String number;
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
}
