-- Feed Me schema for Supabase PostgreSQL.
-- Run in the Supabase SQL editor or through your migration workflow.

create table if not exists public.users (
  id uuid primary key references auth.users (id) on delete cascade,
  display_name text not null check (char_length(trim(display_name)) between 1 and 80),
  created_at timestamptz not null default now()
);

create table if not exists public.ingredients (
  id uuid primary key default gen_random_uuid(),
  name text not null unique check (char_length(trim(name)) between 1 and 120),
  category text not null default 'other' check (category in ('produce', 'dairy', 'protein', 'grains', 'pantry', 'spices', 'other')),
  created_at timestamptz not null default now()
);

create table if not exists public.pantry_items (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  ingredient_id uuid not null references public.ingredients (id) on delete restrict,
  quantity numeric(10, 2) not null check (quantity > 0),
  unit text not null check (char_length(trim(unit)) between 1 and 40),
  expires_on date,
  created_at timestamptz not null default now(),
  unique (user_id, ingredient_id)
);

create table if not exists public.recipes (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users (id) on delete set null,
  title text not null check (char_length(trim(title)) between 1 and 160),
  instructions text not null check (char_length(trim(instructions)) > 0),
  prep_minutes integer not null default 0 check (prep_minutes >= 0),
  servings integer not null default 1 check (servings > 0),
  is_public boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.recipe_ingredients (
  recipe_id uuid not null references public.recipes (id) on delete cascade,
  ingredient_id uuid not null references public.ingredients (id) on delete restrict,
  quantity numeric(10, 2) not null check (quantity > 0),
  unit text not null check (char_length(trim(unit)) between 1 and 40),
  primary key (recipe_id, ingredient_id)
);

create table if not exists public.saved_meals (
  user_id uuid not null references auth.users (id) on delete cascade,
  recipe_id uuid not null references public.recipes (id) on delete cascade,
  saved_at timestamptz not null default now(),
  primary key (user_id, recipe_id)
);

create index if not exists pantry_items_user_id_idx on public.pantry_items (user_id);
create index if not exists pantry_items_ingredient_id_idx on public.pantry_items (ingredient_id);
create index if not exists recipes_user_public_idx on public.recipes (user_id, is_public);
create index if not exists recipe_ingredients_ingredient_id_idx on public.recipe_ingredients (ingredient_id);
create index if not exists saved_meals_recipe_id_idx on public.saved_meals (recipe_id);
