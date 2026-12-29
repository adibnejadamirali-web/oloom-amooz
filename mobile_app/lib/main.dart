import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app.dart';
import 'core/services/download_service.dart';
import 'core/services/local_storage_service.dart';
import 'core/services/supabase_service.dart';
import 'core/state/app_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Safely initialize Supabase if --dart-define keys were supplied.
  try {
    await SupabaseService.tryInit();
  } catch (_) {
    // Runs cleanly in offline-first local mode when unconfigured.
  }

  final prefs = await SharedPreferences.getInstance();
  final storage = LocalStorageService(prefs);
  final downloader = DownloadService();
  final controller = AppController(storage, downloader);
  await controller.initialize();

  runApp(
    ChangeNotifierProvider<AppController>.value(
      value: controller,
      child: const OloomAmoozApp(),
    ),
  );
}
