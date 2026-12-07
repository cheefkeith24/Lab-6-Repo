-- Apply after schema.sql. Public catalog and public recipes can be read by anyone;
-- user-owned records are scoped to the authenticated JWT subject (auth.uid()).

alter table public.users enable row level security;
alter table public.ingredients enable row level security;
alter table public.pantry_items enable row level security;
alter table public.recipes enable row level security;
alter table public.recipe_ingredients enable row level security;
alter table public.saved_meals enable row level security;

-- Profiles: each authenticated user can access only their own profile.
drop policy if exists "Users can read own profile" on public.users;
create policy "Users can read own profile" on public.users for select to authenticated using (auth.uid() = id);
drop policy if exists "Users can create own profile" on public.users;
create policy "Users can create own profile" on public.users for insert to authenticated with check (auth.uid() = id);
drop policy if exists "Users can update own profile" on public.users;
create policy "Users can update own profile" on public.users for update to authenticated using (auth.uid() = id) with check (auth.uid() = id);
drop policy if exists "Users can delete own profile" on public.users;
create policy "Users can delete own profile" on public.users for delete to authenticated using (auth.uid() = id);

-- Shared ingredient catalog: readable publicly; only trusted database/admin workflows should write it.
drop policy if exists "Anyone can read ingredients" on public.ingredients;
create policy "Anyone can read ingredients" on public.ingredients for select to anon, authenticated using (true);

-- Pantry entries are private to their owner for every operation.
drop policy if exists "Users can read own pantry" on public.pantry_items;
create policy "Users can read own pantry" on public.pantry_items for select to authenticated using (auth.uid() = user_id);
drop policy if exists "Users can add to own pantry" on public.pantry_items;
create policy "Users can add to own pantry" on public.pantry_items for insert to authenticated with check (auth.uid() = user_id);
drop policy if exists "Users can update own pantry" on public.pantry_items;
create policy "Users can update own pantry" on public.pantry_items for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
drop policy if exists "Users can delete own pantry" on public.pantry_items;
create policy "Users can delete own pantry" on public.pantry_items for delete to authenticated using (auth.uid() = user_id);

-- Public recipes are readable by everyone; private recipes are visible only to their owner.
drop policy if exists "Read public or own recipes" on public.recipes;
create policy "Read public or own recipes" on public.recipes for select to anon, authenticated using (is_public = true or auth.uid() = user_id);
drop policy if exists "Users can create own recipes" on public.recipes;
create policy "Users can create own recipes" on public.recipes for insert to authenticated with check (auth.uid() = user_id);
drop policy if exists "Users can update own recipes" on public.recipes;
create policy "Users can update own recipes" on public.recipes for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
drop policy if exists "Users can delete own recipes" on public.recipes;
create policy "Users can delete own recipes" on public.recipes for delete to authenticated using (auth.uid() = user_id);

-- A recipe's ingredients inherit that recipe's visibility and write ownership.
drop policy if exists "Read ingredients for visible recipes" on public.recipe_ingredients;
create policy "Read ingredients for visible recipes" on public.recipe_ingredients for select to anon, authenticated
using (exists (select 1 from public.recipes r where r.id = recipe_id and (r.is_public = true or r.user_id = auth.uid())));
drop policy if exists "Owners add recipe ingredients" on public.recipe_ingredients;
create policy "Owners add recipe ingredients" on public.recipe_ingredients for insert to authenticated
with check (exists (select 1 from public.recipes r where r.id = recipe_id and r.user_id = auth.uid()));
drop policy if exists "Owners update recipe ingredients" on public.recipe_ingredients;
create policy "Owners update recipe ingredients" on public.recipe_ingredients for update to authenticated
using (exists (select 1 from public.recipes r where r.id = recipe_id and r.user_id = auth.uid()))
with check (exists (select 1 from public.recipes r where r.id = recipe_id and r.user_id = auth.uid()));
drop policy if exists "Owners delete recipe ingredients" on public.recipe_ingredients;
create policy "Owners delete recipe ingredients" on public.recipe_ingredients for delete to authenticated
using (exists (select 1 from public.recipes r where r.id = recipe_id and r.user_id = auth.uid()));

-- Saved meals are private to the user who saved them.
drop policy if exists "Users can read own saved meals" on public.saved_meals;
create policy "Users can read own saved meals" on public.saved_meals for select to authenticated using (auth.uid() = user_id);
drop policy if exists "Users can save own meals" on public.saved_meals;
create policy "Users can save own meals" on public.saved_meals for insert to authenticated with check (auth.uid() = user_id);
drop policy if exists "Users can remove own saved meals" on public.saved_meals;
create policy "Users can remove own saved meals" on public.saved_meals for delete to authenticated using (auth.uid() = user_id);
