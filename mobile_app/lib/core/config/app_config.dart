class AppConfig {
  AppConfig._();

  static const String appNameFa = 'علوم‌آموز';
  static const String appNameEn = 'OloomAmooz';
  static const String creatorNameFa = 'امیرعلی ادیب‌نژاد';
  static const String creatorRoleFa = 'طراح و ایده‌پرداز اپلیکیشن علوم‌آموز';
  static const String sloganFa = 'علوم را کشف کن، هوشمندانه یاد بگیر!';
  static const String sloganEn = 'Discover Science, Learn Smart!';
  static const String appVersion = '1.0.0';
  static const String buildNumber = '1';

  // Passed securely at build time via --dart-define. Never embed service-role or AI keys here.
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );
  static const String aiFunctionName = String.fromEnvironment(
    'AI_FUNCTION_NAME',
    defaultValue: 'ai-tutor',
  );
  static const String supportEmail = String.fromEnvironment(
    'SUPPORT_EMAIL',
    defaultValue: 'support@oloomamooz.ir',
  );

  static bool get isSupabaseConfigured =>
      supabaseUrl.startsWith('https://') && supabaseAnonKey.length > 20;
}
