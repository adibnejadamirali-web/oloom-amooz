class UserProfile {
  const UserProfile({
    required this.id,
    required this.fullName,
    required this.gradeId,
    this.email,
    this.phone,
    this.avatarPath,
    this.xpTotal = 0,
    this.level = 1,
    this.streakDays = 0,
    this.lastChapterId,
    this.lastChapterTitle,
    this.isGuest = true,
    this.isPublicLeaderboard = true,
  });

  final String id;
  final String fullName;
  final int gradeId;
  final String? email;
  final String? phone;
  final String? avatarPath;
  final int xpTotal;
  final int level;
  final int streakDays;
  final String? lastChapterId;
  final String? lastChapterTitle;
  final bool isGuest;
  final bool isPublicLeaderboard;

  UserProfile copyWith({
    String? id,
    String? fullName,
    int? gradeId,
    String? email,
    String? phone,
    String? avatarPath,
    int? xpTotal,
    int? level,
    int? streakDays,
    String? lastChapterId,
    String? lastChapterTitle,
    bool? isGuest,
    bool? isPublicLeaderboard,
  }) {
    return UserProfile(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      gradeId: gradeId ?? this.gradeId,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      avatarPath: avatarPath ?? this.avatarPath,
      xpTotal: xpTotal ?? this.xpTotal,
      level: level ?? this.level,
      streakDays: streakDays ?? this.streakDays,
      lastChapterId: lastChapterId ?? this.lastChapterId,
      lastChapterTitle: lastChapterTitle ?? this.lastChapterTitle,
      isGuest: isGuest ?? this.isGuest,
      isPublicLeaderboard: isPublicLeaderboard ?? this.isPublicLeaderboard,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'full_name': fullName,
        'grade_id': gradeId,
        'email': email,
        'phone': phone,
        'avatar_url': avatarPath,
        'xp_total': xpTotal,
        'level': level,
        'streak_days': streakDays,
        'last_chapter_id': lastChapterId,
        'last_chapter_title': lastChapterTitle,
        'is_guest': isGuest,
        'is_public_leaderboard': isPublicLeaderboard,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        id: (json['id'] ?? 'local_student').toString(),
        fullName: (json['full_name'] ?? '').toString(),
        gradeId: ((json['grade_id'] ?? 7) as num).toInt().clamp(1, 9),
        email: json['email']?.toString(),
        phone: json['phone']?.toString(),
        avatarPath: json['avatar_url']?.toString(),
        xpTotal: ((json['xp_total'] ?? 0) as num).toInt(),
        level: ((json['level'] ?? 1) as num).toInt(),
        streakDays: ((json['streak_days'] ?? 0) as num).toInt(),
        lastChapterId: json['last_chapter_id']?.toString(),
        lastChapterTitle: json['last_chapter_title']?.toString(),
        isGuest: (json['is_guest'] ?? false) as bool,
        isPublicLeaderboard: (json['is_public_leaderboard'] ?? true) as bool,
      );
}
