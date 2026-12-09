import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { createServer } from 'node:http';

let server;
let baseUrl;

beforeAll(async () => {
  process.env.SPOONACULAR_API_KEY = '';
  const { app } = await import('../server.mjs');
  server = createServer(app);
  await new Promise((resolve) => server.listen(0, resolve));
  const address = server.address();
  if (!address || typeof address === 'string') {
    throw new Error('Test server did not bind to a TCP port.');
  }
  baseUrl = `http://127.0.0.1:${address.port}`;
});

afterAll(async () => {
  if (server?.listening) {
    await new Promise((resolve, reject) => {
      server.close((error) => error ? reject(error) : resolve());
    });
  }
});

describe('Story: Check service availability', () => {
  it('AC: returns a healthy status from the health endpoint', async () => {
    const response = await fetch(`${baseUrl}/api/health`);

    expect(response.status).toBe(200);
    await expect(response.json()).resolves.toEqual({ ok: true });
  });
});

describe('Story: Request recipe ideas', () => {
  it('AC: rejects empty or invalid ingredient lists (edge case)', async () => {
    for (const ingredients of [[], ['rice', 2]]) {
      const response = await fetch(`${baseUrl}/api/recipe-ideas`, {
        method: 'POST',
        headers: { 'content-type': 'application/json' },
        body: JSON.stringify({ ingredients })
      });

      expect(response.status).toBe(400);
      await expect(response.json()).resolves.toHaveProperty(
        'error',
        'ingredients must be a non-empty array of names.'
      );
    }
  });

  it('AC: trims ingredient names, caps the list at 20, and provides fallback suggestions when unconfigured', async () => {
    const ingredients = Array.from({ length: 22 }, (_, index) => ` ingredient ${index} `);
    const response = await fetch(`${baseUrl}/api/recipe-ideas`, {
      method: 'POST',
      headers: { 'content-type': 'application/json' },
      body: JSON.stringify({ ingredients })
    });

    expect(response.status).toBe(200);
    await expect(response.json()).resolves.toMatchObject({
      source: 'fallback',
      reason: 'provider_not_configured',
      ingredients: Array.from({ length: 20 }, (_, index) => `ingredient ${index}`)
    });
  });
});
