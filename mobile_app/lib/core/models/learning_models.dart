class StudyNote {
  const StudyNote({
    required this.id,
    required this.userId,
    required this.gradeId,
    required this.title,
    required this.body,
    required this.updatedAt,
    this.chapterId,
    this.chapterLabel = '',
    this.isPinned = false,
  });

  final String id;
  final String userId;
  final int gradeId;
  final String? chapterId;
  final String chapterLabel;
  final String title;
  final String body;
  final bool isPinned;
  final DateTime updatedAt;

  StudyNote copyWith({
    String? title,
    String? body,
    String? chapterLabel,
    bool? isPinned,
    DateTime? updatedAt,
  }) {
    return StudyNote(
      id: id,
      userId: userId,
      gradeId: gradeId,
      chapterId: chapterId,
      chapterLabel: chapterLabel ?? this.chapterLabel,
      title: title ?? this.title,
      body: body ?? this.body,
      isPinned: isPinned ?? this.isPinned,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'grade_id': gradeId,
        'chapter_id': chapterId,
        'chapter_label': chapterLabel,
        'title': title,
        'body': body,
        'is_pinned': isPinned,
        'updated_at': updatedAt.toIso8601String(),
      };

  factory StudyNote.fromJson(Map<String, dynamic> j) => StudyNote(
        id: j['id'].toString(),
        userId: (j['user_id'] ?? 'local').toString(),
        gradeId: ((j['grade_id'] ?? 7) as num).toInt(),
        chapterId: j['chapter_id']?.toString(),
        chapterLabel: (j['chapter_label'] ?? '').toString(),
        title: (j['title'] ?? '').toString(),
        body: (j['body'] ?? '').toString(),
        isPinned: (j['is_pinned'] ?? false) as bool,
        updatedAt: DateTime.tryParse((j['updated_at'] ?? '').toString()) ??
            DateTime.now(),
      );
}

class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.type,
    required this.prompt,
    this.options = const [],
    this.correctIndex = 0,
    this.modelAnswer = '',
    this.explanation = '',
    this.points = 1,
  });

  final String id;
  final String type; // 'mcq' or 'descriptive'
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String modelAnswer;
  final String explanation;
  final int points;

  Map<String, dynamic> toJson() => {
        'id': id,
        'question_type': type,
        'prompt_fa': prompt,
        'options_json': options,
        'correct_index': correctIndex,
        'model_answer_fa': modelAnswer,
        'explanation_fa': explanation,
        'points': points,
      };

  factory QuizQuestion.fromJson(Map<String, dynamic> j) => QuizQuestion(
        id: j['id'].toString(),
        type: (j['question_type'] ?? 'mcq').toString(),
        prompt: (j['prompt_fa'] ?? '').toString(),
        options: List<String>.from(
          (j['options_json'] as List? ?? const []).map((e) => e.toString()),
        ),
        correctIndex: ((j['correct_index'] ?? 0) as num).toInt(),
        modelAnswer: (j['model_answer_fa'] ?? '').toString(),
        explanation: (j['explanation_fa'] ?? '').toString(),
        points: ((j['points'] ?? 1) as num).toInt(),
      );
}

class QuizModel {
  const QuizModel({
    required this.id,
    required this.gradeId,
    required this.title,
    required this.quizType,
    required this.questions,
    this.chapterId,
    this.timeLimitMinutes = 15,
    this.xpReward = 40,
    this.isUserCreated = false,
  });

  final String id;
  final int gradeId;
  final String? chapterId;
  final String title;
  final String quizType; // 'mcq' | 'descriptive' | 'mixed'
  final List<QuizQuestion> questions;
  final int timeLimitMinutes;
  final int xpReward;
  final bool isUserCreated;

  Map<String, dynamic> toJson() => {
        'id': id,
        'grade_id': gradeId,
        'chapter_id': chapterId,
        'title_fa': title,
        'quiz_type': quizType,
        'time_limit_minutes': timeLimitMinutes,
        'xp_reward': xpReward,
        'is_user_created': isUserCreated,
        'questions': questions.map((e) => e.toJson()).toList(),
      };

  factory QuizModel.fromJson(Map<String, dynamic> j) => QuizModel(
        id: j['id'].toString(),
        gradeId: ((j['grade_id'] ?? 7) as num).toInt(),
        chapterId: j['chapter_id']?.toString(),
        title: (j['title_fa'] ?? '').toString(),
        quizType: (j['quiz_type'] ?? 'mcq').toString(),
        timeLimitMinutes: ((j['time_limit_minutes'] ?? 15) as num).toInt(),
        xpReward: ((j['xp_reward'] ?? 40) as num).toInt(),
        isUserCreated: (j['is_user_created'] ?? false) as bool,
        questions: List<QuizQuestion>.from(
          (j['questions'] as List? ?? const []).map(
            (e) => QuizQuestion.fromJson(Map<String, dynamic>.from(e as Map)),
          ),
        ),
      );
}

class QuizAttempt {
  const QuizAttempt({
    required this.id,
    required this.quizId,
    required this.quizTitle,
    required this.gradeId,
    required this.score,
    required this.maxScore,
    required this.xpEarned,
    required this.completedAt,
  });

  final String id;
  final String quizId;
  final String quizTitle;
  final int gradeId;
  final int score;
  final int maxScore;
  final int xpEarned;
  final DateTime completedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'quiz_id': quizId,
        'quiz_title': quizTitle,
        'grade_id': gradeId,
        'score': score,
        'max_score': maxScore,
        'xp_earned': xpEarned,
        'completed_at': completedAt.toIso8601String(),
      };

  factory QuizAttempt.fromJson(Map<String, dynamic> j) => QuizAttempt(
        id: j['id'].toString(),
        quizId: (j['quiz_id'] ?? '').toString(),
        quizTitle: (j['quiz_title'] ?? '').toString(),
        gradeId: ((j['grade_id'] ?? 7) as num).toInt(),
        score: ((j['score'] ?? 0) as num).toInt(),
        maxScore: ((j['max_score'] ?? 1) as num).toInt(),
        xpEarned: ((j['xp_earned'] ?? 0) as num).toInt(),
        completedAt: DateTime.tryParse((j['completed_at'] ?? '').toString()) ??
            DateTime.now(),
      );
}

class FlashcardItem {
  const FlashcardItem({
    required this.front,
    required this.back,
  });

  final String front;
  final String back;

  Map<String, dynamic> toJson() => {'front': front, 'back': back};

  factory FlashcardItem.fromJson(Map<String, dynamic> j) => FlashcardItem(
        front: (j['front'] ?? '').toString(),
        back: (j['back'] ?? '').toString(),
      );
}

class FlashcardDeck {
  const FlashcardDeck({
    required this.id,
    required this.title,
    required this.gradeId,
    required this.cards,
  });

  final String id;
  final String title;
  final int gradeId;
  final List<FlashcardItem> cards;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'grade_id': gradeId,
        'cards': cards.map((e) => e.toJson()).toList(),
      };

  factory FlashcardDeck.fromJson(Map<String, dynamic> j) => FlashcardDeck(
        id: j['id'].toString(),
        title: (j['title'] ?? '').toString(),
        gradeId: ((j['grade_id'] ?? 7) as num).toInt(),
        cards: List<FlashcardItem>.from(
          (j['cards'] as List? ?? const []).map(
            (e) => FlashcardItem.fromJson(Map<String, dynamic>.from(e as Map)),
          ),
        ),
      );
}
