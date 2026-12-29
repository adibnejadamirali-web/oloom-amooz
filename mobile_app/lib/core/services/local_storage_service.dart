import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  LocalStorageService(this._prefs);
  final SharedPreferences _prefs;

  static const _kOnboardingDone = 'onboarding_done';
  static const _kProfile = 'user_profile_v1';
  static const _kSettings = 'app_settings_v1';
  static const _kNotesPrefix = 'notes_';
  static const _kAttemptsPrefix = 'quiz_attempts_';
  static const _kCustomQuizzesPrefix = 'custom_quizzes_';
  static const _kFlashcardsPrefix = 'flashcard_decks_';
  static const _kDownloads = 'downloads_registry_v1';
  static const _kPdfProgressPrefix = 'pdf_progress_';
  static const _kVideoProgressPrefix = 'video_progress_';
  static const _kSavedBookletsPrefix = 'saved_booklets_';
  static const _kMissionProgressPrefix = 'missions_';
  static const _kCommunityLocal = 'community_local_posts_v1';
  static const _kAiHistoryPrefix = 'ai_history_';
  static const _kLastStudy = 'last_study_v1';

  bool get onboardingDone => _prefs.getBool(_kOnboardingDone) ?? false;
  Future<void> setOnboardingDone(bool val) =>
      _prefs.setBool(_kOnboardingDone, val);

  Map<String, dynamic>? readJsonMap(String key) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      return Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) {
      return null;
    }
  }

  Future<void> writeJsonMap(String key, Map<String, dynamic> map) =>
      _prefs.setString(key, jsonEncode(map));

  List<Map<String, dynamic>> readJsonList(String key) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List;
      return decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> writeJsonList(String key, List<Map<String, dynamic>> list) =>
      _prefs.setString(key, jsonEncode(list));

  // Profile & Settings
  Map<String, dynamic>? getProfile() => readJsonMap(_kProfile);
  Future<void> saveProfile(Map<String, dynamic> data) =>
      writeJsonMap(_kProfile, data);

  Map<String, dynamic>? getSettings() => readJsonMap(_kSettings);
  Future<void> saveSettings(Map<String, dynamic> data) =>
      writeJsonMap(_kSettings, data);

  // Per-user isolated data
  List<Map<String, dynamic>> getNotes(String userId) =>
      readJsonList('$_kNotesPrefix$userId');
  Future<void> saveNotes(String userId, List<Map<String, dynamic>> list) =>
      writeJsonList('$_kNotesPrefix$userId', list);

  List<Map<String, dynamic>> getQuizAttempts(String userId) =>
      readJsonList('$_kAttemptsPrefix$userId');
  Future<void> saveQuizAttempts(
          String userId, List<Map<String, dynamic>> list) =>
      writeJsonList('$_kAttemptsPrefix$userId', list);

  List<Map<String, dynamic>> getCustomQuizzes(String userId) =>
      readJsonList('$_kCustomQuizzesPrefix$userId');
  Future<void> saveCustomQuizzes(
          String userId, List<Map<String, dynamic>> list) =>
      writeJsonList('$_kCustomQuizzesPrefix$userId', list);

  List<Map<String, dynamic>> getFlashcardDecks(String userId) =>
      readJsonList('$_kFlashcardsPrefix$userId');
  Future<void> saveFlashcardDecks(
          String userId, List<Map<String, dynamic>> list) =>
      writeJsonList('$_kFlashcardsPrefix$userId', list);

  // Downloads registry
  List<Map<String, dynamic>> getDownloads() => readJsonList(_kDownloads);
  Future<void> saveDownloads(List<Map<String, dynamic>> list) =>
      writeJsonList(_kDownloads, list);

  // PDF reading state (per book)
  Map<String, dynamic>? getPdfProgress(String bookId) =>
      readJsonMap('$_kPdfProgressPrefix$bookId');
  Future<void> savePdfProgress(String bookId, Map<String, dynamic> data) =>
      writeJsonMap('$_kPdfProgressPrefix$bookId', data);

  // Video state (per video)
  Map<String, dynamic>? getVideoProgress(String videoId) =>
      readJsonMap('$_kVideoProgressPrefix$videoId');
  Future<void> saveVideoProgress(String videoId, Map<String, dynamic> data) =>
      writeJsonMap('$_kVideoProgressPrefix$videoId', data);

  // Saved booklets
  List<String> getSavedBooklets(String userId) =>
      _prefs.getStringList('$_kSavedBookletsPrefix$userId') ?? [];
  Future<void> saveBookletIds(String userId, List<String> ids) =>
      _prefs.setStringList('$_kSavedBookletsPrefix$userId', ids);

  // Daily mission counts keyed by yyyy-mm-dd
  Map<String, int> getMissionProgress(String userId, String dayKey) {
    final map = readJsonMap('$_kMissionProgressPrefix${userId}_$dayKey');
    if (map == null) return {};
    return map.map((k, v) => MapEntry(k, (v as num).toInt()));
  }

  Future<void> saveMissionProgress(
    String userId,
    String dayKey,
    Map<String, int> counts,
  ) =>
      writeJsonMap('$_kMissionProgressPrefix${userId}_$dayKey', counts);

  // Local community submissions (when offline/unconfigured)
  List<Map<String, dynamic>> getLocalCommunityPosts() =>
      readJsonList(_kCommunityLocal);
  Future<void> saveLocalCommunityPosts(List<Map<String, dynamic>> list) =>
      writeJsonList(_kCommunityLocal, list);

  // AI conversation history per user
  List<Map<String, dynamic>> getAiHistory(String userId) =>
      readJsonList('$_kAiHistoryPrefix$userId');
  Future<void> saveAiHistory(String userId, List<Map<String, dynamic>> list) =>
      writeJsonList('$_kAiHistoryPrefix$userId', list);

  // Last study pointer
  Map<String, dynamic>? getLastStudy() => readJsonMap(_kLastStudy);
  Future<void> saveLastStudy(Map<String, dynamic> map) =>
      writeJsonMap(_kLastStudy, map);

  // Backup export string
  String exportBackupJson(String userId) {
    return jsonEncode({
      'app': 'OloomAmooz',
      'exported_at': DateTime.now().toIso8601String(),
      'profile': getProfile(),
      'settings': getSettings(),
      'notes': getNotes(userId),
      'quiz_attempts': getQuizAttempts(userId),
      'custom_quizzes': getCustomQuizzes(userId),
      'flashcard_decks': getFlashcardDecks(userId),
      'saved_booklets': getSavedBooklets(userId),
    });
  }

  Future<void> clearTransientCache(String userId) async {
    await _prefs.remove('$_kAiHistoryPrefix$userId');
    await _prefs.remove(_kLastStudy);
  }
}
