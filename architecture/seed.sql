-- Sample catalog and shared recipes. Safe to re-run.
-- Auth users cannot be inserted into auth.users with this seed script. First create two
-- test accounts in Supabase Auth, then replace these UUIDs below with their actual auth.users.id values.

insert into public.ingredients (id, name, category) values
  ('a0000000-0000-4000-8000-000000000001', 'Egg', 'protein'),
  ('a0000000-0000-4000-8000-000000000002', 'Spinach', 'produce'),
  ('a0000000-0000-4000-8000-000000000003', 'Tomato', 'produce'),
  ('a0000000-0000-4000-8000-000000000004', 'Rice', 'grains'),
  ('a0000000-0000-4000-8000-000000000005', 'Chickpeas', 'protein'),
  ('a0000000-0000-4000-8000-000000000006', 'Olive oil', 'pantry'),
  ('a0000000-0000-4000-8000-000000000007', 'Garlic', 'produce'),
  ('a0000000-0000-4000-8000-000000000008', 'Parmesan', 'dairy')
on conflict (id) do nothing;

-- These sample profiles are inserted only when the matching Auth accounts already exist.
insert into public.users (id, display_name)
select sample.id, sample.display_name
from (values
  ('11111111-1111-4111-8111-111111111111'::uuid, 'User A'),
  ('22222222-2222-4222-8222-222222222222'::uuid, 'User B')
) as sample(id, display_name)
join auth.users as auth_user on auth_user.id = sample.id
on conflict (id) do update set display_name = excluded.display_name;

insert into public.recipes (id, user_id, title, instructions, prep_minutes, servings, is_public) values
  ('b0000000-0000-4000-8000-000000000001', null, 'Spinach and Tomato Egg Scramble', 'Whisk the eggs. Warm olive oil in a pan, cook the tomato and spinach until softened, add eggs, and stir until set. Finish with Parmesan.', 15, 2, true),
  ('b0000000-0000-4000-8000-000000000002', null, 'Garlic Chickpea Rice Bowl', 'Cook rice. Warm chickpeas with olive oil and garlic, then serve over rice with chopped tomato.', 25, 2, true)
on conflict (id) do nothing;

insert into public.recipe_ingredients (recipe_id, ingredient_id, quantity, unit) values
  ('b0000000-0000-4000-8000-000000000001', 'a0000000-0000-4000-8000-000000000001', 4, 'each'),
  ('b0000000-0000-4000-8000-000000000001', 'a0000000-0000-4000-8000-000000000002', 2, 'cups'),
  ('b0000000-0000-4000-8000-000000000001', 'a0000000-0000-4000-8000-000000000003', 1, 'each'),
  ('b0000000-0000-4000-8000-000000000001', 'a0000000-0000-4000-8000-000000000006', 1, 'tablespoon'),
  ('b0000000-0000-4000-8000-000000000001', 'a0000000-0000-4000-8000-000000000008', 2, 'tablespoons'),
  ('b0000000-0000-4000-8000-000000000002', 'a0000000-0000-4000-8000-000000000004', 1, 'cup'),
  ('b0000000-0000-4000-8000-000000000002', 'a0000000-0000-4000-8000-000000000005', 1, 'can'),
  ('b0000000-0000-4000-8000-000000000002', 'a0000000-0000-4000-8000-000000000006', 1, 'tablespoon'),
  ('b0000000-0000-4000-8000-000000000002', 'a0000000-0000-4000-8000-000000000007', 2, 'cloves'),
  ('b0000000-0000-4000-8000-000000000002', 'a0000000-0000-4000-8000-000000000003', 1, 'each')
on conflict (recipe_id, ingredient_id) do nothing;

-- Optional private sample data: after adding the two matching Auth users above, uncomment
-- and run this section (change the dates to dates meaningful for your testing).
-- insert into public.pantry_items (user_id, ingredient_id, quantity, unit, expires_on) values
-- ('11111111-1111-4111-8111-111111111111', 'a0000000-0000-4000-8000-000000000001', 6, 'each', current_date + 14),
-- ('11111111-1111-4111-8111-111111111111', 'a0000000-0000-4000-8000-000000000002', 1, 'bag', current_date + 4),
-- ('22222222-2222-4222-8222-222222222222', 'a0000000-0000-4000-8000-000000000005', 2, 'cans', null)
-- on conflict (user_id, ingredient_id) do nothing;
