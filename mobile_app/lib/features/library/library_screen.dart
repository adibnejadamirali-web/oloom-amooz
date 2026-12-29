import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/state/app_controller.dart';
import '../../core/widgets/empty_state_card.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/grade_picker_dialog.dart';
import 'chapter_detail_screen.dart';
import 'notes_screen.dart';
import 'pdf_viewer_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<AppController>();
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final filteredChapters = ctrl.chapters.where((c) {
      if (_query.trim().isEmpty) return true;
      final q = _query.trim().toLowerCase();
      return c.titleFa.toLowerCase().contains(q) ||
          c.titleEn.toLowerCase().contains(q) ||
          c.summaryFa.toLowerCase().contains(q);
    }).toList();

    final filteredBooks = ctrl.books.where((b) {
      if (_query.trim().isEmpty) return true;
      final q = _query.trim().toLowerCase();
      return b.titleFa.toLowerCase().contains(q) ||
          b.titleEn.toLowerCase().contains(q);
    }).toList();

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () => ctrl.refreshContentForGrade(ctrl.profile.gradeId),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.isFa
                        ? 'کتابخانه ${l10n.gradeLabel(ctrl.profile.gradeId)}'
                        : '${l10n.gradeLabel(ctrl.profile.gradeId)} Library',
                    style: theme.textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w900),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () async {
                    final g = await GradePickerDialog.show(
                      context,
                      initialGrade: ctrl.profile.gradeId,
                    );
                    if (g != null) await ctrl.changeGrade(g);
                  },
                  icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                  label: Text(l10n.shortGrade(ctrl.profile.gradeId)),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Search bar
            TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: l10n.t('search_hint'),
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => setState(() => _query = ''),
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 14),

            // Grade chips 1-9
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: 9,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, idx) {
                  final g = idx + 1;
                  final selected = ctrl.profile.gradeId == g;
                  return ChoiceChip(
                    label: Text(l10n.gradeLabel(g)),
                    selected: selected,
                    onSelected: (_) => ctrl.changeGrade(g),
                  );
                },
              ),
            ),
            const SizedBox(height: 18),

            // Quick Personal Notebook shortcut
            ScienceCard(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const NotesScreen()),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0D9488).withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.edit_note_rounded,
                        color: Color(0xFF0D9488)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.t('notebook'),
                          style: theme.textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          l10n.isFa
                              ? '${ctrl.notes.length} یادداشت ذخیره‌شده'
                              : '${ctrl.notes.length} saved notes',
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
            const SizedBox(height: 18),

            // Science Books (PDF)
            Text(
              l10n.t('my_science_book'),
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 10),
            if (ctrl.isLoadingContent)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (filteredBooks.isEmpty)
              EmptyStateCard.pendingAdmin(
                context,
                onRetry: () => ctrl.refreshContentForGrade(ctrl.profile.gradeId),
              )
            else
              ...filteredBooks.map(
                (book) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ScienceCard(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => PdfViewerScreen(book: book),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 56,
                          height: 74,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [scheme.primary, scheme.secondary],
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.picture_as_pdf_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                book.titleFa,
                                style: theme.textTheme.titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                [
                                  if (book.academicYear.isNotEmpty)
                                    book.academicYear,
                                  if (book.pageCount > 0)
                                    '${book.pageCount} صفحه',
                                  'v${book.version}',
                                ].join(' • '),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.open_in_new_rounded),
                      ],
                    ),
                  ),
                ),
              ),

            const SizedBox(height: 20),

            // Chapters
            Text(
              l10n.t('chapters'),
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 10),
            if (filteredChapters.isEmpty && !ctrl.isLoadingContent)
              EmptyStateCard(
                icon: Icons.layers_outlined,
                title: l10n.isFa
                    ? 'فصلی برای نمایش وجود ندارد'
                    : 'No chapters available yet',
                description: l10n.t('pending_admin_hint'),
              )
            else
              ...filteredChapters.map(
                (chapter) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ScienceCard(
                    onTap: () {
                      ctrl.recordLastStudy(chapter.titleFa, 'chapter');
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              ChapterDetailScreen(chapter: chapter),
                        ),
                      );
                    },
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: scheme.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '${chapter.chapterNumber}',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 18,
                              color: scheme.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                chapter.titleFa,
                                style: theme.textTheme.titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              if (chapter.summaryFa.isNotEmpty) ...[
                                const SizedBox(height: 3),
                                Text(
                                  chapter.summaryFa,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_left_rounded),
                      ],
                    ),
                  ),
                ),
              ),

            if (ctrl.websites.isNotEmpty) ...[
              const SizedBox(height: 20),
              Text(
                l10n.isFa ? 'وب‌سایت‌های علمی پیشنهادی' : 'Recommended Websites',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 10),
              ...ctrl.websites.map(
                (site) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ScienceCard(
                    onTap: () => launchUrl(
                      Uri.parse(site.url),
                      mode: LaunchMode.externalApplication,
                    ),
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.public_rounded),
                      title: Text(site.titleFa),
                      subtitle: Text(site.descriptionFa),
                      trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
