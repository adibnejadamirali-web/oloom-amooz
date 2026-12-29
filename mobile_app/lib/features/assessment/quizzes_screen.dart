import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/models/learning_models.dart';
import '../../core/state/app_controller.dart';
import '../../core/widgets/empty_state_card.dart';
import '../../core/widgets/glass_card.dart';

class QuizzesScreen extends StatefulWidget {
  const QuizzesScreen({super.key});

  @override
  State<QuizzesScreen> createState() => _QuizzesScreenState();
}

class _QuizzesScreenState extends State<QuizzesScreen> {
  Future<void> _openQuizCreator() async {
    final l10n = AppLocalizations.of(context);
    final titleCtrl = TextEditingController();
    final qCtrl = TextEditingController();
    final opts = List.generate(4, (_) => TextEditingController());
    int correctIdx = 0;

    final created = await showModalBottomSheet<bool>(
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
                  l10n.isFa ? 'طراحی آزمون شخصی' : 'Create Personal Quiz',
                  style: Theme.of(ctx)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: titleCtrl,
                  decoration: InputDecoration(
                    labelText: l10n.isFa ? 'عنوان آزمون' : 'Quiz title',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: qCtrl,
                  decoration: InputDecoration(
                    labelText: l10n.isFa ? 'متن سؤال تستی' : 'Question prompt',
                  ),
                ),
                const SizedBox(height: 10),
                for (int i = 0; i < 4; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Radio<int>(
                          value: i,
                          groupValue: correctIdx,
                          onChanged: (v) => setS(() => correctIdx = v ?? 0),
                        ),
                        Expanded(
                          child: TextField(
                            controller: opts[i],
                            decoration: InputDecoration(
                              labelText: l10n.isFa
                                  ? 'گزینه ${i + 1}'
                                  : 'Option ${i + 1}',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: () {
                    if (titleCtrl.text.trim().isEmpty ||
                        qCtrl.text.trim().isEmpty) {
                      return;
                    }
                    Navigator.pop(ctx, true);
                  },
                  icon: const Icon(Icons.check_rounded),
                  label: Text(l10n.t('save')),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (created == true && mounted) {
      final ctrl = context.read<AppController>();
      final quiz = QuizModel(
        id: const Uuid().v4(),
        gradeId: ctrl.profile.gradeId,
        title: titleCtrl.text.trim(),
        quizType: 'mcq',
        isUserCreated: true,
        xpReward: 25,
        questions: [
          QuizQuestion(
            id: const Uuid().v4(),
            type: 'mcq',
            prompt: qCtrl.text.trim(),
            options: opts
                .map((c) => c.text.trim().isEmpty ? 'گزینه' : c.text.trim())
                .toList(),
            correctIndex: correctIdx,
          ),
        ],
      );
      await ctrl.createCustomQuiz(quiz);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<AppController>();
    final l10n = AppLocalizations.of(context);
    final quizzes = ctrl.quizzes;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.t('quizzes'))),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openQuizCreator,
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.isFa ? 'آزمون شخصی' : 'Custom Quiz'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
        children: [
          if (quizzes.isEmpty)
            EmptyStateCard(
              icon: Icons.quiz_outlined,
              title: l10n.isFa
                  ? 'آزمون رسمی هنوز بارگذاری نشده است'
                  : 'No official quizzes uploaded yet',
              description: l10n.isFa
                  ? 'می‌توانی هم‌اکنون آزمون شخصی خودت را طراحی کنی و تمرین کنی، یا منتظر بارگذاری آزمون‌های رسمی از پنل مدیریت باشی.'
                  : 'Create your own personal quiz right now, or wait for official quizzes from the Admin Panel.',
              actionLabel:
                  l10n.isFa ? 'ساخت اولین آزمون شخصی' : 'Create Personal Quiz',
              onAction: _openQuizCreator,
            )
          else
            ...quizzes.map(
              (q) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ScienceCard(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => _QuizRunnerScreen(quiz: q),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF59E0B).withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.quiz_rounded,
                            color: Color(0xFFF59E0B)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              q.title,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800, fontSize: 15),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${q.questions.length} سؤال • +${q.xpReward} XP${q.isUserCreated ? ' • شخصی' : ''}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.play_arrow_rounded),
                    ],
                  ),
                ),
              ),
            ),
          if (ctrl.quizAttempts.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text(
              l10n.isFa ? 'تاریخچه آزمون‌های من' : 'My Recent Attempts',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 10),
            ...ctrl.quizAttempts.take(10).map(
                  (a) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: ScienceCard(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(a.quizTitle,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700)),
                          ),
                          Text(
                            '${a.score}/${a.maxScore}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF0EA5A4),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
          ],
        ],
      ),
    );
  }
}

