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
| User A | [UUID] | [row ID] | [Yes/No] |
| User B | [UUID] | [row ID] | [Yes/No] |

## Test cases

Run every test through Supabase client/API using that account's user access token (not the SQL editor or service role). For denied reads, RLS may return an empty result rather than an authorization error.

| # | Acting account | Action | Expected result | Actual result / evidence | Pass? |
|---|---|---|---|---|---|
| 1 | User A | Select pantry items | Only User A's rows are returned | [Record result] | [ ] |
| 2 | User A | Select User B's known pantry row by ID | No row is returned | [Record result] | [ ] |
| 3 | User A | Insert a pantry row using User A's own user_id | Insert succeeds | [Record result] | [ ] |
| 4 | User A | Insert a pantry row with User B's user_id | Insert is rejected by RLS | [Record result] | [ ] |
| 5 | User A | Update User B's known pantry row | No row is changed / update is denied | [Record result] | [ ] |
| 6 | User A | Delete User B's known pantry row | No row is deleted / delete is denied | [Record result] | [ ] |
| 7 | User B | Select pantry items | Only User B's rows are returned | [Record result] | [ ] |
| 8 | Signed out | Read the ingredient catalog and public recipes | Public catalog/recipes are visible; private rows are not | [Record result] | [ ] |

## Evidence notes

- Test date/time: [Date and time]
- Supabase project/environment: [Project label; do not include secret URL if restricted]
- Client method or API request used: [Description]
- Screenshots, response snippets, or query IDs: [Add references]
- Issues found and follow-up fixes: [Document findings]

## Conclusion

[Summarize whether the policies prevented cross-user reads and writes. Record any unexpected behavior and retest after changes.]
