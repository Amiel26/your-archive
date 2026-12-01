-- Tiered per-day rates: 1–3 days (day_rate), 4–6 days (rate_4_6), 7+ days (rate_7_plus).
-- The rate for the rental length applies to every day: 5 days = 5 × rate_4_6.
-- Run once in Supabase → SQL Editor. Safe to run again.

alter table public.cameras add column if not exists rate_4_6    numeric(10,2);
alter table public.cameras add column if not exists rate_7_plus numeric(10,2);

-- Starting values for existing cameras: 90% and 80% of the daily rate, rounded to ₱10
-- (₱500 → ₱450 and ₱400). Edit them in admin → Camera Inventory afterwards.
update public.cameras set rate_4_6    = round(day_rate * 0.9 / 10) * 10 where rate_4_6 is null;
update public.cameras set rate_7_plus = round(day_rate * 0.8 / 10) * 10 where rate_7_plus is null;
-- keep the old weekly column meaningful for anything that still reads it
update public.cameras set week_rate = rate_7_plus * 7;

-- One place that knows the pricing rule, for the booking functions to use
create or replace function public.rental_total(p_camera uuid, p_days int)
returns numeric
language sql stable
set search_path = public
as $$
  select p_days * case
           when p_days >= 7 then coalesce(rate_7_plus, round(week_rate / 7), day_rate)
           when p_days >= 4 then coalesce(rate_4_6, day_rate)
           else day_rate
         end
  from public.cameras where id = p_camera
$$;
grant execute on function public.rental_total(uuid, int) to anon, authenticated;
