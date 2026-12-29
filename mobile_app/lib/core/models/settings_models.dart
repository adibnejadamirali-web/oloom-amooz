import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AppSettings {
  const AppSettings({
    this.languageCode = 'fa',
    this.themeMode = ThemeMode.system,
    this.accent = AppAccent.teal,
    this.fontScale = 1.0,
    this.notificationsEnabled = true,
    this.reduceAnimations = false,
  });

  final String languageCode;
  final ThemeMode themeMode;
  final AppAccent accent;
  final double fontScale;
  final bool notificationsEnabled;
  final bool reduceAnimations;

  AppSettings copyWith({
    String? languageCode,
    ThemeMode? themeMode,
    AppAccent? accent,
    double? fontScale,
    bool? notificationsEnabled,
    bool? reduceAnimations,
  }) {
    return AppSettings(
      languageCode: languageCode ?? this.languageCode,
      themeMode: themeMode ?? this.themeMode,
      accent: accent ?? this.accent,
      fontScale: fontScale ?? this.fontScale,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      reduceAnimations: reduceAnimations ?? this.reduceAnimations,
    );
  }

  Map<String, dynamic> toJson() => {
        'language_code': languageCode,
        'theme_mode': themeMode.name,
        'accent': accent.name,
        'font_scale': fontScale,
        'notifications_enabled': notificationsEnabled,
        'reduce_animations': reduceAnimations,
      };

  factory AppSettings.fromJson(Map<String, dynamic> j) {
    final modeName = (j['theme_mode'] ?? 'system').toString();
    final accentName = (j['accent'] ?? 'teal').toString();
    return AppSettings(
      languageCode: (j['language_code'] ?? 'fa').toString(),
      themeMode: ThemeMode.values.firstWhere(
        (m) => m.name == modeName,
        orElse: () => ThemeMode.system,
      ),
      accent: AppAccent.values.firstWhere(
        (a) => a.name == accentName,
        orElse: () => AppAccent.teal,
      ),
      fontScale: ((j['font_scale'] ?? 1.0) as num).toDouble().clamp(0.85, 1.3),
      notificationsEnabled: (j['notifications_enabled'] ?? true) as bool,
      reduceAnimations: (j['reduce_animations'] ?? false) as bool,
    );
  }
}

class DownloadItem {
  const DownloadItem({
    required this.id,
    required this.title,
    required this.type,
    required this.localPath,
    required this.sizeBytes,
    required this.downloadedAt,
  });

  final String id;
  final String title;
  final String type; // 'pdf' | 'video' | 'model3d'
  final String localPath;
  final int sizeBytes;
  final DateTime downloadedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'type': type,
        'local_path': localPath,
        'size_bytes': sizeBytes,
        'downloaded_at': downloadedAt.toIso8601String(),
      };

  factory DownloadItem.fromJson(Map<String, dynamic> j) => DownloadItem(
        id: j['id'].toString(),
        title: (j['title'] ?? '').toString(),
        type: (j['type'] ?? 'pdf').toString(),
        localPath: (j['local_path'] ?? '').toString(),
        sizeBytes: ((j['size_bytes'] ?? 0) as num).toInt(),
        downloadedAt: DateTime.tryParse((j['downloaded_at'] ?? '').toString()) ??
            DateTime.now(),
      );
}
