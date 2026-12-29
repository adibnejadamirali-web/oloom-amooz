import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/models/learning_models.dart';
import '../../core/state/app_controller.dart';
import '../../core/widgets/empty_state_card.dart';
import '../../core/widgets/glass_card.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key, this.defaultChapterLabel = ''});
  final String defaultChapterLabel;

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  String _search = '';

  Future<void> _openEditor({StudyNote? note}) async {
    final l10n = AppLocalizations.of(context);
    final titleCtrl = TextEditingController(text: note?.title ?? '');
    final bodyCtrl = TextEditingController(text: note?.body ?? '');
    final chapterCtrl = TextEditingController(
      text: note?.chapterLabel ?? widget.defaultChapterLabel,
    );

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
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
                note == null
                    ? (l10n.isFa ? 'یادداشت جدید' : 'New Note')
                    : (l10n.isFa ? 'ویرایش یادداشت' : 'Edit Note'),
                style: Theme.of(ctx)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: titleCtrl,
                decoration: InputDecoration(
                  labelText: l10n.isFa ? 'عنوان یادداشت' : 'Title',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: chapterCtrl,
                decoration: InputDecoration(
                  labelText: l10n.isFa
                      ? 'فصل یا موضوع (اختیاری)'
                      : 'Chapter / Topic (optional)',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: bodyCtrl,
                minLines: 5,
                maxLines: 10,
                decoration: InputDecoration(
                  labelText: l10n.isFa ? 'متن یادداشت' : 'Note content',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {
                  if (titleCtrl.text.trim().isEmpty) return;
                  Navigator.pop(ctx, true);
                },
                icon: const Icon(Icons.save_rounded),
                label: Text(l10n.t('save')),
              ),
            ],
          ),
        ),
      ),
    );

    if (saved == true && mounted) {
      await context.read<AppController>().addOrUpdateNote(
            existingId: note?.id,
            title: titleCtrl.text.trim(),
            body: bodyCtrl.text.trim(),
            chapterLabel: chapterCtrl.text.trim(),
            isPinned: note?.isPinned ?? false,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<AppController>();
    final l10n = AppLocalizations.of(context);
    final filtered = ctrl.notes.where((n) {
      if (_search.trim().isEmpty) return true;
      final q = _search.trim().toLowerCase();
      return n.title.toLowerCase().contains(q) ||
          n.body.toLowerCase().contains(q) ||
          n.chapterLabel.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.t('notebook'))),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.isFa ? 'یادداشت جدید' : 'New Note'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
        children: [
          TextField(
            onChanged: (v) => setState(() => _search = v),
            decoration: InputDecoration(
              hintText: l10n.isFa
                  ? 'جست‌وجو در یادداشت‌های من...'
                  : 'Search my notes...',
              prefixIcon: const Icon(Icons.search_rounded),
            ),
          ),
          const SizedBox(height: 16),
          if (filtered.isEmpty)
            EmptyStateCard(
              icon: Icons.edit_note_rounded,
              title: l10n.isFa
                  ? 'دفتر یادداشت تو هنوز خالی است'
                  : 'Your notebook is empty',
              description: l10n.isFa
                  ? 'نکات مهم کلاس، خلاصه فصل‌ها و سؤالاتت را این‌جا ثبت کن تا همیشه همراهت باشد و امتیاز یادگیری بگیری!'
                  : 'Write class notes and science summaries here. Every note earns XP and stays private to your account.',
              actionLabel: l10n.isFa ? 'ثبت اولین یادداشت' : 'Add First Note',
              onAction: () => _openEditor(),
            )
          else
            ...filtered.map(
              (n) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ScienceCard(
                  onTap: () => _openEditor(note: n),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              n.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            icon: Icon(
                              n.isPinned
                                  ? Icons.push_pin_rounded
                                  : Icons.push_pin_outlined,
                              size: 20,
                            ),
                            onPressed: () => ctrl.togglePinNote(n.id),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            icon: const Icon(Icons.delete_outline_rounded,
                                size: 20),
                            onPressed: () => ctrl.deleteNote(n.id),
                          ),
                        ],
                      ),
                      if (n.chapterLabel.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Chip(
                          visualDensity: VisualDensity.compact,
                          label: Text(
                            n.chapterLabel,
                            style: const TextStyle(fontSize: 11),
                          ),
                        ),
                      ],
                      const SizedBox(height: 6),
                      Text(
                        n.body,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(height: 1.6),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
