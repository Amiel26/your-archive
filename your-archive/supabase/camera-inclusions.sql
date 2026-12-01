-- "What's included" for each camera (battery, charger, memory card...).
-- Edited in admin → Camera Inventory → Edit camera; shown on the camera details page.
-- Run once in Supabase → SQL Editor. Safe to run again.

alter table public.cameras add column if not exists inclusions text[] not null default '{}';
