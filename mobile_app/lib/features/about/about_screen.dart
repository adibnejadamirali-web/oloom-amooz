import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/config/app_config.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/widgets/atom_logo.dart';
import '../../core/widgets/glass_card.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.t('about_us'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ScienceCard(
            child: Column(
              children: [
                const AtomLogo(size: 86),
                const SizedBox(height: 12),
                Text(
                  '${AppConfig.appNameFa} (${AppConfig.appNameEn})',
                  style: theme.textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 6),
                Text(
                  AppConfig.sloganFa,
                  style: TextStyle(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 14),
                const Divider(),
                const SizedBox(height: 10),
                const Text(
                  'سازنده و ایده‌پرداز:',
                  style: TextStyle(fontSize: 13, color: Colors.grey),
                ),
                const SizedBox(height: 4),
                Text(
                  AppConfig.creatorNameFa,
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 2),
                const Text(
                  AppConfig.creatorRoleFa,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const ScienceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'معرفی و اهداف برنامه',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                ),
                SizedBox(height: 8),
                Text(
                  '«علوم‌آموز» یک پلتفرم جامع، هوشمند و مدرن برای آموزش درس علوم تجربی دانش‌آموزان پایه اول تا نهم است. هدف ما این است که تمام ابزارهای موردنیاز دانش‌آموز — از کتاب درسی و جزوه گرفته تا فیلم آموزشی، آزمون، بازی علمی، آزمایشگاه مجازی، آموزش سه‌بعدی، دفتر یادداشت، انجمن علمی و دستیار هوش مصنوعی — به‌صورت یکپارچه، امن و سریع در یک برنامه فارسی و راست‌چین در دسترس باشد.',
                  style: TextStyle(height: 1.8),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ScienceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'امکانات کلیدی',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                ),
                const SizedBox(height: 8),
                const Text(
                  '• کتابخانه اختصاصی پایه‌های اول تا نهم\n'
                  '• نمایشگر PDF با دانلود آفلاین، نشان‌گذاری و ذخیره صفحه\n'
                  '• پخش ویدئوی آموزشی با کنترل سرعت و ذخیره زمان مشاهده\n'
                  '• جزوه‌ها و دفتر یادداشت شخصی با جداسازی کامل حساب کاربران\n'
                  '• آزمون‌های تستی و تشریحی، فلش‌کارت و بازی‌های علمی\n'
                  '• آزمایشگاه مجازی تعاملی و نمایشگر مدل‌های سه‌بعدی\n'
                  '• دستیار هوش مصنوعی امن متصل به سرور\n'
                  '• انجمن علمی دانش‌آموزان با نظارت و تأیید مدیر\n'
                  '• سیستم امتیاز، نشان‌های افتخار و مأموریت‌های روزانه',
                  style: TextStyle(height: 1.85),
                ),
                const Divider(height: 24),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.email_outlined),
                  title: const Text('راه ارتباط با سازنده'),
                  subtitle: const Text(AppConfig.supportEmail),
                  onTap: () => launchUrl(
                    Uri(scheme: 'mailto', path: AppConfig.supportEmail),
                  ),
                ),
                const ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.verified_outlined),
                  title: Text('نسخه برنامه'),
                  trailing: Text(
                    'v${AppConfig.appVersion} (${AppConfig.buildNumber})',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const ScienceCard(
            child: Text(
              '© ۱۴۰۵ علوم‌آموز (OloomAmooz) — تمامی حقوق طراحی، ایده و ساختار اپلیکیشن متعلق به امیرعلی ادیب‌نژاد است. فایل‌های کتاب‌های درسی و منابع رسمی باید صرفاً از مراجع قانونی و دارای مجوز بارگذاری شوند.',
              textAlign: TextAlign.center,
              style: TextStyle(height: 1.7, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
