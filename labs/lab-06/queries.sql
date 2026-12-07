-- Run these against the seeded database. Paste a screenshot or copied result under each query.

-- 1. Which ingredients are in the shared catalog, grouped by category?
select category, count(*) as ingredient_count,
       string_agg(name, ', ' order by name) as ingredient_names
from public.ingredients
group by category
order by category;

/* Results for Query 1:
| category | ingredient_count | ingredient_names        |
| -------- | ---------------- | ----------------------- |
| dairy    | 1                | Parmesan                |
| grains   | 1                | Rice                    |
| pantry   | 1                | Olive oil               |
| produce  | 3                | Garlic, Spinach, Tomato |
| protein  | 2                | Chickpeas, Egg          |
*/

-- 2. How many ingredients does each public recipe use, and what is its preparation time?
select r.title, r.prep_minutes, count(ri.ingredient_id) as ingredient_count
from public.recipes r
join public.recipe_ingredients ri on ri.recipe_id = r.id
where r.is_public = true
group by r.id, r.title, r.prep_minutes
order by r.prep_minutes, r.title;

/* Results for Query 2:
| title                           | prep_minutes | ingredient_count |
| ------------------------------- | ------------ | ---------------- |
| Spinach and Tomato Egg Scramble | 15           | 5                |
| Garlic Chickpea Rice Bowl       | 25           | 5                |
*/

-- 3. What ingredient quantities are needed for each public recipe?
select r.title, i.name as ingredient, ri.quantity, ri.unit
from public.recipes r
join public.recipe_ingredients ri on ri.recipe_id = r.id
join public.ingredients i on i.id = ri.ingredient_id
where r.is_public = true
order by r.title, i.name;

/* Results for Query 3:
| title                           | ingredient | quantity | unit        |
| ------------------------------- | ---------- | -------- | ----------- |
| Garlic Chickpea Rice Bowl       | Chickpeas  | 1.00     | can         |
| Garlic Chickpea Rice Bowl       | Garlic     | 2.00     | cloves      |
| Garlic Chickpea Rice Bowl       | Olive oil  | 1.00     | tablespoon  |
| Garlic Chickpea Rice Bowl       | Rice       | 1.00     | cup         |
| Garlic Chickpea Rice Bowl       | Tomato     | 1.00     | each        |
| Spinach and Tomato Egg Scramble | Egg        | 4.00     | each        |
| Spinach and Tomato Egg Scramble | Olive oil  | 1.00     | tablespoon  |
| Spinach and Tomato Egg Scramble | Parmesan   | 2.00     | tablespoons |
| Spinach and Tomato Egg Scramble | Spinach    | 2.00     | cups        |
| Spinach and Tomato Egg Scramble | Tomato     | 1.00     | each        |
*/

-- 4. Which catalog ingredients appear most often across recipes?
select i.name, count(distinct ri.recipe_id) as recipe_count,
       sum(ri.quantity) as total_quantity_across_recipes
from public.ingredients i
join public.recipe_ingredients ri on ri.ingredient_id = i.id
join public.recipes r on r.id = ri.recipe_id
where r.is_public = true
group by i.id, i.name
order by recipe_count desc, i.name
limit 10;

/* Results for Query 4:
| name      | recipe_count | total_quantity_across_recipes |
| --------- | ------------ | ----------------------------- |
| Olive oil | 2            | 2.00                          |
| Tomato    | 2            | 2.00                          |
| Chickpeas | 1            | 1.00                          |
| Egg       | 1            | 4.00                          |
| Garlic    | 1            | 2.00                          |
| Parmesan  | 1            | 2.00                          |
| Rice      | 1            | 1.00                          |
| Spinach   | 1            | 2.00                          |
*/

-- 5. Which of the public recipes can use at least one of the viewer's pantry ingredients?
-- Set the UUID below to the authenticated test user's auth.users.id.
select r.title, count(distinct pi.ingredient_id) as matching_pantry_ingredients,
       count(distinct ri.ingredient_id) as total_recipe_ingredients
from public.recipes r
join public.recipe_ingredients ri on ri.recipe_id = r.id
join public.pantry_items pi on pi.ingredient_id = ri.ingredient_id
where r.is_public = true
  and pi.user_id = '11111111-1111-4111-8111-111111111111'::uuid
group by r.id, r.title
order by matching_pantry_ingredients desc, r.title;

/* Results for Query 5:
| title                           | matching_pantry_ingredients | total_recipe_ingredients |
| ------------------------------- | --------------------------- | ------------------------ |
| Spinach and Tomato Egg Scramble | 2                           | 2                        |
*/

-- 6. Which public recipes are saved most often?
select r.title, count(sm.user_id) as saves,
       round(avg(r.prep_minutes), 1) as prep_minutes
from public.recipes r
left join public.saved_meals sm on sm.recipe_id = r.id
where r.is_public = true
group by r.id, r.title
order by saves desc, r.title;

/* Results for Query 6:
| title                           | saves | prep_minutes |
| ------------------------------- | ----- | ------------ |
| Garlic Chickpea Rice Bowl       | 0     | 25.0         |
| Spinach and Tomato Egg Scramble | 0     | 15.0         |
*/
