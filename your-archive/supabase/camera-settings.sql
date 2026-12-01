-- Camera settings lab + "Show on home page" for archive photos.
-- Run once in Supabase → SQL Editor. Safe to run again.

-- 1. Example photos for each camera setting (the slider on the Photography Archive page)
create table if not exists public.exposure_examples (
  id          uuid primary key default gen_random_uuid(),
  setting     text not null check (setting in ('exposure', 'iso', 'shutter', 'aperture')),
  label       text not null,            -- e.g. "ISO 100", "f/1.8", "Underexposed"
  note        text,                     -- what to notice in this photo
  image_path  text,                     -- file in the public site-media bucket (exposure/...)
  sort_order  int  not null default 0,  -- left to right on the slider
  created_at  timestamptz not null default now()
);

alter table public.exposure_examples enable row level security;

drop policy if exists "Anyone can view exposure examples" on public.exposure_examples;
create policy "Anyone can view exposure examples"
  on public.exposure_examples for select using (true);

drop policy if exists "Admins manage exposure examples" on public.exposure_examples;
create policy "Admins manage exposure examples"
  on public.exposure_examples for all
  using (public.is_admin()) with check (public.is_admin());

grant select on public.exposure_examples to anon, authenticated;
grant insert, update, delete on public.exposure_examples to authenticated;

-- Starter levels (only added if the table is empty). The admin uploads a photo for each.
insert into public.exposure_examples (setting, label, note, sort_order)
select * from (values
  ('exposure', 'Underexposed (−2 EV)', 'Too dark: shadows lose detail and turn black.', 0),
  ('exposure', 'Correct exposure',     'Balanced: detail in both the shadows and the highlights.', 1),
  ('exposure', 'Overexposed (+2 EV)',  'Too bright: highlights blow out to pure white.', 2),
  ('iso',      'ISO 100',              'Cleanest image, no visible grain. Needs good light.', 0),
  ('iso',      'ISO 1600',             'Brighter in low light, with a little grain.', 1),
  ('iso',      'ISO 6400',             'Very sensitive: lots of grain (noise) and less colour.', 2),
  ('shutter',  '1/1000 s',             'Fast shutter: motion is frozen sharp.', 0),
  ('shutter',  '1/60 s',               'Everyday speed: slight blur on fast movement.', 1),
  ('shutter',  '1/4 s',                'Slow shutter: moving things blur into streaks.', 2),
  ('aperture', 'f/1.8',                'Wide open: soft, blurry background (shallow depth of field).', 0),
  ('aperture', 'f/5.6',                'Middle: subject sharp, background a little soft.', 1),
  ('aperture', 'f/16',                 'Narrow: almost everything from front to back is sharp.', 2)
) as v(setting, label, note, sort_order)
where not exists (select 1 from public.exposure_examples);

-- 2. Let the admin choose which archive photos appear on the home page
alter table public.photos add column if not exists featured boolean not null default false;
