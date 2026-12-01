-- Adds a Brand to each camera (shown as a filter on the Cameras page and editable in admin → Camera Inventory).
-- Run once in Supabase → SQL Editor. Safe to run again.

alter table public.cameras add column if not exists brand text;

-- Fill in brands for the cameras you already have (only where it is still empty)
update public.cameras set brand = case
    when name ilike 'EOS%' or name ilike 'Canon%' then 'Canon'
    when name ilike 'Kodak%'    then 'Kodak'
    when name ilike 'DJI%'      then 'DJI'
    when name ilike 'Fuji%'     then 'Fujifilm'
    when name ilike 'Sony%'     then 'Sony'
    when name ilike 'Nikon%'    then 'Nikon'
    when name ilike 'GoPro%'    then 'GoPro'
    else split_part(name, ' ', 1)
  end
where brand is null or brand = '';
