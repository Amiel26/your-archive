-- Customer reviews for the landing page ("Voices from the Set").
-- Edited in admin → Photo Archive → Reviews. Run once in Supabase → SQL Editor. Safe to run again.

create table if not exists public.testimonials (
  id            uuid primary key default gen_random_uuid(),
  quote         text not null,
  name          text not null,
  role          text,                              -- e.g. "Wedding photographer, Bulacan"
  rating        int  not null default 5 check (rating between 1 and 5),
  photo_path    text,                              -- optional, in the public site-media bucket (reviews/...)
  is_published  boolean not null default false,    -- hidden until the admin ticks "Show on the website"
  sort_order    int  not null default 0,
  created_at    timestamptz not null default now()
);

alter table public.testimonials enable row level security;

drop policy if exists "Anyone can view published reviews" on public.testimonials;
create policy "Anyone can view published reviews"
  on public.testimonials for select using (is_published or public.is_admin());

drop policy if exists "Admins manage reviews" on public.testimonials;
create policy "Admins manage reviews"
  on public.testimonials for all
  using (public.is_admin()) with check (public.is_admin());

grant select on public.testimonials to anon, authenticated;
grant insert, update, delete on public.testimonials to authenticated;
