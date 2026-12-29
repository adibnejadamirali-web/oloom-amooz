-- ============================================================================
-- OloomAmooz (علوم‌آموز) — Initial PostgreSQL Schema & Row Level Security
-- Creator & Concept: امیرعلی ادیب‌نژاد
-- Run this migration inside your Supabase project SQL editor or via CLI.
-- ============================================================================

create extension if not exists "pgcrypto";

-- ----------------------------------------------------------------------------
-- 1. Utility: updated_at trigger
-- ----------------------------------------------------------------------------
create or replace function public.handle_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- ----------------------------------------------------------------------------
-- 2. Admin Roles (RBAC — separate from student accounts)
-- ----------------------------------------------------------------------------
create table if not exists public.admin_roles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  role text not null check (role in ('super_admin', 'content_editor', 'moderator')),
  created_at timestamptz not null default now()
);

alter table public.admin_roles enable row level security;

create or replace function public.is_admin(uid uuid default auth.uid())
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.admin_roles where user_id = uid
  );
$$;

create or replace function public.has_admin_role(allowed_roles text[], uid uuid default auth.uid())
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.admin_roles
    where user_id = uid and role = any(allowed_roles)
  );
$$;

create policy "Admins can read own role"
  on public.admin_roles for select
  using (auth.uid() = user_id or public.has_admin_role(array['super_admin']));

create policy "Only super_admin manages admin_roles"
  on public.admin_roles for all
  using (public.has_admin_role(array['super_admin']))
  with check (public.has_admin_role(array['super_admin']));

-- ----------------------------------------------------------------------------
-- 3. Grades (1 to 9) & Educational Structure
-- ----------------------------------------------------------------------------
create table if not exists public.grades (
  id smallint primary key check (id between 1 and 9),
  title_fa text not null,
  title_en text not null,
  description_fa text default '',
  description_en text default '',
  accent_hex text not null default '#0EA5A4',
  is_active boolean not null default true,
  sort_order smallint not null default 1,
  updated_at timestamptz not null default now()
);

alter table public.grades enable row level security;
create policy "Grades readable by everyone" on public.grades for select using (true);
create policy "Admins manage grades" on public.grades for all
  using (public.has_admin_role(array['super_admin', 'content_editor']))
  with check (public.has_admin_role(array['super_admin', 'content_editor']));

create table if not exists public.science_books (
  id uuid primary key default gen_random_uuid(),
  grade_id smallint not null references public.grades(id) on delete cascade,
  title_fa text not null,
  title_en text default '',
  academic_year text default '',
  publisher_info text default '',
  license_note text default '',
  cover_url text,
  pdf_storage_path text,
  pdf_public_url text,
  page_count integer default 0,
  file_size_bytes bigint default 0,
  is_published boolean not null default false,
  version text not null default '1.0',
  updated_at timestamptz not null default now(),
  created_at timestamptz not null default now()
);

alter table public.science_books enable row level security;
create policy "Published books readable by all" on public.science_books for select
  using (is_published = true or public.is_admin());
create policy "Admins manage books" on public.science_books for all
  using (public.has_admin_role(array['super_admin', 'content_editor']))
  with check (public.has_admin_role(array['super_admin', 'content_editor']));

create trigger trg_books_updated_at before update on public.science_books
  for each row execute function public.handle_updated_at();

create table if not exists public.chapters (
  id uuid primary key default gen_random_uuid(),
  grade_id smallint not null references public.grades(id) on delete cascade,
  book_id uuid references public.science_books(id) on delete set null,
  chapter_number integer not null,
  title_fa text not null,
  title_en text default '',
  summary_fa text default '',
  lesson_body_md text default '',
  booklet_summary_md text default '',
  booklet_exam_tips_md text default '',
  booklet_definitions_json jsonb not null default '[]'::jsonb,
  booklet_questions_json jsonb not null default '[]'::jsonb,
  booklet_recap_md text default '',
  supplementary_md text default '',
  cover_url text,
  start_page integer,
  end_page integer,
  estimated_minutes integer default 30,
  has_3d_model boolean not null default false,
  has_virtual_lab boolean not null default false,
  is_published boolean not null default false,
  updated_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  unique (grade_id, chapter_number)
);

