# راهنمای کامل پروژه «علوم‌آموز» (OloomAmooz)

**سازنده و ایده‌پرداز:** امیرعلی ادیب‌نژاد  
**شعار:** «علوم را کشف کن، هوشمندانه یاد بگیر!»  
**نسخه:** 1.0.0

---

## ۱. ساختار پروژه

```text
oloom_amooz/
├── mobile_app/        # اپلیکیشن اندروید Flutter و Dart (کاملاً فارسی و RTL + انگلیسی)
├── supabase/          # پایگاه داده PostgreSQL، قوانین امنیتی RLS، Storage و Edge Functions
├── admin_panel/       # پنل مدیریت وب مستقل و جدا از اپلیکیشن دانش‌آموزان
└── README_FA.md       # همین راهنما
```

---

## ۲. راه‌اندازی Backend (Supabase)

1. در [supabase.com](https://supabase.com) یک پروژه جدید بسازید.
2. فایل‌های SQL را به‌ترتیب داخل **SQL Editor** اجرا کنید:
   - `supabase/migrations/001_initial_schema.sql`
   - `supabase/migrations/002_seed_catalog.sql`
   - `supabase/migrations/003_storage_buckets.sql`
3. یک کاربر در بخش **Authentication → Users** بسازید و برای اعطای دسترسی مدیر ارشد، دستور زیر را در SQL Editor اجرا کنید:
   ```sql
   insert into public.admin_roles (user_id, role)
   values ('USER_UUID_HERE', 'super_admin');
   ```
4. استقرار Edge Functions امن (کلید API هوش مصنوعی فقط روی سرور می‌ماند و هرگز داخل APK قرار نمی‌گیرد):
   ```bash
   supabase functions deploy ai-tutor
   supabase functions deploy admin-actions
   supabase secrets set GEMINI_API_KEY=YOUR_KEY
   # یا OPENAI_API_KEY=YOUR_KEY
   ```

> **نکته مهم درباره منابع رسمی:** مطابق دستور شما، هیچ فصل ساختگی، PDF جعلی یا لینک غیررسمی داخل دیتابیس قرار نگرفته است. کتاب‌های PDF، فصل‌ها، ویدئوها، جزوه‌ها و مدل‌های سه‌بعدی دارای مجوز را از طریق **پنل مدیریت** بارگذاری کنید.

---

## ۳. اجرای پنل مدیریت مستقل (`admin_panel/`)

1. فایل `admin_panel/config.example.js` را با نام `config.js` کپی کرده و `SUPABASE_URL` و `SUPABASE_ANON_KEY` را وارد کنید (هرگز `SERVICE_ROLE_KEY` را در فرانت‌اند قرار ندهید).
2. فایل `admin_panel/index.html` را در مرورگر باز کنید یا روی یک هاست استاتیک HTTPS قرار دهید.
3. با ایمیل و رمز عبور کاربری که در جدول `admin_roles` ثبت شده وارد شوید.

---

## ۴. ساخت فایل APK اندروید (`mobile_app/`)

### روش الف: ساخت خودکار ابری با گوشی (بدون نیاز به کامپیوتر!)
فایل [build_apk.yml](.github/workflows/build_apk.yml) آماده شده است:
1. پوشه پروژه `oloom_amooz` را روی یک مخزن (Repository) در **GitHub** آپلود کن.
2. وارد تب **Actions** شو و روی **Build OloomAmooz Android APK → Run workflow** بزن (آدرس و کلید عمومی Supabase اختیاری است؛ اگر خالی بگذاری نسخه آفلاین ساخته می‌شود).
3. پس از پایان ساخت، فایل **`OloomAmooz-release-apk`** را مستقیم روی گوشی دانلود و نصب کن!

### روش ب: ساخت با اسکریپت یک‌کلیکی روی ویندوز
در PowerShell داخل پوشه `oloom_amooz`:
```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\setup_and_build_apk.ps1
```

### روش ج: دستورات دستی Flutter
> پیش‌نیاز: نصب Flutter SDK (نسخه 3.27+)، Android Studio / Android SDK و Java 17.

```bash
cd mobile_app
flutter pub get

# اجرای تستی با اتصال به Supabase
flutter run \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY

# ساخت فایل APK نهایی اندروید
flutter build apk --release \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
```

برای انتشار رسمی در کافه‌بازار / مایکت / گوگل‌پلی، فایل امضای انتشار (`key.properties` و keystore) را در `mobile_app/android/` پیکربندی کنید.

---

## ۵. شفافیت درباره محدودیت‌های محیطی و سرویس‌های خارجی

1. **عدم وجود Flutter/Android SDK روی این دستگاه:** در محیط فعلی، ابزارهای `flutter`، `dart`، `java` و `Android SDK` نصب نیستند؛ بنابراین کد پروژه به‌طور کامل تولید شده اما کامپایل نهایی APK، `flutter analyze` و اجرای روی امولاتور در این محیط انجام نشده است.
2. **سرویس‌های خارجی:**
   - احراز هویت آنلاین، همگام‌سازی ابری، انجمن عمومی و آپلود فایل نیازمند اتصال به پروژه **Supabase** هستند. (برنامه بدون اتصال به سرور هم در حالت **آفلاین / محلی** با ذخیره‌سازی ایزوله روی دستگاه کار می‌کند.)
   - پاسخ‌های کامل **دستیار هوش مصنوعی** نیازمند تنظیم `GEMINI_API_KEY` یا `OPENAI_API_KEY` در Supabase Edge Functions هستند.
   - فایل‌های کتاب درسی PDF، ویدئوهای آموزشی و مدل‌های سه‌بعدی `.glb` باید دارای مجوز باشند و از طریق پنل مدیریت بارگذاری شوند.
3. **بخش‌های کوتاه‌شده در متن درخواست:** در پیام ارسال‌شده، شماره‌های ۱۰ تا ۱۷ بین «دفتر یادداشت شخصی» و بخش «حساب کاربری» بریده شده بودند؛ بنابراین قابلیت‌های استاندارد و کامل مربوط به **آزمون‌ها، بازی‌های علمی (۳ بازی قابل اجرا)، آزمایشگاه مجازی (۳ شبیه‌ساز تعاملی)، آموزش سه‌بعدی، ابزارهای هوشمند (تبدیل واحد، جدول تناوبی، ماشین فرمول، کرنومتر)، دستیار هوش مصنوعی و احراز هویت/پروفایل** به‌صورت کامل پیاده‌سازی شدند.