class _QuizRunnerScreen extends StatefulWidget {
  const _QuizRunnerScreen({required this.quiz});
  final QuizModel quiz;

  @override
  State<_QuizRunnerScreen> createState() => _QuizRunnerScreenState();
}

class _QuizRunnerScreenState extends State<_QuizRunnerScreen> {
  int _step = 0;
  int _score = 0;
  int? _picked;
  bool _finished = false;
  bool _showAnswer = false;

  void _next() {
    final q = widget.quiz.questions[_step];
    if (q.type == 'mcq' && _picked == q.correctIndex) {
      _score += q.points;
    }
    if (_step + 1 < widget.quiz.questions.length) {
      setState(() {
        _step++;
        _picked = null;
        _showAnswer = false;
      });
    } else {
      _finish();
    }
  }

  Future<void> _finish() async {
    final maxScore =
        widget.quiz.questions.fold<int>(0, (s, q) => s + q.points);
    final attempt = QuizAttempt(
      id: const Uuid().v4(),
      quizId: widget.quiz.id,
      quizTitle: widget.quiz.title,
      gradeId: widget.quiz.gradeId,
      score: _score,
      maxScore: maxScore == 0 ? 1 : maxScore,
      xpEarned: widget.quiz.xpReward,
      completedAt: DateTime.now(),
    );
    await context.read<AppController>().recordQuizAttempt(attempt);
    if (mounted) setState(() => _finished = true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final maxScore =
        widget.quiz.questions.fold<int>(0, (s, q) => s + q.points);

    if (_finished) {
      final ratio = maxScore == 0 ? 0.0 : _score / maxScore;
      return Scaffold(
        appBar: AppBar(title: Text(widget.quiz.title)),
        body: Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.6, end: 1.0),
            duration: const Duration(milliseconds: 520),
            curve: Curves.elasticOut,
            builder: (_, scale, child) =>
                Transform.scale(scale: scale, child: child),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: ScienceCard(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      ratio >= 0.6
                          ? Icons.emoji_events_rounded
                          : Icons.thumb_up_alt_rounded,
                      size: 64,
                      color: const Color(0xFFF59E0B),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.isFa ? 'آفرین! آزمون تمام شد' : 'Quiz Completed!',
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '$_score / $maxScore',
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text('+${widget.quiz.xpReward} XP'),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(l10n.t('close')),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    final q = widget.quiz.questions[_step];
    return Scaffold(
      appBar: AppBar(
        title: Text('${_step + 1} / ${widget.quiz.questions.length}'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          LinearProgressIndicator(
            value: (_step + 1) / widget.quiz.questions.length,
            minHeight: 8,
            borderRadius: BorderRadius.circular(8),
          ),
          const SizedBox(height: 20),
          ScienceCard(
            child: Text(
              q.prompt,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                height: 1.6,
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (q.type == 'mcq')
            ...List.generate(q.options.length, (i) {
              final selected = _picked == i;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: ScienceCard(
                  onTap: () => setState(() => _picked = i),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      Icon(
                        selected
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_off_rounded,
                        color: selected
                            ? Theme.of(context).colorScheme.primary
                            : null,
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Text(q.options[i])),
                    ],
                  ),
                ),
              );
            })
          else ...[
            TextField(
              minLines: 4,
              maxLines: 8,
              decoration: InputDecoration(
                hintText: l10n.isFa
                    ? 'پاسخ تشریحی خودت را بنویس...'
                    : 'Write your answer...',
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () => setState(() => _showAnswer = !_showAnswer),
              child: Text(l10n.isFa
                  ? 'نمایش پاسخ نمونه'
                  : 'Reveal Sample Answer'),
            ),
            if (_showAnswer && q.modelAnswer.isNotEmpty) ...[
              const SizedBox(height: 10),
              ScienceCard(child: Text(q.modelAnswer)),
            ],
          ],
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: q.type == 'mcq' && _picked == null ? null : _next,
            child: Text(
              _step + 1 < widget.quiz.questions.length
                  ? (l10n.isFa ? 'سؤال بعدی' : 'Next Question')
                  : (l10n.isFa ? 'پایان و ثبت نتیجه' : 'Finish Quiz'),
            ),
          ),
        ],
      ),
    );
  }
}