alter table public.chapters enable row level security;
create policy "Published chapters readable by all" on public.chapters for select
  using (is_published = true or public.is_admin());
create policy "Admins manage chapters" on public.chapters for all
  using (public.has_admin_role(array['super_admin', 'content_editor']))
  with check (public.has_admin_role(array['super_admin', 'content_editor']));

create trigger trg_chapters_updated_at before update on public.chapters
  for each row execute function public.handle_updated_at();

create table if not exists public.chapter_videos (
  id uuid primary key default gen_random_uuid(),
  chapter_id uuid not null references public.chapters(id) on delete cascade,
  grade_id smallint not null references public.grades(id) on delete cascade,
  title_fa text not null,
  description_fa text default '',
  instructor_name text default '',
  video_url text not null,
  thumbnail_url text,
  duration_seconds integer not null default 0,
  license_note text default '',
  is_published boolean not null default false,
  sort_order integer not null default 1,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.chapter_videos enable row level security;
create policy "Published videos readable by all" on public.chapter_videos for select
  using (is_published = true or public.is_admin());
create policy "Admins manage videos" on public.chapter_videos for all
  using (public.has_admin_role(array['super_admin', 'content_editor']))
  with check (public.has_admin_role(array['super_admin', 'content_editor']));

create table if not exists public.chapter_assets (
  id uuid primary key default gen_random_uuid(),
  chapter_id uuid not null references public.chapters(id) on delete cascade,
  asset_type text not null check (asset_type in ('image', 'diagram', 'pdf_extra', 'audio')),
  title_fa text not null,
  file_url text not null,
  caption_fa text default '',
  license_note text default '',
  sort_order integer not null default 1,
  created_at timestamptz not null default now()
);

alter table public.chapter_assets enable row level security;
create policy "Assets readable by all" on public.chapter_assets for select using (true);
create policy "Admins manage assets" on public.chapter_assets for all
  using (public.has_admin_role(array['super_admin', 'content_editor']))
  with check (public.has_admin_role(array['super_admin', 'content_editor']));

-- ----------------------------------------------------------------------------
-- 4. Interactive Resources: Games, 3D Models, Virtual Labs, Websites
-- ----------------------------------------------------------------------------
create table if not exists public.models_3d (
  id uuid primary key default gen_random_uuid(),
  grade_id smallint not null references public.grades(id) on delete cascade,
  chapter_id uuid references public.chapters(id) on delete set null,
  title_fa text not null,
  description_fa text default '',
  glb_url text not null,
  poster_url text,
  file_size_bytes bigint default 0,
  license_note text default '',
  is_published boolean not null default false,
  created_at timestamptz not null default now()
);

alter table public.models_3d enable row level security;
create policy "Published 3d models readable" on public.models_3d for select
  using (is_published = true or public.is_admin());
create policy "Admins manage 3d models" on public.models_3d for all
  using (public.has_admin_role(array['super_admin', 'content_editor']))
  with check (public.has_admin_role(array['super_admin', 'content_editor']));

create table if not exists public.virtual_labs (
  id uuid primary key default gen_random_uuid(),
  grade_id smallint not null references public.grades(id) on delete cascade,
  chapter_id uuid references public.chapters(id) on delete set null,
  lab_key text not null,
  title_fa text not null,
  objective_fa text default '',
  instructions_md text default '',
  config_json jsonb not null default '{}'::jsonb,
  is_published boolean not null default false,
  created_at timestamptz not null default now()
);

alter table public.virtual_labs enable row level security;
create policy "Published labs readable" on public.virtual_labs for select
  using (is_published = true or public.is_admin());
create policy "Admins manage labs" on public.virtual_labs for all
  using (public.has_admin_role(array['super_admin', 'content_editor']))
  with check (public.has_admin_role(array['super_admin', 'content_editor']));

create table if not exists public.games (
  id uuid primary key default gen_random_uuid(),
  grade_id smallint references public.grades(id) on delete set null,
  chapter_id uuid references public.chapters(id) on delete set null,
  game_key text not null,
  title_fa text not null,
  description_fa text default '',
  xp_reward integer not null default 25,
  config_json jsonb not null default '{}'::jsonb,
  is_published boolean not null default false,
  created_at timestamptz not null default now()
);

alter table public.games enable row level security;
create policy "Published games readable" on public.games for select
  using (is_published = true or public.is_admin());
create policy "Admins manage games" on public.games for all
  using (public.has_admin_role(array['super_admin', 'content_editor']))
  with check (public.has_admin_role(array['super_admin', 'content_editor']));

create table if not exists public.recommended_websites (
  id uuid primary key default gen_random_uuid(),
  grade_id smallint references public.grades(id) on delete set null,
  title_fa text not null,
  description_fa text default '',
  url text not null,
  category text default 'science',
  is_verified boolean not null default true,
  created_at timestamptz not null default now()
);

alter table public.recommended_websites enable row level security;
create policy "Websites readable by all" on public.recommended_websites for select using (true);
create policy "Admins manage websites" on public.recommended_websites for all
  using (public.has_admin_role(array['super_admin', 'content_editor']))
  with check (public.has_admin_role(array['super_admin', 'content_editor']));

-- ----------------------------------------------------------------------------
-- 5. Quizzes & Assessments
-- ----------------------------------------------------------------------------
create table if not exists public.quizzes (
  id uuid primary key default gen_random_uuid(),
  grade_id smallint not null references public.grades(id) on delete cascade,
  chapter_id uuid references public.chapters(id) on delete set null,
  title_fa text not null,
  quiz_type text not null check (quiz_type in ('mcq', 'descriptive', 'mixed')),
  time_limit_minutes integer default 15,
  xp_reward integer not null default 40,
  is_published boolean not null default false,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.quizzes enable row level security;
create policy "Published quizzes readable" on public.quizzes for select
  using (is_published = true or created_by = auth.uid() or public.is_admin());
create policy "Admins manage quizzes" on public.quizzes for all
  using (public.has_admin_role(array['super_admin', 'content_editor']))
  with check (public.has_admin_role(array['super_admin', 'content_editor']));

create table if not exists public.quiz_questions (
  id uuid primary key default gen_random_uuid(),
  quiz_id uuid not null references public.quizzes(id) on delete cascade,
  question_type text not null check (question_type in ('mcq', 'descriptive')),
  prompt_fa text not null,
  options_json jsonb not null default '[]'::jsonb,
  correct_index integer,
  model_answer_fa text default '',
  explanation_fa text default '',
  points integer not null default 1,
  sort_order integer not null default 1
);

alter table public.quiz_questions enable row level security;
create policy "Questions readable with quiz access" on public.quiz_questions for select
  using (
    exists (
      select 1 from public.quizzes q
      where q.id = quiz_id and (q.is_published = true or q.created_by = auth.uid() or public.is_admin())
    )
  );
create policy "Admins manage quiz questions" on public.quiz_questions for all
  using (public.has_admin_role(array['super_admin', 'content_editor']))
  with check (public.has_admin_role(array['super_admin', 'content_editor']));

-- ----------------------------------------------------------------------------
-- 6. User Profiles & Isolated Personal Data
-- ----------------------------------------------------------------------------
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  email text,
  phone text,
  grade_id smallint not null default 7 references public.grades(id),
  avatar_url text,
  xp_total integer not null default 0,
  level integer not null default 1,
  streak_days integer not null default 0,
  last_study_chapter_id uuid references public.chapters(id) on delete set null,
  last_active_at timestamptz not null default now(),
  preferred_language text not null default 'fa' check (preferred_language in ('fa', 'en')),
  is_public_leaderboard boolean not null default true,
  is_suspended boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.profiles enable row level security;
create policy "Users read own profile" on public.profiles for select
  using (auth.uid() = id or public.is_admin());
create policy "Users update own profile" on public.profiles for update
  using (auth.uid() = id)
  with check (auth.uid() = id);
create policy "Users insert own profile" on public.profiles for insert
  with check (auth.uid() = id);
create policy "Admins update profiles" on public.profiles for update
  using (public.has_admin_role(array['super_admin', 'moderator']));

create trigger trg_profiles_updated_at before update on public.profiles
  for each row execute function public.handle_updated_at();

-- Auto-create profile row on signup
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, full_name, email, phone, grade_id)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'full_name', ''),
    new.email,
    new.phone,
    coalesce((new.raw_user_meta_data->>'grade_id')::smallint, 7)
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Personal Notes (strictly isolated per user)
create table if not exists public.user_notes (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  grade_id smallint not null references public.grades(id),
  chapter_id uuid references public.chapters(id) on delete set null,
  chapter_label text default '',
  title text not null,
  body text not null default '',
  is_pinned boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.user_notes enable row level security;
create policy "Users manage only own notes" on public.user_notes for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create trigger trg_user_notes_updated_at before update on public.user_notes
  for each row execute function public.handle_updated_at();

-- PDF Bookmarks & Reading Position
create table if not exists public.pdf_progress (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  book_id uuid not null references public.science_books(id) on delete cascade,
  last_page integer not null default 1,
  bookmarked_pages integer[] not null default '{}',
  updated_at timestamptz not null default now(),
  unique (user_id, book_id)
);

alter table public.pdf_progress enable row level security;
create policy "Users manage own pdf progress" on public.pdf_progress for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- Video Progress & Favorites
create table if not exists public.video_progress (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  video_id uuid not null references public.chapter_videos(id) on delete cascade,
  position_seconds integer not null default 0,
  is_favorite boolean not null default false,
  completed boolean not null default false,
  updated_at timestamptz not null default now(),
  unique (user_id, video_id)
);

alter table public.video_progress enable row level security;
create policy "Users manage own video progress" on public.video_progress for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- Quiz Attempts
create table if not exists public.quiz_attempts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  quiz_id uuid references public.quizzes(id) on delete set null,
  grade_id smallint not null,
  score integer not null default 0,
  max_score integer not null default 1,
  answers_json jsonb not null default '{}'::jsonb,
  xp_earned integer not null default 0,
  completed_at timestamptz not null default now()
);

