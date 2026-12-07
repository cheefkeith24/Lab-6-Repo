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
| Date/time | [Enter] |
| Environment | [Local / deployed; do not list secrets] |
| HTTP status | [Enter actual status] |
| Duration | [Enter] |
| Response `source` | [Expected: `spoonacular`] |
| Number of recipes returned | [Enter] |
| Redacted response snippet or screenshot reference | [Paste evidence] |
| Pass? | [Yes / No] |

## Error and fallback response

Test one recoverable failure at a time: unset the provider key, use a deliberately invalid key, or induce a rate limit/timeout only if permitted by the provider. Restore valid credentials after the test. The route should return HTTP 200 with `source: "fallback"` for provider errors and should not expose the key or upstream error body. Invalid request data should return HTTP 400.

| Scenario | Expected behavior | Actual HTTP status / `reason` | Evidence | Pass? |
|---|---|---|---|---|
| Missing provider key | Helpful fallback, `provider_not_configured` | [Enter] | [Reference] | [ ] |
| Invalid provider key (optional) | Helpful fallback, `provider_auth_failed` | [Enter] | [Reference] | [ ] |
| HTTP 429 (optional) | Helpful fallback, `provider_rate_limited` | [Enter] | [Reference] | [ ] |
| Timeout/network failure (optional) | Helpful fallback, `provider_timeout` or `provider_request_failed` | [Enter] | [Reference] | [ ] |
| Invalid request body | HTTP 400 with validation message | [Enter] | [Reference] | [ ] |

## Observations

- What happened when the provider was unavailable? [Record]
- Did the server remain responsive, and were secrets absent from logs/responses? [Record]
- Follow-up changes: [Record]
