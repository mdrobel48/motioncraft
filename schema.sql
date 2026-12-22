-- MotionCraft AI — Supabase Database Schema
-- Run this SQL inside Supabase Dashboard > SQL Editor

-- Enable UUID generation
create extension if not exists "pgcrypto";

-- 1. User Profiles (synced automatically from auth.users)
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  full_name text,
  avatar_url text,
  default_language text default 'bn',
  default_resolution text default '1080p',
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

alter table public.profiles enable row level security;

create policy "Users can view own profile"
  on public.profiles for select
  using (auth.uid() = id);

create policy "Users can update own profile"
  on public.profiles for update
  using (auth.uid() = id);

-- Trigger to create profile on first Google/Email sign-in
create or replace function public.handle_new_user()
returns trigger as $$
begin
  insert into public.profiles (id, email, full_name, avatar_url)
  values (
    new.id,
    new.email,
    coalesce(new.raw_user_meta_data->>'full_name', split_part(new.email, '@', 1)),
    new.raw_user_meta_data->>'avatar_url'
  )
  on conflict (id) do nothing;
  return new;
end;
$$ language plpgsql security definer;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- 2. Video Projects
create table if not exists public.projects (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  title text not null,
  script_text text default '',
  audio_file_name text,
  aspect_ratio text not null default '9:16' check (aspect_ratio in ('9:16', '16:9', '1:1', '4:5')),
  template_id text not null default 'kinetic-pop',
  status text not null default 'draft' check (status in ('draft', 'ready', 'rendering', 'completed')),
  duration_seconds numeric(8,2) default 0,
  thumbnail_url text,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

alter table public.projects enable row level security;

create policy "Users can CRUD own projects"
  on public.projects for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- 3. Video Scenes (AI-generated breakdown per project)
create table if not exists public.scenes (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  scene_order integer not null default 1,
  headline text not null default '',
  caption text not null default '',
  visual_prompt text default '',
  animation_style text default 'fade-up',
  duration_seconds numeric(6,2) default 4.0,
  background_color text default '#111115',
  created_at timestamptz default now()
);

alter table public.scenes enable row level security;

create policy "Users can CRUD own scenes"
  on public.scenes for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- Helpful index
create index if not exists idx_projects_user_id on public.projects(user_id, created_at desc);
create index if not exists idx_scenes_project_id on public.scenes(project_id, scene_order asc);
