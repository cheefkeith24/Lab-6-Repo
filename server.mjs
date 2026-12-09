import 'dotenv/config';
import express from 'express';
import { createClient } from '@supabase/supabase-js';
import { resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const app = express();
const port = Number(process.env.PORT || 3000);
app.use(express.json({ limit: '1mb' }));

const supabaseUrl = process.env.SUPABASE_URL;
const supabaseAnonKey = process.env.SUPABASE_ANON_KEY;

function getUserSupabase(accessToken) {
  return createClient(supabaseUrl, supabaseAnonKey, {
    auth: { autoRefreshToken: false, persistSession: false },
    global: { headers: { Authorization: `Bearer ${accessToken}` } }
  });
}

async function requireUser(req, res, next) {
  if (!supabaseUrl || !supabaseAnonKey) {
    return res.status(503).json({ error: 'Supabase is not configured on this server.' });
  }
  const match = req.get('authorization')?.match(/^Bearer\s+(.+)$/i);
  if (!match) return res.status(401).json({ error: 'A Supabase access token is required.' });

  const accessToken = match[1];
  const supabase = getUserSupabase(accessToken);
  const { data: { user }, error } = await supabase.auth.getUser(accessToken);
  if (error || !user) return res.status(401).json({ error: 'Invalid or expired access token.' });

  req.supabase = supabase;
  req.user = user;
  next();
}

app.get('/api/health', (_req, res) => res.json({ ok: true }));

// The caller's JWT is forwarded to Supabase so PostgreSQL RLS applies to this request.
app.get('/api/pantry', requireUser, async (req, res) => {
  const { data, error } = await req.supabase
    .from('pantry_items')
    .select('id, quantity, unit, expires_on, ingredients(id, name, category)')
    .order('created_at', { ascending: false });
  if (error) return res.status(500).json({ error: 'Could not load pantry items.' });
  return res.json({ items: data });
});

app.post('/api/pantry', requireUser, async (req, res) => {
  const { ingredient_id: ingredientId, quantity, unit, expires_on: expiresOn = null } = req.body ?? {};
  if (typeof ingredientId !== 'string' || !Number.isFinite(quantity) || quantity <= 0 ||
      typeof unit !== 'string' || !unit.trim()) {
    return res.status(400).json({ error: 'ingredient_id, positive quantity, and unit are required.' });
  }

  const { data, error } = await req.supabase
    .from('pantry_items')
    .insert({ user_id: req.user.id, ingredient_id: ingredientId, quantity, unit: unit.trim(), expires_on: expiresOn })
    .select('id, quantity, unit, expires_on, ingredient_id')
    .single();
  if (error) return res.status(400).json({ error: 'Could not save pantry item.' });
  return res.status(201).json({ item: data });
});

// Keep the third-party key on the server. Missing keys and upstream errors return usable fallback ideas.
app.post('/api/recipe-ideas', async (req, res) => {
  const rawIngredients = req.body?.ingredients;
  if (!Array.isArray(rawIngredients) || rawIngredients.length === 0 ||
      rawIngredients.some((item) => typeof item !== 'string' || !item.trim())) {
    return res.status(400).json({ error: 'ingredients must be a non-empty array of names.' });
  }
  const ingredients = rawIngredients.map((item) => item.trim()).slice(0, 20);
  const fallback = (reason) => ({
    source: 'fallback',
    reason,
    message: 'Recipe suggestions are temporarily unavailable. Try combining these ingredients in a simple sauté, soup, or grain bowl.',
    ingredients
  });

  const apiKey = process.env.SPOONACULAR_API_KEY;
  if (!apiKey) return res.status(200).json(fallback('provider_not_configured'));

  try {
    const url = new URL('https://api.spoonacular.com/recipes/findByIngredients');
    url.searchParams.set('ingredients', ingredients.join(','));
    url.searchParams.set('number', '5');
    url.searchParams.set('apiKey', apiKey);
    const response = await fetch(url, { signal: AbortSignal.timeout(8000) });
    if (!response.ok) {
      const reason = response.status === 429 ? 'provider_rate_limited' :
        response.status === 401 || response.status === 403 ? 'provider_auth_failed' : 'provider_unavailable';
      return res.status(200).json(fallback(reason));
    }
    const recipes = await response.json();
    return res.json({ source: 'spoonacular', recipes });
  } catch (error) {
    const reason = error?.name === 'TimeoutError' || error?.name === 'AbortError'
      ? 'provider_timeout'
      : 'provider_request_failed';
    return res.status(200).json(fallback(reason));
  }
});

app.use((err, _req, res, _next) => {
  console.error('Unhandled request error:', err?.message || 'unknown error');
  res.status(500).json({ error: 'Unexpected server error.' });
});

export { app };

if (process.argv[1] && fileURLToPath(import.meta.url) === resolve(process.argv[1])) {
  app.listen(port, () => console.log(`Feed Me API listening on port ${port}`));
}
