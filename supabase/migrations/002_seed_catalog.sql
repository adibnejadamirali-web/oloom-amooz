-- ============================================================================
-- OloomAmooz (علوم‌آموز) — Seed Catalog (Official Grades, Badges, Missions)
-- IMPORTANT: Zero fabricated official textbook chapters, fake PDF links, or
-- unofficial videos are seeded here. Upload licensed official content through
-- the separate Admin Panel.
-- ============================================================================

insert into public.grades (id, title_fa, title_en, description_fa, description_en, accent_hex, sort_order) values
  (1, 'کلاس اول',  'Grade 1', 'علوم تجربی پایه اول دبستان',  'Elementary Grade 1 Science', '#10B981', 1),
  (2, 'کلاس دوم',  'Grade 2', 'علوم تجربی پایه دوم دبستان',  'Elementary Grade 2 Science', '#06B6D4', 2),
  (3, 'کلاس سوم',  'Grade 3', 'علوم تجربی پایه سوم دبستان',  'Elementary Grade 3 Science', '#3B82F6', 3),
  (4, 'کلاس چهارم', 'Grade 4', 'علوم تجربی پایه چهارم دبستان', 'Elementary Grade 4 Science', '#6366F1', 4),
  (5, 'کلاس پنجم', 'Grade 5', 'علوم تجربی پایه پنجم دبستان', 'Elementary Grade 5 Science', '#8B5CF6', 5),
  (6, 'کلاس ششم',  'Grade 6', 'علوم تجربی پایه ششم دبستان',  'Elementary Grade 6 Science', '#EC4899', 6),
  (7, 'کلاس هفتم', 'Grade 7', 'علوم تجربی پایه هفتم متوسطه اول', 'Middle School Grade 7 Science', '#0EA5A4', 7),
  (8, 'کلاس هشتم', 'Grade 8', 'علوم تجربی پایه هشتم متوسطه اول', 'Middle School Grade 8 Science', '#F59E0B', 8),
  (9, 'کلاس نهم',  'Grade 9', 'علوم تجربی پایه نهم متوسطه اول',  'Middle School Grade 9 Science', '#EF4444', 9)
on conflict (id) do nothing;

insert into public.badges (id, title_fa, title_en, description_fa, icon_name, required_xp) values
  ('curious_spark', 'جرقه کنجکاوی', 'Curious Spark', 'کسب اولین امتیاز یادگیری در علوم‌آموز', 'auto_awesome', 10),
  ('note_keeper',   'یادداشت‌نویس منظم', 'Note Keeper', 'ثبت یادداشت‌های شخصی در دفترچه علوم', 'edit_note', 50),
  ('quiz_explorer', 'کاوشگر آزمون', 'Quiz Explorer', 'شرکت و تکمیل موفق آزمون‌های علمی', 'quiz', 120),
  ('lab_scientist', 'دانشمند آزمایشگاه', 'Lab Scientist', 'انجام آزمایش‌های مجازی و تعاملی', 'science', 200),
  ('game_master',   'استاد بازی‌های علمی', 'Game Master', 'کسب امتیاز بالا در بازی‌های آموزشی', 'sports_esports', 350),
  ('science_star',  'ستاره علوم‌آموز', 'Science Star', 'رسیدن به سطح پیشرفته و استمرار مطالعه', 'military_tech', 600)
on conflict (id) do nothing;

insert into public.daily_missions (id, title_fa, title_en, action_type, target_count, xp_reward) values
  ('read_note',       'یک یادداشت علمی بنویس', 'Write a science note', 'note_created', 1, 20),
  ('play_game',       'یک بازی علمی انجام بده', 'Play a science game', 'game_played', 1, 25),
  ('complete_lab',    'یک آزمایش در آزمایشگاه مجازی بساز', 'Run a virtual lab experiment', 'lab_used', 1, 25),
  ('review_flashcard','مرور یک دسته فلش‌کارت', 'Review a flashcard deck', 'flashcard_reviewed', 1, 15),
  ('take_quiz',       'یک آزمون تستی یا تشریحی بده', 'Complete a quiz', 'quiz_completed', 1, 40)
on conflict (id) do nothing;
