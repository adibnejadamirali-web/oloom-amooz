import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/state/app_controller.dart';
import '../../core/widgets/empty_state_card.dart';
import '../../core/widgets/glass_card.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  String _filterType = 'all';

  Future<void> _openComposer() async {
    final l10n = AppLocalizations.of(context);
    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();
    String postType = 'note';

    final submit = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.isFa
                      ? 'ارسال محتوای آموزشی به انجمن'
                      : 'Submit Educational Post',
                  style: Theme.of(ctx)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.t('moderation_notice'),
                  style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                        color: const Color(0xFFD97706),
                      ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: postType,
                  decoration: InputDecoration(
                    labelText: l10n.isFa ? 'نوع محتوا' : 'Type',
                  ),
                  items: [
                    DropdownMenuItem(
                        value: 'note',
                        child: Text(l10n.isFa ? 'جزوه شخصی' : 'Note / Summary')),
                    DropdownMenuItem(
                        value: 'quiz',
                        child: Text(l10n.isFa ? 'آزمون / سؤال' : 'Quiz')),
                    DropdownMenuItem(
                        value: 'flashcard',
                        child:
                            Text(l10n.isFa ? 'فلش‌کارت' : 'Flashcard Set')),
                    DropdownMenuItem(
                        value: 'article',
                        child: Text(
                            l10n.isFa ? 'مطلب علمی' : 'Science Article')),
                  ],
                  onChanged: (v) => setS(() => postType = v ?? 'note'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: titleCtrl,
                  decoration: InputDecoration(
                    labelText: l10n.isFa ? 'عنوان' : 'Title',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: bodyCtrl,
                  minLines: 4,
                  maxLines: 8,
                  decoration: InputDecoration(
                    labelText: l10n.isFa
                        ? 'محتوا (لطفاً اطلاعات شخصی وارد نکنید)'
                        : 'Content (no personal info)',
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () {
                    if (titleCtrl.text.trim().isEmpty ||
                        bodyCtrl.text.trim().isEmpty) {
                      return;
                    }
                    Navigator.pop(ctx, true);
                  },
                  icon: const Icon(Icons.send_rounded),
                  label: Text(l10n.t('send')),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (submit == true && mounted) {
      await context.read<AppController>().submitCommunityPost(
            postType: postType,
            title: titleCtrl.text.trim(),
            body: bodyCtrl.text.trim(),
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.t('moderation_notice'))),
        );
      }
    }
  }

  Future<void> _reportDialog(String postId) async {
    final l10n = AppLocalizations.of(context);
    final reasons = l10n.isFa
        ? [
            'اطلاعات شخصی (شماره/آدرس)',
            'محتوای علمی نادرست',
            'محتوای نامناسب',
            'تبلیغات یا اسپم',
          ]
        : ['Personal info', 'Inaccurate science', 'Inappropriate', 'Spam'];
    final chosen = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(l10n.isFa ? 'گزارش محتوا' : 'Report Post'),
        children: reasons
            .map(
              (r) => SimpleDialogOption(
                onPressed: () => Navigator.pop(ctx, r),
                child: Text(r),
              ),
            )
            .toList(),
      ),
    );
    if (chosen != null && mounted) {
      await context.read<AppController>().reportPost(postId, chosen);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.isFa
                ? 'گزارش شما برای بررسی مدیر ثبت شد.'
                : 'Report submitted for moderator review.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<AppController>();
    final l10n = AppLocalizations.of(context);
    final posts = ctrl.communityPosts.where((p) {
      if (_filterType == 'all') return true;
      return p.postType == _filterType;
    }).toList();

    return SafeArea(
      child: Scaffold(
        floatingActionButton: Padding(
          padding: const EdgeInsets.only(bottom: 72),
          child: FloatingActionButton.extended(
            heroTag: 'community_post_fab',
            onPressed: _openComposer,
            icon: const Icon(Icons.add_comment_rounded),
            label: Text(l10n.isFa ? 'ارسال مطلب' : 'Post'),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 150),
          children: [
            Text(
              l10n.isFa ? 'انجمن علمی دانش‌آموزان' : 'Student Science Community',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.t('moderation_notice'),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final entry in [
                    ('all', l10n.isFa ? 'همه' : 'All'),
                    ('note', l10n.isFa ? 'جزوه‌ها' : 'Notes'),
                    ('quiz', l10n.isFa ? 'آزمون‌ها' : 'Quizzes'),
                    ('flashcard', l10n.isFa ? 'فلش‌کارت' : 'Flashcards'),
                    ('article', l10n.isFa ? 'مطالب علمی' : 'Articles'),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: ChoiceChip(
                        label: Text(entry.$2),
                        selected: _filterType == entry.$1,
                        onSelected: (_) =>
                            setState(() => _filterType = entry.$1),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (posts.isEmpty)
              EmptyStateCard(
                icon: Icons.forum_outlined,
                title: l10n.isFa
                    ? 'هنوز مطلب تأییدشده‌ای در این بخش نیست'
                    : 'No approved posts yet',
                description: l10n.isFa
                    ? 'اولین جزوه، فلش‌کارت یا نکته علمی خودت را ارسال کن! پس از تأیید مدیر منتشر می‌شود.'
                    : 'Share the first note, flashcard set, or science article. Moderators approve posts before public display.',
                actionLabel: l10n.isFa ? 'ارسال اولین مطلب' : 'Submit Post',
                onAction: _openComposer,
              )
            else
              ...posts.map(
                (p) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ScienceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${p.authorName} • ${l10n.gradeLabel(p.gradeId)}',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ),
                            if (p.moderationStatus == 'pending')
                              const Chip(
                                visualDensity: VisualDensity.compact,
                                label: Text(
                                  'در انتظار تأیید مدیر',
                                  style: TextStyle(fontSize: 10),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          p.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(p.body, style: const TextStyle(height: 1.6)),
                        const Divider(height: 20),
                        Row(
                          children: [
                            TextButton.icon(
                              onPressed: () => ctrl.toggleLikePost(p.id),
                              icon: Icon(
                                p.isLiked
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                size: 18,
                                color: p.isLiked ? Colors.redAccent : null,
                              ),
                              label: Text('${p.likesCount}'),
                            ),
                            IconButton(
                              tooltip: l10n.t('save'),
                              icon: Icon(
                                p.isSaved
                                    ? Icons.bookmark_rounded
                                    : Icons.bookmark_border_rounded,
                                size: 20,
                              ),
                              onPressed: () => ctrl.toggleSavePost(p.id),
                            ),
                            IconButton(
                              tooltip: l10n.t('share'),
                              icon: const Icon(Icons.share_rounded, size: 20),
                              onPressed: () =>
                                  Share.share('${p.title}\n\n${p.body}\n\n— علوم‌آموز'),
                            ),
                            const Spacer(),
                            IconButton(
                              tooltip: l10n.t('report'),
                              icon: const Icon(Icons.flag_outlined, size: 20),
                              onPressed: () => _reportDialog(p.id),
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
