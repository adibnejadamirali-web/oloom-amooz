import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'core/config/app_config.dart';
import 'core/l10n/app_localizations.dart';
import 'core/state/app_controller.dart';
import 'core/theme/app_theme.dart';
import 'features/splash/splash_screen.dart';

class OloomAmoozApp extends StatelessWidget {
  const OloomAmoozApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppController>(
      builder: (context, ctrl, _) {
        final isFa = ctrl.settings.languageCode == 'fa';
        final locale = Locale(isFa ? 'fa' : 'en');
        return MaterialApp(
          title: isFa ? AppConfig.appNameFa : AppConfig.appNameEn,
          debugShowCheckedModeBanner: false,
          locale: locale,
          supportedLocales: const [Locale('fa'), Locale('en')],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          themeMode: ctrl.settings.themeMode,
          theme: AppTheme.buildTheme(
            brightness: Brightness.light,
            accent: ctrl.settings.accent,
            isPersian: isFa,
          ),
          darkTheme: AppTheme.buildTheme(
            brightness: Brightness.dark,
            accent: ctrl.settings.accent,
            isPersian: isFa,
          ),
          builder: (context, child) {
            final media = MediaQuery.of(context);
            return MediaQuery(
              data: media.copyWith(
                textScaler: TextScaler.linear(ctrl.settings.fontScale),
              ),
              child: Directionality(
                textDirection: isFa ? TextDirection.rtl : TextDirection.ltr,
                child: child ?? const SizedBox.shrink(),
              ),
            );
          },
          home: const SplashScreen(),
        );
      },
    );
  }
}
