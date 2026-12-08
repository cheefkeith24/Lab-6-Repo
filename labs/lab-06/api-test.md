# Lab 6 External API Test Report

> Document actual results; do not claim a test passed until you have run it. The sample endpoint is `POST /api/recipe-ideas`, which calls Spoonacular from the server. The API key must remain in the server's environment.

## Configuration and safe test setup

1. Copy `.env.example` to `.env` and set `SUPABASE_URL`, `SUPABASE_ANON_KEY`, and `SPOONACULAR_API_KEY` locally. Never commit `.env` or paste a real key into this report.
2. Run `npm install` and `npm start`.
3. Send a request to `http://localhost:3000/api/recipe-ideas` with JSON such as `{"ingredients":["tomato","egg","spinach"]}`.
4. Record only the response status, response shape, duration, and a redacted snippet. Redact any credentials or personal data.

## Successful response (expected HTTP 200)

| Field | Result |
|---|---|
| Date/time | 2026-12-08 02:35 UTC |
| Environment | Local Express server (`/api/health` ready) |
| HTTP status | Not run |
| Duration | Not run |
| Response `source` | Not run |
| Number of recipes returned | Not run |
| Redacted response snippet or screenshot reference | A Spoonacular key was not provided, so a successful upstream response could not be tested. |
| Pass? | Not run |

## Error and fallback response

Test one recoverable failure at a time: unset the provider key, use a deliberately invalid key, or induce a rate limit/timeout only if permitted by the provider. Restore valid credentials after the test. The route should return HTTP 200 with `source: "fallback"` for provider errors and should not expose the key or upstream error body. Invalid request data should return HTTP 400.

| Scenario | Expected behavior | Actual HTTP status / `reason` | Evidence | Pass? |
|---|---|---|---|---|
| Missing provider key | Helpful fallback, `provider_not_configured` | HTTP 200 / `provider_not_configured` (9 ms) | Fallback response fields: `source`, `reason`, `message`, `ingredients`; `source` was `fallback`. | Yes |
| Invalid provider key (optional) | Helpful fallback, `provider_auth_failed` | HTTP 200 / `provider_auth_failed` (663 ms) | Used a deliberately invalid test value; response fields were `source`, `reason`, `message`, `ingredients`; `source` was `fallback`. | Yes |
| HTTP 429 (optional) | Helpful fallback, `provider_rate_limited` | Not run | Not tested | Not run |
| Timeout/network failure (optional) | Helpful fallback, `provider_timeout` or `provider_request_failed` | Not run | Not tested | Not run |
| Invalid request body | HTTP 400 with validation message | HTTP 400 (2 ms) | Empty `ingredients` array returned an `error` field. | Yes |

## Observations

- What happened when the provider was unavailable? The missing-key and invalid-key cases returned HTTP 200 fallback responses with the expected reasons.
- Did the server remain responsive, and were secrets absent from logs/responses? Both server instances passed the health readiness check and handled the test request. The captured response field names did not include a key or upstream error body; no credentials or access tokens were recorded.
- Follow-up changes: Supply a valid Spoonacular key locally and rerun the success case. The RLS report now records all eight access-control outcomes.
