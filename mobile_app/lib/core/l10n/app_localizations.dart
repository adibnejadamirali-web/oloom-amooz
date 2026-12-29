import 'package:flutter/material.dart';

class AppLocalizations {
  AppLocalizations(this.locale);
  final Locale locale;

  bool get isFa => locale.languageCode == 'fa';

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        AppLocalizations(const Locale('fa'));
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  String t(String key) {
    final map = isFa ? _fa : _en;
    return map[key] ?? _fa[key] ?? key;
  }

  String gradeLabel(int gradeId) {
    if (isFa) {
      const names = [
        '',
        'کلاس اول',
        'کلاس دوم',
        'کلاس سوم',
        'کلاس چهارم',
        'کلاس پنجم',
        'کلاس ششم',
        'کلاس هفتم',
        'کلاس هشتم',
        'کلاس نهم',
      ];
      return (gradeId >= 1 && gradeId <= 9) ? names[gradeId] : 'کلاس هفتم';
    }
    return 'Grade $gradeId';
  }

  String shortGrade(int gradeId) {
    if (isFa) {
      const names = [
        '',
        'اول',
        'دوم',
        'سوم',
        'چهارم',
        'پنجم',
        'ششم',
        'هفتم',
        'هشتم',
        'نهم',
      ];
      return (gradeId >= 1 && gradeId <= 9) ? names[gradeId] : 'هفتم';
    }
    return 'G$gradeId';
  }

  static const Map<String, String> _fa = {
    'app_name': 'علوم‌آموز',
    'slogan': 'علوم را کشف کن، هوشمندانه یاد بگیر!',
    'grade_popup_title': 'سلام! کلاس چندمی؟',
    'grade_popup_subtitle': 'پایه تحصیلی خود را انتخاب کن تا محتوای علوم‌آموز متناسب با کلاست نمایش داده شود.',
    'confirm_grade': 'شروع یادگیری',
    'change_grade': 'تغییر پایه',
    'nav_home': 'خانه',
    'nav_library': 'کتابخانه',
    'nav_games': 'بازی‌ها',
    'nav_community': 'انجمن',
    'nav_profile': 'پروفایل',
    'hello': 'سلام',
    'student_default': 'دانش‌آموز عزیز',
    'continue_study': 'ادامه مطالعه',
    'my_science_book': 'کتاب علوم من',
    'chapters': 'فصل‌های آموزشی',
    'videos': 'فیلم‌های آموزشی',
    'booklets': 'جزوه‌های من',
    'quizzes': 'آزمون‌ها',
    'games': 'بازی‌های علمی',
    'virtual_lab': 'آزمایشگاه مجازی',
    'education_3d': 'آموزش سه‌بعدی',
    'smart_tools': 'ابزارهای هوشمند',
    'ai_assistant': 'دستیار هوش مصنوعی',
    'progress': 'پیشرفت تحصیلی',
    'daily_missions': 'مأموریت‌های روزانه',
    'recommended': 'محتوای پیشنهادی',
    'notebook': 'دفتر یادداشت شخصی',
    'flashcards': 'فلش‌کارت‌ها',
    'gamification': 'امتیازها و نشان‌ها',
    'search_hint': 'جست‌وجو در کتاب‌ها، فصل‌ها و محتوا...',
    'settings': 'تنظیمات',
    'about_us': 'درباره ما',
    'downloads': 'مدیریت دانلودها',
    'offline_mode': 'حالت آفلاین / محلی',
    'online_mode': 'متصل به سرور',
    'login': 'ورود',
    'signup': 'ثبت‌نام',
    'logout': 'خروج از حساب',
    'save': 'ذخیره',
    'cancel': 'انصراف',
    'delete': 'حذف',
    'edit': 'ویرایش',
    'retry': 'تلاش مجدد',
    'close': 'بستن',
    'send': 'ارسال',
    'create': 'ساختن',
    'language': 'زبان برنامه',
    'theme_light': 'تم روشن',
    'theme_dark': 'تم تاریک',
    'theme_system': 'هماهنگ با سیستم',
    'accent_color': 'رنگ‌بندی برنامه',
    'font_size': 'اندازه نوشته‌ها',
    'notifications': 'مدیریت اعلان‌ها',
    'account_mgmt': 'مدیریت حساب کاربری',
    'privacy': 'حریم خصوصی',
    'backup': 'پشتیبان‌گیری',
    'clear_cache': 'پاک‌کردن حافظه موقت',
    'app_version': 'نسخه برنامه',
    'animations': 'تنظیمات انیمیشن‌ها',
    'reduce_animations': 'کاهش یا غیرفعال‌سازی انیمیشن‌ها',
    'pending_admin_content': 'محتوای رسمی این بخش هنوز از طریق پنل مدیریت بارگذاری نشده است.',
    'pending_admin_hint': 'علوم‌آموز از فصل‌ها یا فایل‌های ساختگی استفاده نمی‌کند. پس از اتصال به پنل مدیریت و افزودن محتوای دارای مجوز، این بخش به‌صورت خودکار تکمیل می‌شود.',
    'moderation_notice': 'مطالب ارسالی پس از بررسی و تأیید مدیر در انجمن عمومی نمایش داده می‌شوند.',
    'report': 'گزارش',
    'like': 'پسندیدن',
    'share': 'اشتراک‌گذاری',
    'saved': 'ذخیره شد',
    'xp': 'امتیاز یادگیری',
    'level': 'سطح',
    'streak': 'روز پیاپی',
  };

