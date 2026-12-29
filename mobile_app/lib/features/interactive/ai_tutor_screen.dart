import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/services/ai_tutor_service.dart';
import '../../core/state/app_controller.dart';
import '../../core/widgets/atom_logo.dart';

class AiTutorScreen extends StatefulWidget {
  const AiTutorScreen({super.key, this.chapterTitle});
  final String? chapterTitle;

  @override
  State<AiTutorScreen> createState() => _AiTutorScreenState();
}

class _AiTutorScreenState extends State<AiTutorScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final _service = AiTutorService();
  final List<Map<String, String>> _messages = [];
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    final ctrl = context.read<AppController>();
    final saved = ctrl.storage.getAiHistory(ctrl.profile.id);
    for (final m in saved) {
      _messages.add({
        'role': (m['role'] ?? 'assistant').toString(),
        'content': (m['content'] ?? '').toString(),
      });
    }
    if (_messages.isEmpty) {
      _messages.add({
        'role': 'assistant',
        'content': ctrl.settings.languageCode == 'fa'
            ? 'سلام! من دستیار هوشمند علوم‌آموز هستم. هر سؤالی از علوم ${AppLocalizations(const Locale('fa')).gradeLabel(ctrl.profile.gradeId)} داری بپرس تا مرحله‌به‌مرحله کمکت کنم!'
            : "Hi! I'm the OloomAmooz AI Science Tutor. Ask me any Grade ${ctrl.profile.gradeId} science question!",
      });
    }
  }

  Future<void> _send([String? quickPrompt]) async {
    final text = (quickPrompt ?? _input.text).trim();
    if (text.isEmpty || _sending) return;
    _input.clear();

    final ctrl = context.read<AppController>();
    setState(() {
      _messages.add({'role': 'user', 'content': text});
      _sending = true;
    });
    _scrollToEnd();

    final reply = await _service.ask(
      message: text,
      gradeId: ctrl.profile.gradeId,
      languageCode: ctrl.settings.languageCode,
      chapterTitle: widget.chapterTitle,
      history: _messages,
    );

    if (!mounted) return;
    setState(() {
      _messages.add({'role': 'assistant', 'content': reply.text});
      _sending = false;
    });
    await ctrl.storage.saveAiHistory(ctrl.profile.id, _messages);
    _scrollToEnd();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ctrl = context.watch<AppController>();
    final scheme = Theme.of(context).colorScheme;
    final quick = l10n.isFa
        ? ['فرمول چگالی را توضیح بده', 'قانون اهم چیست؟', 'pH اسید و باز']
        : ['Explain density', "What is Ohm's Law?", 'pH acids & bases'];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            AtomLogo(size: 30, animate: !ctrl.settings.reduceAnimations),
            const SizedBox(width: 10),
            Text(l10n.t('ai_assistant')),
          ],
        ),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              scrollDirection: Axis.horizontal,
              itemCount: quick.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) => ActionChip(
                label: Text(quick[i]),
                onPressed: () => _send(quick[i]),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length + (_sending ? 1 : 0),
              itemBuilder: (_, i) {
                if (i == _messages.length) {
                  return const Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    ),
                  );
                }
                final m = _messages[i];
                final isUser = m['role'] == 'user';
                return Align(
                  alignment:
                      isUser ? Alignment.centerLeft : Alignment.centerRight,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 320),
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 11),
                    decoration: BoxDecoration(
                      color: isUser
                          ? scheme.primary
                          : Theme.of(context).cardTheme.color,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text(
                      m['content'] ?? '',
                      style: TextStyle(
                        color: isUser ? Colors.white : null,
                        height: 1.6,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _input,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: l10n.isFa
                            ? 'سؤال علومت را بپرس...'
                            : 'Ask your science question...',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _sending ? null : () => _send(),
                    icon: const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
