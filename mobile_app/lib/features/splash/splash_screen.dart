import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/config/app_config.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/state/app_controller.dart';
import '../../core/widgets/atom_logo.dart';
import '../../core/widgets/grade_picker_dialog.dart';
import '../navigation/main_shell.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fade;

  @override
  void initState() {
    super.initState();
    _fade = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
    _boot();
  }

  Future<void> _boot() async {
    final ctrl = context.read<AppController>();
    final waitMs = ctrl.settings.reduceAnimations ? 400 : 1700;
    await Future<void>.delayed(Duration(milliseconds: waitMs));
    if (!mounted) return;

    if (!ctrl.storage.onboardingDone) {
      final selectedGrade = await GradePickerDialog.show(
        context,
        initialGrade: ctrl.profile.gradeId,
        isDismissible: false,
      );
      if (selectedGrade != null) {
        await ctrl.completeOnboardingWithGrade(selectedGrade);
      }
    }

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: Duration(
          milliseconds: ctrl.settings.reduceAnimations ? 0 : 420,
        ),
        pageBuilder: (_, __, ___) => const MainShell(),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<AppController>();
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [
              const Color(0xFF0B1120),
              scheme.primary.withValues(alpha: 0.85),
              const Color(0xFF0F172A),
            ],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fade,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),
                AtomLogo(
                  size: 136,
                  animate: !ctrl.settings.reduceAnimations,
                  primaryColor: const Color(0xFF2DD4BF),
                  secondaryColor: const Color(0xFF60A5FA),
                ),
                const SizedBox(height: 24),
                Text(
                  l10n.isFa ? AppConfig.appNameFa : AppConfig.appNameEn,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 38,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  l10n.t('slogan'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.86),
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.only(bottom: 28),
                  child: Column(
                    children: [
                      const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Color(0xFF2DD4BF),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        '${AppConfig.creatorNameFa} • ${AppConfig.appNameEn}',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.55),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