  static const Map<String, String> _en = {
    'app_name': 'OloomAmooz',
    'slogan': 'Discover Science, Learn Smart!',
    'grade_popup_title': 'Hi! What grade are you in?',
    'grade_popup_subtitle': 'Pick your grade so OloomAmooz personalizes your science dashboard.',
    'confirm_grade': 'Start Learning',
    'change_grade': 'Change Grade',
    'nav_home': 'Home',
    'nav_library': 'Library',
    'nav_games': 'Games',
    'nav_community': 'Community',
    'nav_profile': 'Profile',
    'hello': 'Hello',
    'student_default': 'Student',
    'continue_study': 'Continue Studying',
    'my_science_book': 'My Science Book',
    'chapters': 'Chapters',
    'videos': 'Video Lessons',
    'booklets': 'My Booklets',
    'quizzes': 'Quizzes',
    'games': 'Science Games',
    'virtual_lab': 'Virtual Lab',
    'education_3d': '3D Education',
    'smart_tools': 'Smart Tools',
    'ai_assistant': 'AI Assistant',
    'progress': 'Learning Progress',
    'daily_missions': 'Daily Missions',
    'recommended': 'Recommended',
    'notebook': 'Personal Notebook',
    'flashcards': 'Flashcards',
    'gamification': 'Points & Badges',
    'search_hint': 'Search books, chapters, and content...',
    'settings': 'Settings',
    'about_us': 'About Us',
    'downloads': 'Downloads Manager',
    'offline_mode': 'Offline / Local Mode',
    'online_mode': 'Connected to Server',
    'login': 'Log In',
    'signup': 'Sign Up',
    'logout': 'Log Out',
    'save': 'Save',
    'cancel': 'Cancel',
    'delete': 'Delete',
    'edit': 'Edit',
    'retry': 'Retry',
    'close': 'Close',
    'send': 'Send',
    'create': 'Create',
    'language': 'Language',
    'theme_light': 'Light Theme',
    'theme_dark': 'Dark Theme',
    'theme_system': 'System Default',
    'accent_color': 'Accent Color',
    'font_size': 'Font Size',
    'notifications': 'Notifications',
    'account_mgmt': 'Account Management',
    'privacy': 'Privacy',
    'backup': 'Backup & Export',
    'clear_cache': 'Clear Cache',
    'app_version': 'App Version',
    'animations': 'Animation Settings',
    'reduce_animations': 'Reduce or disable animations',
    'pending_admin_content': 'Official content for this section has not been uploaded via the Admin Panel yet.',
    'pending_admin_hint': 'OloomAmooz never fabricates official textbook chapters or fake PDF links. Once licensed content is uploaded through the Admin Panel, it will appear here automatically.',
    'moderation_notice': 'Submitted posts appear publicly after moderator review and approval.',
    'report': 'Report',
    'like': 'Like',
    'share': 'Share',
    'saved': 'Saved',
    'xp': 'XP',
    'level': 'Level',
    'streak': 'Day Streak',
  };
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['fa', 'en'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async => AppLocalizations(locale);

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) =>
      false;
}
