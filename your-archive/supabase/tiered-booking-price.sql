-- Make saved booking totals use the tiered per-day rates (1–3 / 4–6 / 7+ days).
-- submit_reservation, admin_create_walkin, create_booking and admin_approve_extension all get
-- their price from calc_rental_price(camera, days), so only that function changes.
-- Needs camera-rates.sql (rental_total) to have been run first. Safe to run again.
-- Existing bookings keep the total they were saved with.

do $$
declare
  v_args text; v_ret text; v_p1 text; v_p2 text; v_n int;
begin
  select pg_get_function_arguments(p.oid), pg_get_function_result(p.oid),
         (p.proargnames)[1], (p.proargnames)[2], p.pronargs
    into v_args, v_ret, v_p1, v_p2, v_n
  from pg_proc p join pg_namespace n on n.oid = p.pronamespace
  where n.nspname = 'public' and p.proname = 'calc_rental_price';

  if v_args is null then raise exception 'calc_rental_price not found'; end if;
  if v_n <> 2 then raise exception 'calc_rental_price has % arguments (%), expected 2. Send this to Claude.', v_n, v_args; end if;

  -- same name, arguments and return type as before; new body
  execute format(
    'create or replace function public.calc_rental_price(%s) returns %s
       language sql stable set search_path = public
       as $body$ select public.rental_total(%I, (%I)::int) $body$',
    v_args, v_ret, v_p1, v_p2);

  raise notice 'calc_rental_price(%) now uses the tiered rates', v_args;
end $$;

-- Check: Kodak FZ55 (500 / 450 / 400). Expect 1500, 2250, 2800.
select public.calc_rental_price(id, 3) as "3 days",
       public.calc_rental_price(id, 5) as "5 days",
       public.calc_rental_price(id, 7) as "7 days"
from public.cameras where code = 'ARC-FZ55';