alter table public.quiz_attempts enable row level security;
create policy "Users manage own quiz attempts" on public.quiz_attempts for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);
create policy "Admins read quiz attempt stats" on public.quiz_attempts for select
  using (public.is_admin());

-- Saved Items (Booklets, Posts, etc.)
create table if not exists public.saved_items (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  item_type text not null check (item_type in ('booklet', 'chapter', 'video', 'post', 'flashcard_deck')),
  item_id text not null,
  title_snapshot text default '',
  created_at timestamptz not null default now(),
  unique (user_id, item_type, item_id)
);

alter table public.saved_items enable row level security;
create policy "Users manage own saved items" on public.saved_items for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- ----------------------------------------------------------------------------
-- 7. Community & Moderation
-- ----------------------------------------------------------------------------
create table if not exists public.community_posts (
  id uuid primary key default gen_random_uuid(),
  author_id uuid not null references auth.users(id) on delete cascade,
  author_name text not null,
  grade_id smallint not null references public.grades(id),
  post_type text not null check (post_type in ('note', 'quiz', 'flashcard', 'article')),
  title text not null,
  body text not null,
  payload_json jsonb not null default '{}'::jsonb,
  moderation_status text not null default 'pending' check (moderation_status in ('pending', 'approved', 'rejected')),
  moderator_note text default '',
  likes_count integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.community_posts enable row level security;
create policy "Approved posts visible to all; authors see own" on public.community_posts for select
  using (moderation_status = 'approved' or author_id = auth.uid() or public.is_admin());
create policy "Users submit own posts as pending" on public.community_posts for insert
  with check (auth.uid() = author_id and moderation_status = 'pending');
create policy "Authors delete own posts" on public.community_posts for delete
  using (auth.uid() = author_id or public.has_admin_role(array['super_admin', 'moderator']));
create policy "Moderators update post status" on public.community_posts for update
  using (public.has_admin_role(array['super_admin', 'moderator']))
  with check (public.has_admin_role(array['super_admin', 'moderator']));

create table if not exists public.community_likes (
  user_id uuid not null references auth.users(id) on delete cascade,
  post_id uuid not null references public.community_posts(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, post_id)
);

alter table public.community_likes enable row level security;
create policy "Users manage own likes" on public.community_likes for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create table if not exists public.community_reports (
  id uuid primary key default gen_random_uuid(),
  reporter_id uuid not null references auth.users(id) on delete cascade,
  post_id uuid not null references public.community_posts(id) on delete cascade,
  reason text not null,
  details text default '',
  status text not null default 'open' check (status in ('open', 'reviewed', 'dismissed', 'actioned')),
  created_at timestamptz not null default now()
);

alter table public.community_reports enable row level security;
create policy "Users create reports" on public.community_reports for insert
  with check (auth.uid() = reporter_id);
create policy "Moderators read and manage reports" on public.community_reports for all
  using (public.has_admin_role(array['super_admin', 'moderator']))
  with check (public.has_admin_role(array['super_admin', 'moderator']));

-- ----------------------------------------------------------------------------
-- 8. Gamification (XP, Badges, Missions, Safe Leaderboard View)
-- ----------------------------------------------------------------------------
create table if not exists public.xp_events (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  event_type text not null,
  xp_amount integer not null check (xp_amount between 1 and 500),
  source_ref text default '',
  created_at timestamptz not null default now()
);

alter table public.xp_events enable row level security;
create policy "Users read own xp events" on public.xp_events for select
  using (auth.uid() = user_id or public.is_admin());
create policy "Users insert bounded xp events" on public.xp_events for insert
  with check (auth.uid() = user_id and xp_amount <= 100);

create table if not exists public.badges (
  id text primary key,
  title_fa text not null,
  title_en text not null,
  description_fa text not null,
  icon_name text not null,
  required_xp integer not null default 0
);

alter table public.badges enable row level security;
create policy "Badges readable by all" on public.badges for select using (true);
create policy "Admins manage badges" on public.badges for all
  using (public.has_admin_role(array['super_admin']))
  with check (public.has_admin_role(array['super_admin']));

create table if not exists public.user_badges (
  user_id uuid not null references auth.users(id) on delete cascade,
  badge_id text not null references public.badges(id) on delete cascade,
  earned_at timestamptz not null default now(),
  primary key (user_id, badge_id)
);

alter table public.user_badges enable row level security;
create policy "Users manage own badges" on public.user_badges for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create table if not exists public.daily_missions (
  id text primary key,
  title_fa text not null,
  title_en text not null,
  action_type text not null,
  target_count integer not null default 1,
  xp_reward integer not null default 20,
  is_active boolean not null default true
);

alter table public.daily_missions enable row level security;
create policy "Missions readable by all" on public.daily_missions for select using (true);
create policy "Admins manage missions" on public.daily_missions for all
  using (public.has_admin_role(array['super_admin']))
  with check (public.has_admin_role(array['super_admin']));

-- Safe anonymized leaderboard view (never exposes email/phone)
create or replace view public.leaderboard_view as
select
  id as user_id,
  case when full_name = '' then 'دانش‌آموز علوم‌آموز' else full_name end as display_name,
  grade_id,
  xp_total,
  level,
  streak_days
from public.profiles
where is_public_leaderboard = true and is_suspended = false
order by xp_total desc
limit 100;

-- ----------------------------------------------------------------------------
-- 9. Notifications & Audit Logs
-- ----------------------------------------------------------------------------
create table if not exists public.notifications (
  id uuid primary key default gen_random_uuid(),
  target_grade_id smallint references public.grades(id) on delete set null,
  target_user_id uuid references auth.users(id) on delete cascade,
  title_fa text not null,
  body_fa text not null,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now()
);

alter table public.notifications enable row level security;
create policy "Users read relevant notifications" on public.notifications for select
  using (
    target_user_id = auth.uid()
    or target_user_id is null
    or public.is_admin()
  );
create policy "Admins send notifications" on public.notifications for insert
  with check (public.has_admin_role(array['super_admin', 'moderator', 'content_editor']));

create table if not exists public.audit_logs (
  id uuid primary key default gen_random_uuid(),
  actor_id uuid references auth.users(id) on delete set null,
  action text not null,
  entity_type text not null,
  entity_id text default '',
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

alter table public.audit_logs enable row level security;
create policy "Only super_admin reads audit logs" on public.audit_logs for select
  using (public.has_admin_role(array['super_admin']));
create policy "Admins insert audit logs" on public.audit_logs for insert
  with check (public.is_admin());
