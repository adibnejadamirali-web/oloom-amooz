import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/app_config.dart';

class SupabaseService {
  SupabaseService._();

  static bool _initialized = false;
  static bool get isReady => _initialized;

  static Future<void> tryInit() async {
    if (!AppConfig.isSupabaseConfigured || _initialized) return;
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      anonKey: AppConfig.supabaseAnonKey,
    );
    _initialized = true;
  }

  static SupabaseClient? get client =>
      _initialized ? Supabase.instance.client : null;

  static User? get currentUser => client?.auth.currentUser;
}
