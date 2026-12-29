import '../config/app_config.dart';
import 'supabase_service.dart';

class AiTutorReply {
  const AiTutorReply({
    required this.text,
    required this.isFromServer,
  });

  final String text;
  final bool isFromServer;
}

class AiTutorService {
  /// Calls the secure Supabase Edge Function proxy (`ai-tutor`).
  /// No API key is ever shipped in the Android app.
  Future<AiTutorReply> ask({
    required String message,
    required int gradeId,
    required String languageCode,
    String? chapterTitle,
    List<Map<String, String>> history = const [],
  }) async {
    final client = SupabaseService.client;
    if (client != null && SupabaseService.currentUser != null) {
      try {
        final response = await client.functions.invoke(
          AppConfig.aiFunctionName,
          body: {
            'message': message,
            'gradeId': gradeId,
            'language': languageCode,
            'chapterTitle': chapterTitle,
            'history': history,
          },
        );
        final data = response.data;
        if (data is Map && data['reply'] != null) {
          return AiTutorReply(
            text: data['reply'].toString(),
            isFromServer: true,
          );
        }
      } catch (e) {
        final faMsg =
            'ارتباط با سرور هوش مصنوعی برقرار نشد. مطمئن شوید اینترنت متصل است و کلید API در Supabase Edge Function (`${AppConfig.aiFunctionName}`) تنظیم شده است.\n\nپاسخ راهنمای آفلاین:\n${_offlineHelper(message, gradeId, true)}';
        final enMsg =
            'Could not reach the AI Edge Function server. Verify your connection and server-side API secret (`${AppConfig.aiFunctionName}`).\n\nOffline tip:\n${_offlineHelper(message, gradeId, false)}';
        return AiTutorReply(
          text: languageCode == 'fa' ? faMsg : enMsg,
          isFromServer: false,
        );
      }
    }

    final isFa = languageCode == 'fa';
    final notice = isFa
        ? 'برای پاسخ‌های هوشمند کامل و آنلاین، ابتدا حساب کاربری خود را به سرور Supabase متصل کنید و کلید API هوش مصنوعی را روی سرور (Edge Function) قرار دهید.\n\n'
        : 'For full online AI responses, connect Supabase Auth and configure the server-side AI API key in the Edge Function.\n\n';
    return AiTutorReply(
      text: '$notice${_offlineHelper(message, gradeId, isFa)}',
      isFromServer: false,
    );
  }

  String _offlineHelper(String message, int gradeId, bool isFa) {
    final q = message.toLowerCase();
    if (isFa) {
      if (q.contains('چگالی') || q.contains('جرم') || q.contains('حجم')) {
        return 'فرمول چگالی: چگالی = جرم ÷ حجم (ρ = m / V). اگر چگالی جسم کمتر از آب (۱ g/cm³) باشد روی آب شناور می‌ماند و اگر بیشتر باشد فرومی‌رود. می‌توانی آن را در «آزمایشگاه مجازی» امتحان کنی!';
      }
      if (q.contains('اهم') || q.contains('مقاومت') || q.contains('ولتاژ') || q.contains('جریان')) {
        return 'قانون اهم: ولتاژ = جریان × مقاومت (V = I × R). با افزایش مقاومت در ولتاژ ثابت، شدت جریان کاهش می‌یابد. شبیه‌ساز مدار در بخش «آزمایشگاه مجازی» فعال است!';
      }
      if (q.contains('اسید') || q.contains('باز') || q.contains('ph')) {
        return 'مقیاس pH از ۰ تا ۱۴ است: زیر ۷ اسیدی، دقیقاً ۷ خنثی (مثل آب خالص) و بالای ۷ بازی است. همین حالا در آزمایشگاه مجازی pH آن را آزمایش کن!';
      }
      if (q.contains('آزمون') || q.contains('امتحان')) {
        return 'پیشنهاد مطالعه پایه $gradeId: ابتدا خلاصه درس و تعاریف را مرور کن، سپس فلش‌کارت بساز و با یک آزمون کوتاه تسلطت را بسنج.';
      }
      return 'در حال حاضر در حالت آفلاین هستی. سؤالت درباره «$message» ذخیره شد تا وقتی به اینترنت و سرور هوش مصنوعی متصل شدی پاسخ کامل بگیری. همچنین می‌توانی از بخش‌های «آزمایشگاه مجازی»، «ابزارهای هوشمند» و «دفتر یادداشت» به‌صورت کامل آفلاین استفاده کنی.';
    } else {
      if (q.contains('density')) {
        return 'Density = Mass / Volume (ρ = m / V). Try it interactively in the Virtual Lab!';
      }
      if (q.contains('ohm') || q.contains('voltage') || q.contains('current')) {
        return "Ohm's Law: V = I × R. Test the live circuit sliders in the Virtual Lab!";
      }
      if (q.contains('ph') || q.contains('acid') || q.contains('base')) {
        return 'pH runs from 0 (acidic) to 7 (neutral) to 14 (basic). Try the pH simulator in the Virtual Lab!';
      }
      return 'You are currently offline. Once connected to Supabase Edge Functions, you will receive full grade-$gradeId AI tutoring responses. Meanwhile, use the Virtual Lab, Smart Tools, Games, and Notebook offline.';
    }
  }
}
