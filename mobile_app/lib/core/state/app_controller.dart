import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/community_models.dart';
import '../models/gamification_models.dart';
import '../models/grade_models.dart';
import '../models/learning_models.dart';
import '../models/settings_models.dart';
import '../models/user_profile.dart';
import '../services/download_service.dart';
import '../services/local_storage_service.dart';
import '../services/supabase_service.dart';
import '../theme/app_theme.dart';

class AppController extends ChangeNotifier {
  AppController(this.storage, this.downloader);

  final LocalStorageService storage;
  final DownloadService downloader;
  final _uuid = const Uuid();

  bool _ready = false;
  bool get isReady => _ready;

  bool _loadingContent = false;
  bool get isLoadingContent => _loadingContent;

  AppSettings _settings = const AppSettings();
  AppSettings get settings => _settings;

  UserProfile _profile = const UserProfile(
    id: 'local_student',
    fullName: '',
    gradeId: 7,
    isGuest: true,
  );
  UserProfile get profile => _profile;

  bool get isConnected => SupabaseService.isReady;
  bool get isSignedIn => SupabaseService.currentUser != null;

  // Grade-scoped official content (ONLY from Supabase / Admin Panel — never fabricated)
  List<ScienceBook> _books = [];
  List<ScienceBook> get books => _books;

  List<ChapterModel> _chapters = [];
  List<ChapterModel> get chapters => _chapters;

  List<ChapterVideo> _videos = [];
  List<ChapterVideo> get videos => _videos;

  List<Model3DItem> _models3d = [];
  List<Model3DItem> get models3d => _models3d;

  List<RecommendedWebsite> _websites = [];
  List<RecommendedWebsite> get websites => _websites;

  List<QuizModel> _serverQuizzes = [];
  List<QuizModel> _customQuizzes = [];
  List<QuizModel> get quizzes => [..._customQuizzes, ..._serverQuizzes];

  // User-isolated local data
  List<StudyNote> _notes = [];
  List<StudyNote> get notes => _notes;

  List<QuizAttempt> _quizAttempts = [];
  List<QuizAttempt> get quizAttempts => _quizAttempts;

  List<FlashcardDeck> _flashcardDecks = [];
  List<FlashcardDeck> get flashcardDecks => _flashcardDecks;

  List<DownloadItem> _downloads = [];
  List<DownloadItem> get downloads => _downloads;

  List<String> _savedBookletIds = [];
  List<String> get savedBookletIds => _savedBookletIds;

  List<CommunityPost> _communityPosts = [];
  List<CommunityPost> get communityPosts => _communityPosts;

  List<DailyMission> _missions = DailyMission.defaults;
  List<DailyMission> get missions => _missions;

  List<LeaderboardEntry> _leaderboard = [];
  List<LeaderboardEntry> get leaderboard => _leaderboard;

  String? _lastStudyTitle;
  String? get lastStudyTitle => _lastStudyTitle;

  String? _lastStudyType;
  String? get lastStudyType => _lastStudyType;

  String? _pendingBadgeUnlock;
  String? consumeBadgeUnlock() {
    final val = _pendingBadgeUnlock;
    _pendingBadgeUnlock = null;
    return val;
  }

