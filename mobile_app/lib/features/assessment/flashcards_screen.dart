import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/models/learning_models.dart';
import '../../core/state/app_controller.dart';
import '../../core/widgets/empty_state_card.dart';
import '../../core/widgets/glass_card.dart';

class FlashcardsScreen extends StatefulWidget {
  const FlashcardsScreen({super.key});

  @override
  State<FlashcardsScreen> createState() => _FlashcardsScreenState();
}

class _FlashcardsScreenState extends State<FlashcardsScreen> {
  Future<void> _createDeckDialog() async {
    final l10n = AppLocalizations.of(context);
    final titleCtrl = TextEditingController();
    final frontCtrl = TextEditingController();
    final backCtrl = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.isFa ? 'ساخت دسته فلش‌کارت' : 'New Flashcard Deck'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: InputDecoration(
                  labelText: l10n.isFa ? 'نام دسته' : 'Deck title',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: frontCtrl,
                decoration: InputDecoration(
                  labelText: l10n.isFa ? 'روی کارت (سؤال/اصطلاح)' : 'Front',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: backCtrl,
                decoration: InputDecoration(
                  labelText: l10n.isFa ? 'پشت کارت (پاسخ)' : 'Back',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.t('cancel')),
          ),
          ElevatedButton(
            onPressed: () {
              if (titleCtrl.text.trim().isEmpty ||
                  frontCtrl.text.trim().isEmpty ||
                  backCtrl.text.trim().isEmpty) {
                return;
              }
              Navigator.pop(ctx, true);
            },
            child: Text(l10n.t('create')),
          ),
        ],
      ),
    );

    if (ok == true && mounted) {
      final ctrl = context.read<AppController>();
      await ctrl.saveFlashcardDeck(
        FlashcardDeck(
          id: const Uuid().v4(),
          title: titleCtrl.text.trim(),
          gradeId: ctrl.profile.gradeId,
          cards: [
            FlashcardItem(
              front: frontCtrl.text.trim(),
              back: backCtrl.text.trim(),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<AppController>();
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.t('flashcards'))),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createDeckDialog,
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.isFa ? 'دسته جدید' : 'New Deck'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
        children: [
          if (ctrl.flashcardDecks.isEmpty)
            EmptyStateCard(
              icon: Icons.style_outlined,
              title: l10n.isFa
                  ? 'هنوز فلش‌کارتی نساخته‌ای'
                  : 'No flashcard decks yet',
              description: l10n.isFa
                  ? 'تعاریف و فرمول‌های علوم را به‌صورت فلش‌کارت مرور کن تا همیشه در ذهنت بماند!'
                  : 'Build flip flashcards for science terms and review them anytime offline.',
              actionLabel: l10n.isFa ? 'ساخت اولین دسته' : 'Create First Deck',
              onAction: _createDeckDialog,
            )
          else
            ...ctrl.flashcardDecks.map(
              (deck) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ScienceCard(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => _DeckViewerScreen(deck: deck),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEA580C).withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.style_rounded,
                            color: Color(0xFFEA580C)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              deck.title,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800, fontSize: 15),
                            ),
                            Text('${deck.cards.length} کارت'),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline_rounded),
                        onPressed: () => ctrl.deleteFlashcardDeck(deck.id),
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

class _DeckViewerScreen extends StatefulWidget {
  const _DeckViewerScreen({required this.deck});
  final FlashcardDeck deck;

  @override
  State<_DeckViewerScreen> createState() => _DeckViewerScreenState();
}

class _DeckViewerScreenState extends State<_DeckViewerScreen> {
  late List<FlashcardItem> _cards;
  int _idx = 0;
  bool _showBack = false;

  @override
  void initState() {
    super.initState();
    _cards = List<FlashcardItem>.from(widget.deck.cards);
  }

  Future<void> _addCard() async {
    final frontCtrl = TextEditingController();
    final backCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('افزودن کارت جدید'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: frontCtrl,
              decoration: const InputDecoration(labelText: 'روی کارت'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: backCtrl,
              decoration: const InputDecoration(labelText: 'پشت کارت'),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('انصراف')),
          ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('افزودن')),
        ],
      ),
    );
    if (ok == true &&
        frontCtrl.text.trim().isNotEmpty &&
        backCtrl.text.trim().isNotEmpty &&
        mounted) {
      setState(() {
        _cards.add(FlashcardItem(
          front: frontCtrl.text.trim(),
          back: backCtrl.text.trim(),
        ));
      });
      await context.read<AppController>().saveFlashcardDeck(
            FlashcardDeck(
              id: widget.deck.id,
              title: widget.deck.title,
              gradeId: widget.deck.gradeId,
              cards: _cards,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final card = _cards[_idx];
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.deck.title),
        actions: [
          IconButton(icon: const Icon(Icons.add_rounded), onPressed: _addCard),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text('${_idx + 1} / ${_cards.length}',
                style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 20),
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _showBack = !_showBack),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: ScienceCard(
                    key: ValueKey('$_idx-$_showBack'),
                    gradient: _showBack
                        ? LinearGradient(
                            colors: [scheme.primary, scheme.secondary],
                          )
                        : null,
                    padding: const EdgeInsets.all(28),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _showBack ? 'پاسخ' : 'سؤال / اصطلاح',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: _showBack
                                  ? Colors.white70
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _showBack ? card.back : card.front,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: _showBack ? Colors.white : null,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'برای چرخش کارت لمس کن',
                            style: TextStyle(
                              fontSize: 12,
                              color: _showBack
                                  ? Colors.white70
                                  : scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                OutlinedButton(
                  onPressed: _idx > 0
                      ? () => setState(() {
                            _idx--;
                            _showBack = false;
                          })
                      : null,
                  child: const Text('قبلی'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (_idx + 1 < _cards.length) {
                      setState(() {
                        _idx++;
                        _showBack = false;
                      });
                    } else {
                      await context
                          .read<AppController>()
                          .awardXp(15, 'flashcard_reviewed');
                      if (context.mounted) Navigator.pop(context);
                    }
                  },
                  child: Text(_idx + 1 < _cards.length ? 'بعدی' : 'پایان مرور'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
