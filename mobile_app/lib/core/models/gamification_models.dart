class BadgeItem {
  const BadgeItem({
    required this.id,
    required this.titleFa,
    required this.titleEn,
    required this.descriptionFa,
    required this.iconName,
    required this.requiredXp,
  });

  final String id;
  final String titleFa;
  final String titleEn;
  final String descriptionFa;
  final String iconName;
  final int requiredXp;

  static const List<BadgeItem> catalog = [
    BadgeItem(
      id: 'curious_spark',
      titleFa: 'جرقه کنجکاوی',
      titleEn: 'Curious Spark',
      descriptionFa: 'کسب اولین امتیاز یادگیری در علوم‌آموز',
      iconName: 'auto_awesome',
      requiredXp: 10,
    ),
    BadgeItem(
      id: 'note_keeper',
      titleFa: 'یادداشت‌نویس منظم',
      titleEn: 'Note Keeper',
      descriptionFa: 'ثبت یادداشت و رسیدن به ۵۰ امتیاز',
      iconName: 'edit_note',
      requiredXp: 50,
    ),
    BadgeItem(
      id: 'quiz_explorer',
      titleFa: 'کاوشگر آزمون',
      titleEn: 'Quiz Explorer',
      descriptionFa: 'تکمیل آزمون‌ها و رسیدن به ۱۲۰ امتیاز',
      iconName: 'quiz',
      requiredXp: 120,
    ),
    BadgeItem(
      id: 'lab_scientist',
      titleFa: 'دانشمند آزمایشگاه',
      titleEn: 'Lab Scientist',
      descriptionFa: 'انجام آزمایش‌های مجازی و کسب ۲۰۰ امتیاز',
      iconName: 'science',
      requiredXp: 200,
    ),
    BadgeItem(
      id: 'game_master',
      titleFa: 'استاد بازی‌های علمی',
      titleEn: 'Game Master',
      descriptionFa: 'درخشش در بازی‌های آموزشی و کسب ۳۵۰ امتیاز',
      iconName: 'sports_esports',
      requiredXp: 350,
    ),
    BadgeItem(
      id: 'science_star',
      titleFa: 'ستاره علوم‌آموز',
      titleEn: 'Science Star',
      descriptionFa: 'رسیدن به ۶۰۰ امتیاز و تسلط علمی',
      iconName: 'military_tech',
      requiredXp: 600,
    ),
  ];
}

class DailyMission {
  const DailyMission({
    required this.id,
    required this.titleFa,
    required this.titleEn,
    required this.actionType,
    required this.targetCount,
    required this.xpReward,
    this.progress = 0,
  });

  final String id;
  final String titleFa;
  final String titleEn;
  final String actionType;
  final int targetCount;
  final int xpReward;
  final int progress;

  bool get isCompleted => progress >= targetCount;

  DailyMission copyWith({int? progress}) => DailyMission(
        id: id,
        titleFa: titleFa,
        titleEn: titleEn,
        actionType: actionType,
        targetCount: targetCount,
        xpReward: xpReward,
        progress: progress ?? this.progress,
      );

  static const List<DailyMission> defaults = [
    DailyMission(
      id: 'read_note',
      titleFa: 'یک یادداشت علمی بنویس',
      titleEn: 'Write a science note',
      actionType: 'note_created',
      targetCount: 1,
      xpReward: 20,
    ),
    DailyMission(
      id: 'play_game',
      titleFa: 'یک بازی علمی انجام بده',
      titleEn: 'Play a science game',
      actionType: 'game_played',
      targetCount: 1,
      xpReward: 25,
    ),
    DailyMission(
      id: 'complete_lab',
      titleFa: 'یک آزمایش در آزمایشگاه مجازی بساز',
      titleEn: 'Run a virtual lab experiment',
      actionType: 'lab_used',
      targetCount: 1,
      xpReward: 25,
    ),
    DailyMission(
      id: 'review_flashcard',
      titleFa: 'مرور یک دسته فلش‌کارت',
      titleEn: 'Review a flashcard deck',
      actionType: 'flashcard_reviewed',
      targetCount: 1,
      xpReward: 15,
    ),
    DailyMission(
      id: 'take_quiz',
      titleFa: 'یک آزمون علمی کامل کن',
      titleEn: 'Complete a science quiz',
      actionType: 'quiz_completed',
      targetCount: 1,
      xpReward: 40,
    ),
  ];
}

class LeaderboardEntry {
  const LeaderboardEntry({
    required this.userId,
    required this.displayName,
    required this.gradeId,
    required this.xpTotal,
    required this.level,
  });

  final String userId;
  final String displayName;
  final int gradeId;
  final int xpTotal;
  final int level;

  factory LeaderboardEntry.fromJson(Map<String, dynamic> j) => LeaderboardEntry(
        userId: (j['user_id'] ?? '').toString(),
        displayName: (j['display_name'] ?? 'دانش‌آموز').toString(),
        gradeId: ((j['grade_id'] ?? 7) as num).toInt(),
        xpTotal: ((j['xp_total'] ?? 0) as num).toInt(),
        level: ((j['level'] ?? 1) as num).toInt(),
      );
}
