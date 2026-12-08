# Lab 6 RLS Test Report

> Fill in this report after running the checks. Do not use a Supabase service-role key for client tests; it bypasses Row Level Security.

## Test setup

1. In Supabase Authentication, create two test accounts, User A and User B.
2. Record each account's Auth user UUID. Ensure both have a `public.users` profile if your test requires one.
3. Run `architecture/schema.sql`, `architecture/seed.sql`, and `architecture/policies.sql` in that order. Replace sample UUIDs in the seed with actual Auth UUIDs before inserting profiles.
4. Sign in as each account from a client using its own anon key plus access token. Keep tokens private; do not paste them into this report.
5. Create one pantry row as each user. Record row IDs only, not credentials.

| Account | Auth user UUID | Owned pantry row ID | Setup complete? |
|---|---|---|---|
| User A | `3846bfc8-5e7e-4bd8-a1a6-9271e9688df4` | `52bac0ea-8f62-4b26-91ba-acaf57b9b050` | Yes |
| User B | `d61e877d-ae15-4221-9e4f-f599a2ea16cd` | `c6686cc1-f0d2-44e4-a5dd-f03ef6eb6132` | Yes |

## Test cases

Run every test through Supabase client/API using that account's user access token (not the SQL editor or service role). For denied reads, RLS may return an empty result rather than an authorization error.

| # | Acting account | Action | Expected result | Actual result / evidence | Pass? |
|---|---|---|---|---|---|
| 1 | User A | Select pantry items | Only User A's rows are returned | Returned `28fa88b4-c7dc-4917-8db9-32dfb3f2ba55`, `44fff450-e0a7-4996-8425-a6837e95cda7`, and setup row `52bac0ea-8f62-4b26-91ba-acaf57b9b050`; all belonged to User A. | Yes |
| 2 | User A | Select User B's known pantry row by ID | No row is returned | No row returned for User B's `c6686cc1-f0d2-44e4-a5dd-f03ef6eb6132`; no error. | Yes |
| 3 | User A | Insert a pantry row using User A's own user_id | Insert succeeds | Inserted row `67530992-c56f-4165-9c52-4f907a14158d`, owned by User A. | Yes |
| 4 | User A | Insert a pantry row with User B's user_id | Insert is rejected by RLS | Rejected with PostgreSQL `42501`: new row violates row-level security policy for `pantry_items`. | Yes |
| 5 | User A | Update User B's known pantry row | No row is changed / update is denied | Update returned 0 rows; User B's row `c6686cc1-f0d2-44e4-a5dd-f03ef6eb6132` remained unchanged. | Yes |
| 6 | User A | Delete User B's known pantry row | No row is deleted / delete is denied | Delete returned 0 rows; User B's row `c6686cc1-f0d2-44e4-a5dd-f03ef6eb6132` remained visible to User B. | Yes |
| 7 | User B | Select pantry items | Only User B's rows are returned | Returned `65c2ea6a-3679-4865-a440-e74e6c91ffa3` and setup row `c6686cc1-f0d2-44e4-a5dd-f03ef6eb6132`; both belonged to User B. | Yes |
| 8 | Signed out | Read the ingredient catalog and public recipes | Public catalog/recipes are visible; private rows are not | Read 8 catalog rows and 2 public recipes. Anonymous pantry read was denied with PostgreSQL `42501` (`permission denied for table pantry_items`); no private rows were returned. | Yes |

## Evidence notes

- Test date/time: 2026-12-08 02:35 UTC
- Supabase project/environment: Hosted Supabase project (project reference withheld)
- Client method or API request used: `supabase-js` password sign-in with the anon key; both supplied account UUIDs matched. Access tokens were held in memory only. No service-role key was used.
- Screenshots, response snippets, or query IDs: The setup and test row IDs are recorded in the table above.
- Issues found and follow-up fixes: The anonymous pantry read is denied at the table-privilege layer (`42501`), so no private rows were exposed. The public catalog and public recipes were readable. This confirms anonymous access is blocked, though that query did not exercise the RLS row filter itself.

## Conclusion

All eight expected access-control outcomes passed: authenticated users saw and modified only their own pantry rows, cross-user writes were rejected or returned no rows, and signed-out requests could read public data but not private pantry data. The signed-out pantry denial came from table privileges rather than row filtering.
