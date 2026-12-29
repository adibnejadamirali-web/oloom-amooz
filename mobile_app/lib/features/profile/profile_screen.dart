import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/state/app_controller.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/grade_picker_dialog.dart';
import '../about/about_screen.dart';
import '../auth/auth_screen.dart';
import '../gamification/gamification_screen.dart';
import '../library/notes_screen.dart';
import '../settings/settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _editName(BuildContext context, AppController ctrl) async {
    final l10n = AppLocalizations.of(context);
    final c = TextEditingController(text: ctrl.profile.fullName);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.isFa ? 'ویرایش نام' : 'Edit Name'),
        content: TextField(
          controller: c,
          decoration: InputDecoration(
            labelText: l10n.isFa ? 'نام و نام خانوادگی' : 'Full Name',
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.t('cancel'))),
          ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.t('save'))),
        ],
      ),
    );
    if (ok == true) {
      await ctrl.updateProfileInfo(fullName: c.text.trim());
    }
  }

  Future<void> _pickAvatar(AppController ctrl) async {
    final picker = ImagePicker();
    final img = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (img != null) {
      await ctrl.updateProfileInfo(avatarPath: img.path);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<AppController>();
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final name = ctrl.profile.fullName.isEmpty
        ? l10n.t('student_default')
        : ctrl.profile.fullName;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        children: [
          ScienceCard(
            child: Column(
              children: [
                GestureDetector(
                  onTap: () => _pickAvatar(ctrl),
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: scheme.primary.withValues(alpha: 0.14),
                        child: Icon(Icons.person_rounded,
                            size: 44, color: scheme.primary),
                      ),
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: scheme.primary,
                        child: const Icon(Icons.camera_alt_rounded,
                            size: 14, color: Colors.white),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  name,
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 4),
                Text(
                  '${l10n.gradeLabel(ctrl.profile.gradeId)} • ${l10n.t('level')} ${ctrl.profile.level} • ${ctrl.profile.xpTotal} XP',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => _editName(context, ctrl),
                      icon: const Icon(Icons.edit_rounded, size: 16),
                      label: Text(l10n.t('edit')),
                    ),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final g = await GradePickerDialog.show(
                          context,
                          initialGrade: ctrl.profile.gradeId,
                        );
                        if (g != null) await ctrl.changeGrade(g);
                      },
                      icon: const Icon(Icons.school_rounded, size: 16),
                      label: Text(l10n.t('change_grade')),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Quick Stats
          Row(
            children: [
              Expanded(
                child: ScienceCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      Text('${ctrl.notes.length}',
                          style: const TextStyle(
                              fontSize: 22, fontWeight: FontWeight.w900)),
                      Text(l10n.isFa ? 'یادداشت' : 'Notes',
                          style: Theme.of(context).textTheme.labelSmall),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ScienceCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      Text('${ctrl.quizAttempts.length}',
                          style: const TextStyle(
                              fontSize: 22, fontWeight: FontWeight.w900)),
                      Text(l10n.isFa ? 'آزمون' : 'Quizzes',
                          style: Theme.of(context).textTheme.labelSmall),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ScienceCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      Text('${ctrl.downloads.length}',
                          style: const TextStyle(
                              fontSize: 22, fontWeight: FontWeight.w900)),
                      Text(l10n.isFa ? 'دانلود' : 'Offline',
                          style: Theme.of(context).textTheme.labelSmall),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          _ProfileTile(
            icon: Icons.login_rounded,
            title: ctrl.profile.isGuest
                ? '${l10n.t('login')} / ${l10n.t('signup')}'
                : l10n.t('account_mgmt'),
            subtitle: ctrl.profile.email ?? ctrl.profile.phone,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AuthScreen()),
            ),
          ),
          _ProfileTile(
            icon: Icons.military_tech_rounded,
            title: l10n.t('gamification'),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const GamificationScreen()),
            ),
          ),
          _ProfileTile(
            icon: Icons.edit_note_rounded,
            title: l10n.t('notebook'),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const NotesScreen()),
            ),
          ),
          _ProfileTile(
            icon: Icons.settings_rounded,
            title: l10n.t('settings'),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
          _ProfileTile(
            icon: Icons.info_outline_rounded,
            title: l10n.t('about_us'),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AboutScreen()),
            ),
          ),
          if (!ctrl.profile.isGuest) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => ctrl.signOut(),
              icon: const Icon(Icons.logout_rounded),
              label: Text(l10n.t('logout')),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ScienceCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        onTap: onTap,
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(icon),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: subtitle != null ? Text(subtitle!) : null,
          trailing: const Icon(Icons.chevron_left_rounded),
        ),
      ),
    );
  }
}
