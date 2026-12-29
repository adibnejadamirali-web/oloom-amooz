import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/config/app_config.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/services/download_service.dart';
import '../../core/state/app_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/glass_card.dart';
import '../about/about_screen.dart';
import '../auth/auth_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  int _cacheBytes = 0;

  @override
  void initState() {
    super.initState();
    _loadCacheSize();
  }

  Future<void> _loadCacheSize() async {
    final size = await context.read<AppController>().downloader.totalCacheBytes();
    if (mounted) setState(() => _cacheBytes = size);
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<AppController>();
    final l10n = AppLocalizations.of(context);
    final s = ctrl.settings;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.t('settings'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 1. Language (fa / en)
          ScienceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('1. ${l10n.t('language')}',
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'fa', label: Text('فارسی')),
                    ButtonSegment(value: 'en', label: Text('English')),
                  ],
                  selected: {s.languageCode},
                  onSelectionChanged: (v) => ctrl.setLanguage(v.first),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // 2, 3, 4. Light / Dark / System Theme
          ScienceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '2–4. ${l10n.isFa ? 'ظاهر و تم برنامه' : 'Theme Mode'}',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                SegmentedButton<ThemeMode>(
                  segments: [
                    ButtonSegment(
                      value: ThemeMode.light,
                      label: Text(l10n.t('theme_light')),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      label: Text(l10n.t('theme_dark')),
                    ),
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text(l10n.t('theme_system')),
                    ),
                  ],
                  selected: {s.themeMode},
                  onSelectionChanged: (v) => ctrl.setThemeMode(v.first),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // 5. Accent color
          ScienceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('5. ${l10n.t('accent_color')}',
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: AppAccent.values.map((a) {
                    final selected = s.accent == a;
                    return ChoiceChip(
                      selected: selected,
                      avatar: CircleAvatar(backgroundColor: a.primary),
                      label: Text(l10n.isFa ? a.labelFa : a.labelEn),
                      onSelected: (_) => ctrl.setAccent(a),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // 6. Font size
          ScienceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '6. ${l10n.t('font_size')}: ${(s.fontScale * 100).round()}%',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                Slider(
                  value: s.fontScale,
                  min: 0.85,
                  max: 1.3,
                  divisions: 9,
                  onChanged: ctrl.setFontScale,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // 7. Notifications & 15. Animations
          ScienceCard(
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('7. ${l10n.t('notifications')}'),
                  value: s.notificationsEnabled,
                  onChanged: ctrl.setNotificationsEnabled,
                ),
                const Divider(),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('15. ${l10n.t('reduce_animations')}'),
                  value: s.reduceAnimations,
                  onChanged: ctrl.setReduceAnimations,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // 8–14. Account, Privacy, Downloads, Backup, Cache, About, Version
          ScienceCard(
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.manage_accounts_rounded),
                  title: Text('8. ${l10n.t('account_mgmt')}'),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AuthScreen()),
                  ),
                ),
                const Divider(),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('9. ${l10n.t('privacy')}'),
                  subtitle: Text(
                    l10n.isFa
                        ? 'نمایش نام در جدول امتیازات عمومی (ایمیل و شماره هرگز نمایش داده نمی‌شوند)'
                        : 'Show display name in public leaderboard (never email/phone)',
                  ),
                  value: ctrl.profile.isPublicLeaderboard,
                  onChanged: (v) =>
                      ctrl.updateProfileInfo(isPublicLeaderboard: v),
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.download_done_rounded),
                  title: Text('10. ${l10n.t('downloads')}'),
                  subtitle: Text('${ctrl.downloads.length} فایل آفلاین'),
                  onTap: () => _showDownloadsDialog(context, ctrl),
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.backup_rounded),
                  title: Text('11. ${l10n.t('backup')}'),
                  subtitle: Text(
                    l10n.isFa
                        ? 'خروجی JSON از یادداشت‌ها، آزمون‌ها و فلش‌کارت‌ها'
                        : 'Export JSON backup of notes, quizzes & flashcards',
                  ),
                  onTap: () {
                    final json = ctrl.storage.exportBackupJson(ctrl.profile.id);
                    Share.share(json, subject: 'OloomAmooz Backup');
                  },
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.cleaning_services_rounded),
                  title: Text('12. ${l10n.t('clear_cache')}'),
                  subtitle: Text(DownloadService.formatBytes(_cacheBytes)),
                  onTap: () async {
                    await ctrl.clearAppCache();
                    await _loadCacheSize();
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(l10n.isFa
                              ? 'حافظه موقت پاک شد.'
                              : 'Cache cleared.'),
                        ),
                      );
                    }
                  },
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.info_outline_rounded),
                  title: Text('13. ${l10n.t('about_us')}'),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AboutScreen()),
                  ),
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.verified_rounded),
                  title: Text('14. ${l10n.t('app_version')}'),
                  trailing: const Text(
                    '${AppConfig.appVersion} (${AppConfig.buildNumber})',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showDownloadsDialog(BuildContext context, AppController ctrl) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('مدیریت دانلودهای آفلاین'),
        content: SizedBox(
          width: double.maxFinite,
          child: ctrl.downloads.isEmpty
              ? const Text('هنوز فایلی دانلود نشده است.')
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: ctrl.downloads.length,
                  itemBuilder: (_, i) {
                    final d = ctrl.downloads[i];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(d.title),
                      subtitle: Text(DownloadService.formatBytes(d.sizeBytes)),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline_rounded),
                        onPressed: () {
                          ctrl.removeDownload(d);
                          Navigator.pop(ctx);
                        },
                      ),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('بستن'),
          ),
        ],
      ),
    );
  }
}