  String get _dayKey {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  Future<void> initialize() async {
    final savedSettings = storage.getSettings();
    if (savedSettings != null) {
      _settings = AppSettings.fromJson(savedSettings);
    }

    final savedProfile = storage.getProfile();
    if (savedProfile != null) {
      _profile = UserProfile.fromJson(savedProfile);
    }

    if (SupabaseService.isReady && SupabaseService.currentUser != null) {
      await _syncProfileFromSupabase();
    }

    _loadUserScopedLocalData();
    await refreshContentForGrade(_profile.gradeId);

    final last = storage.getLastStudy();
    if (last != null) {
      _lastStudyTitle = last['title']?.toString();
      _lastStudyType = last['type']?.toString();
    }

    _ready = true;
    notifyListeners();
  }

  void _loadUserScopedLocalData() {
    final uid = _profile.id;
    _notes = storage.getNotes(uid).map(StudyNote.fromJson).toList()
      ..sort((a, b) {
        if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
        return b.updatedAt.compareTo(a.updatedAt);
      });
    _quizAttempts =
        storage.getQuizAttempts(uid).map(QuizAttempt.fromJson).toList();
    _customQuizzes =
        storage.getCustomQuizzes(uid).map(QuizModel.fromJson).toList();
    _flashcardDecks =
        storage.getFlashcardDecks(uid).map(FlashcardDeck.fromJson).toList();
    _downloads = storage.getDownloads().map(DownloadItem.fromJson).toList();
    _savedBookletIds = storage.getSavedBooklets(uid);
    _communityPosts = storage
        .getLocalCommunityPosts()
        .map(CommunityPost.fromJson)
        .toList();

    final counts = storage.getMissionProgress(uid, _dayKey);
    _missions = DailyMission.defaults
        .map((m) => m.copyWith(progress: counts[m.actionType] ?? 0))
        .toList();
  }

  // -------------------- SETTINGS --------------------
  Future<void> updateSettings(AppSettings next) async {
    _settings = next;
    await storage.saveSettings(next.toJson());
    notifyListeners();
  }

  Future<void> setLanguage(String code) =>
      updateSettings(_settings.copyWith(languageCode: code));

  Future<void> setThemeMode(ThemeMode mode) =>
      updateSettings(_settings.copyWith(themeMode: mode));

  Future<void> setAccent(AppAccent accent) =>
      updateSettings(_settings.copyWith(accent: accent));

  Future<void> setFontScale(double scale) =>
      updateSettings(_settings.copyWith(fontScale: scale));

  Future<void> setReduceAnimations(bool reduce) =>
      updateSettings(_settings.copyWith(reduceAnimations: reduce));

  Future<void> setNotificationsEnabled(bool enabled) =>
      updateSettings(_settings.copyWith(notificationsEnabled: enabled));

  // -------------------- ONBOARDING & GRADE --------------------
  Future<void> completeOnboardingWithGrade(int gradeId) async {
    _profile = _profile.copyWith(gradeId: gradeId.clamp(1, 9));
    await storage.saveProfile(_profile.toJson());
    await storage.setOnboardingDone(true);
    await _pushProfileIfOnline();
    await refreshContentForGrade(_profile.gradeId);
    notifyListeners();
  }

  Future<void> changeGrade(int gradeId) async {
    _profile = _profile.copyWith(gradeId: gradeId.clamp(1, 9));
    await storage.saveProfile(_profile.toJson());
    await _pushProfileIfOnline();
    await refreshContentForGrade(_profile.gradeId);
    notifyListeners();
  }

  Future<void> updateProfileInfo({
    String? fullName,
    String? avatarPath,
    bool? isPublicLeaderboard,
  }) async {
    _profile = _profile.copyWith(
      fullName: fullName ?? _profile.fullName,
      avatarPath: avatarPath ?? _profile.avatarPath,
      isPublicLeaderboard: isPublicLeaderboard ?? _profile.isPublicLeaderboard,
    );
    await storage.saveProfile(_profile.toJson());
    await _pushProfileIfOnline();
    notifyListeners();
  }

  Future<void> recordLastStudy(String title, String type) async {
    _lastStudyTitle = title;
    _lastStudyType = type;
    await storage.saveLastStudy({'title': title, 'type': type});
    notifyListeners();
  }

  // -------------------- AUTH --------------------
  Future<String?> signUp({
    required String fullName,
    required String emailOrPhone,
    required String password,
    required int gradeId,
  }) async {
    final isEmail = emailOrPhone.contains('@');
    if (SupabaseService.isReady) {
      try {
        final res = isEmail
            ? await SupabaseService.client!.auth.signUp(
                email: emailOrPhone.trim(),
                password: password,
                data: {'full_name': fullName.trim(), 'grade_id': gradeId},
              )
            : await SupabaseService.client!.auth.signUp(
                phone: emailOrPhone.trim(),
                password: password,
                data: {'full_name': fullName.trim(), 'grade_id': gradeId},
              );
        if (res.user != null) {
          _profile = _profile.copyWith(
            id: res.user!.id,
            fullName: fullName.trim(),
            email: isEmail ? emailOrPhone.trim() : null,
            phone: isEmail ? null : emailOrPhone.trim(),
            gradeId: gradeId,
            isGuest: false,
          );
          await storage.saveProfile(_profile.toJson());
          _loadUserScopedLocalData();
          await refreshContentForGrade(gradeId);
          notifyListeners();
        }
        return null;
      } on AuthException catch (e) {
        return e.message;
      } catch (e) {
        return e.toString();
      }
    }

    // Local isolated account fallback when Supabase is not configured yet
    _profile = UserProfile(
      id: 'local_${emailOrPhone.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '_')}',
      fullName: fullName.trim(),
      email: isEmail ? emailOrPhone.trim() : null,
      phone: isEmail ? null : emailOrPhone.trim(),
      gradeId: gradeId,
      isGuest: false,
    );
    await storage.saveProfile(_profile.toJson());
    _loadUserScopedLocalData();
    notifyListeners();
    return null;
  }

  Future<String?> signIn({
    required String emailOrPhone,
    required String password,
  }) async {
    final isEmail = emailOrPhone.contains('@');
    if (SupabaseService.isReady) {
      try {
        final res = isEmail
            ? await SupabaseService.client!.auth.signInWithPassword(
                email: emailOrPhone.trim(),
                password: password,
              )
            : await SupabaseService.client!.auth.signInWithPassword(
                phone: emailOrPhone.trim(),
                password: password,
              );
        if (res.user != null) {
          await _syncProfileFromSupabase();
          _loadUserScopedLocalData();
          await refreshContentForGrade(_profile.gradeId);
          notifyListeners();
        }
        return null;
      } on AuthException catch (e) {
        return e.message;
      } catch (e) {
        return e.toString();
      }
    }

    _profile = _profile.copyWith(
      id: 'local_${emailOrPhone.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '_')}',
      email: isEmail ? emailOrPhone.trim() : null,
      phone: isEmail ? null : emailOrPhone.trim(),
      isGuest: false,
    );
    await storage.saveProfile(_profile.toJson());
    _loadUserScopedLocalData();
    notifyListeners();
    return null;
  }

  Future<String?> resetPassword(String email) async {
    if (!SupabaseService.isReady) {
      return _settings.languageCode == 'fa'
          ? 'بازیابی رمز عبور نیازمند اتصال به سرور Supabase است.'
          : 'Password reset requires a connected Supabase backend.';
    }
    try {
      await SupabaseService.client!.auth.resetPasswordForEmail(email.trim());
      return null;
    } on AuthException catch (e) {
      return e.message;
    }
  }

  Future<void> signOut() async {
    if (SupabaseService.isReady) {
      await SupabaseService.client!.auth.signOut();
    }
    _profile = UserProfile(
      id: 'local_student',
      fullName: '',
      gradeId: _profile.gradeId,
      isGuest: true,
    );
    await storage.saveProfile(_profile.toJson());
    _loadUserScopedLocalData();
    notifyListeners();
  }

  Future<void> _syncProfileFromSupabase() async {
    final client = SupabaseService.client;
    final user = SupabaseService.currentUser;
    if (client == null || user == null) return;
    try {
      final row = await client
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();
      if (row != null) {
        _profile = UserProfile.fromJson({...row, 'is_guest': false});
        await storage.saveProfile(_profile.toJson());
      }
    } catch (_) {}
  }

  Future<void> _pushProfileIfOnline() async {
    final client = SupabaseService.client;
    final user = SupabaseService.currentUser;
    if (client == null || user == null) return;
    try {
      await client.from('profiles').update({
        'full_name': _profile.fullName,
        'grade_id': _profile.gradeId,
        'xp_total': _profile.xpTotal,
        'level': _profile.level,
        'is_public_leaderboard': _profile.isPublicLeaderboard,
        'preferred_language': _settings.languageCode,
      }).eq('id', user.id);
    } catch (_) {}
  }

  // -------------------- REMOTE CONTENT (ADMIN-MANAGED) --------------------
  Future<void> refreshContentForGrade(int gradeId) async {
    final client = SupabaseService.client;
    if (client == null) {
      _books = [];
      _chapters = [];
      _videos = [];
      _models3d = [];
      _websites = [];
      _serverQuizzes = [];
      _leaderboard = [
        LeaderboardEntry(
          userId: _profile.id,
          displayName: _profile.fullName.isEmpty
              ? 'شما'
              : _profile.fullName,
          gradeId: _profile.gradeId,
          xpTotal: _profile.xpTotal,
          level: _profile.level,
        ),
      ];
      notifyListeners();
      return;
    }

    _loadingContent = true;
    notifyListeners();
    try {
      final results = await Future.wait([
        client
            .from('science_books')
            .select()
            .eq('grade_id', gradeId)
            .eq('is_published', true),
        client
            .from('chapters')
            .select()
            .eq('grade_id', gradeId)
            .eq('is_published', true)
            .order('chapter_number'),
        client
            .from('chapter_videos')
            .select()
            .eq('grade_id', gradeId)
            .eq('is_published', true)
            .order('sort_order'),
        client
            .from('models_3d')
            .select()
            .eq('grade_id', gradeId)
            .eq('is_published', true),
        client
            .from('recommended_websites')
            .select()
            .or('grade_id.eq.$gradeId,grade_id.is.null'),
        client
            .from('quizzes')
            .select('*, questions:quiz_questions(*)')
            .eq('grade_id', gradeId)
            .eq('is_published', true),
        client
            .from('community_posts')
            .select()
            .eq('moderation_status', 'approved')
            .order('created_at', ascending: false)
            .limit(40),
        client.from('leaderboard_view').select().limit(50),
      ]);

      _books = (results[0] as List)
          .map((e) => ScienceBook.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      _chapters = (results[1] as List)
          .map((e) => ChapterModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      _videos = (results[2] as List)
          .map((e) => ChapterVideo.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      _models3d = (results[3] as List)
          .map((e) => Model3DItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      _websites = (results[4] as List)
          .map((e) =>
              RecommendedWebsite.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      _serverQuizzes = (results[5] as List)
          .map((e) => QuizModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      final remotePosts = (results[6] as List)
          .map(
              (e) => CommunityPost.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      final localPending = storage
          .getLocalCommunityPosts()
          .map(CommunityPost.fromJson)
          .where((p) => p.moderationStatus == 'pending');
      _communityPosts = [...localPending, ...remotePosts];
      _leaderboard = (results[7] as List)
          .map((e) =>
              LeaderboardEntry.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      // Keep existing cached view on network issue
    } finally {
      _loadingContent = false;
      notifyListeners();
    }
  }

  // -------------------- GAMIFICATION (REAL XP & MISSIONS) --------------------
  Future<void> awardXp(int amount, String actionType) async {
    if (amount <= 0) return;
    final oldXp = _profile.xpTotal;
    final newXp = oldXp + amount;
    final newLevel = (newXp ~/ 100) + 1;

    _profile = _profile.copyWith(xpTotal: newXp, level: newLevel);
    await storage.saveProfile(_profile.toJson());

    // Update daily mission progress
    final counts = storage.getMissionProgress(_profile.id, _dayKey);
    counts[actionType] = (counts[actionType] ?? 0) + 1;
    await storage.saveMissionProgress(_profile.id, _dayKey, counts);
    _missions = DailyMission.defaults
        .map((m) => m.copyWith(progress: counts[m.actionType] ?? 0))
        .toList();

    // Check newly unlocked badge
    for (final badge in BadgeItem.catalog) {
      if (oldXp < badge.requiredXp && newXp >= badge.requiredXp) {
        _pendingBadgeUnlock =
            _settings.languageCode == 'fa' ? badge.titleFa : badge.titleEn;
        break;
      }
    }

    // Sync XP event if online
    final client = SupabaseService.client;
    final user = SupabaseService.currentUser;
    if (client != null && user != null) {
      try {
        await client.from('xp_events').insert({
          'user_id': user.id,
          'event_type': actionType,
          'xp_amount': amount.clamp(1, 100),
        });
        await _pushProfileIfOnline();
      } catch (_) {}
    }

    notifyListeners();
  }

  // -------------------- NOTES CRUD --------------------
  Future<void> addOrUpdateNote({
    String? existingId,
    required String title,
    required String body,
    String chapterLabel = '',
    bool isPinned = false,
  }) async {
    final now = DateTime.now();
    if (existingId != null) {
      _notes = _notes
          .map((n) => n.id == existingId
              ? n.copyWith(
                  title: title,
                  body: body,
                  chapterLabel: chapterLabel,
                  isPinned: isPinned,
                  updatedAt: now,
                )
              : n)
          .toList();
    } else {
      _notes = [
        StudyNote(
          id: _uuid.v4(),
          userId: _profile.id,
          gradeId: _profile.gradeId,
          title: title,
          body: body,
          chapterLabel: chapterLabel,
          isPinned: isPinned,
          updatedAt: now,
        ),
        ..._notes,
      ];
      await awardXp(15, 'note_created');
    }
    _notes.sort((a, b) {
      if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });
    await storage.saveNotes(
        _profile.id, _notes.map((e) => e.toJson()).toList());
    notifyListeners();
  }

  Future<void> deleteNote(String id) async {
    _notes.removeWhere((n) => n.id == id);
    await storage.saveNotes(
        _profile.id, _notes.map((e) => e.toJson()).toList());
    notifyListeners();
  }

  Future<void> togglePinNote(String id) async {
    _notes = _notes
        .map((n) => n.id == id ? n.copyWith(isPinned: !n.isPinned) : n)
        .toList();
    _notes.sort((a, b) {
      if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });
    await storage.saveNotes(
        _profile.id, _notes.map((e) => e.toJson()).toList());
    notifyListeners();
  }

  // -------------------- SAVED BOOKLETS --------------------
  Future<void> toggleSaveBooklet(String id) async {
    if (_savedBookletIds.contains(id)) {
      _savedBookletIds.remove(id);
    } else {
      _savedBookletIds.add(id);
    }
    await storage.saveBookletIds(_profile.id, _savedBookletIds);
    notifyListeners();
  }

  // -------------------- QUIZZES & FLASHCARDS --------------------
  Future<void> createCustomQuiz(QuizModel quiz) async {
    _customQuizzes = [quiz, ..._customQuizzes];
    await storage.saveCustomQuizzes(
      _profile.id,
      _customQuizzes.map((e) => e.toJson()).toList(),
    );
    await awardXp(20, 'quiz_created');
    notifyListeners();
  }

  Future<void> recordQuizAttempt(QuizAttempt attempt) async {
    _quizAttempts = [attempt, ..._quizAttempts];
    await storage.saveQuizAttempts(
      _profile.id,
      _quizAttempts.map((e) => e.toJson()).toList(),
    );
    await awardXp(attempt.xpEarned, 'quiz_completed');
    notifyListeners();
  }

  Future<void> saveFlashcardDeck(FlashcardDeck deck) async {
    final idx = _flashcardDecks.indexWhere((d) => d.id == deck.id);
    if (idx >= 0) {
      _flashcardDecks[idx] = deck;
    } else {
      _flashcardDecks = [deck, ..._flashcardDecks];
    }
    await storage.saveFlashcardDecks(
      _profile.id,
      _flashcardDecks.map((e) => e.toJson()).toList(),
    );
    notifyListeners();
  }

  Future<void> deleteFlashcardDeck(String id) async {
    _flashcardDecks.removeWhere((d) => d.id == id);
    await storage.saveFlashcardDecks(
      _profile.id,
      _flashcardDecks.map((e) => e.toJson()).toList(),
    );
    notifyListeners();
  }

  // -------------------- COMMUNITY --------------------
  Future<void> submitCommunityPost({
    required String postType,
    required String title,
    required String body,
  }) async {
    final post = CommunityPost(
      id: _uuid.v4(),
      authorId: _profile.id,
      authorName: _profile.fullName.isEmpty
          ? 'دانش‌آموز علوم‌آموز'
          : _profile.fullName,
      gradeId: _profile.gradeId,
      postType: postType,
      title: title,
      body: body,
      moderationStatus: 'pending', // Always pending moderation
      createdAt: DateTime.now(),
    );

    final client = SupabaseService.client;
    final user = SupabaseService.currentUser;
    if (client != null && user != null) {
      try {
        await client.from('community_posts').insert({
          'author_id': user.id,
          'author_name': post.authorName,
          'grade_id': post.gradeId,
          'post_type': post.postType,
          'title': post.title,
          'body': post.body,
          'moderation_status': 'pending',
        });
      } catch (_) {}
    }

    _communityPosts = [post, ..._communityPosts];
    final localList = storage.getLocalCommunityPosts();
    localList.insert(0, post.toJson());
    await storage.saveLocalCommunityPosts(localList);
    notifyListeners();
  }

  Future<void> toggleLikePost(String id) async {
    _communityPosts = _communityPosts.map((p) {
      if (p.id != id) return p;
      final liked = !p.isLiked;
      return p.copyWith(
        isLiked: liked,
        likesCount: (p.likesCount + (liked ? 1 : -1)).clamp(0, 999999),
      );
    }).toList();
    notifyListeners();
  }

  Future<void> toggleSavePost(String id) async {
    _communityPosts = _communityPosts
        .map((p) => p.id == id ? p.copyWith(isSaved: !p.isSaved) : p)
        .toList();
    notifyListeners();
  }

  Future<void> reportPost(String postId, String reason) async {
    final client = SupabaseService.client;
    final user = SupabaseService.currentUser;
    if (client != null && user != null) {
      try {
        await client.from('community_reports').insert({
          'reporter_id': user.id,
          'post_id': postId,
          'reason': reason,
        });
      } catch (_) {}
    }
  }

  // -------------------- DOWNLOADS --------------------
  Future<void> registerDownload(DownloadItem item) async {
    _downloads.removeWhere((d) => d.id == item.id);
    _downloads.insert(0, item);
    await storage.saveDownloads(_downloads.map((e) => e.toJson()).toList());
    notifyListeners();
  }

  Future<void> removeDownload(DownloadItem item) async {
    await downloader.deleteLocal(item.localPath);
    _downloads.removeWhere((d) => d.id == item.id);
    await storage.saveDownloads(_downloads.map((e) => e.toJson()).toList());
    notifyListeners();
  }

  DownloadItem? findDownload(String id) {
    for (final d in _downloads) {
      if (d.id == id) return d;
    }
    return null;
  }

  Future<void> clearAppCache() async {
    await downloader.clearTempCache();
    await storage.clearTransientCache(_profile.id);
    notifyListeners();
  }
}
