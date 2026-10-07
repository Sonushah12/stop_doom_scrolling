# Optional cloud integration

The app runs entirely offline. Nothing here is deployed or called by the app.

`supabase/migrations/001_squads.sql` prepares an aggregate-only schema with member-scoped RLS, owner-issued hashed invites, expiring invite tokens, bounded groups, indexed membership lookups and transaction-locked invite redemption. No package names, usage events or app tokens belong in this backend. The database has not been executed against a live Postgres instance in this Windows workspace.

Before enabling squads:
1. Create a development Supabase project and apply the migration.
2. Configure an explicit opt-in authentication flow (Apple for iOS, email/passkey as appropriate).
3. Add a feature-local squad repository. Inject the authenticated client; never place a service-role key in the app.
4. Upload only day, completed focus minutes, bypass count and health, keyed by `(squad_id,user_id,day)` for idempotent upserts.
5. Verify member/nonmember isolation, invite expiry/concurrent redemption, account deletion and owner deletion in a staging project with separate test identities.
6. Implement consent, disconnect, and deletion before offering sync. Local functionality must remain available when offline.

Scores are self-reported aggregates, suitable for friendly accountability rather than competitions with financial rewards. A server-verified event ledger would be needed for adversarial scoring. Apply rate limiting to authentication and invitation attempts before deployment. The bounded table rows are not a complete anti-abuse service.

## Purchases, later

No paywall, pretend purchase or fake entitlement is included in the private app. When store credentials are available, configure RevenueCat with store products, localized live pricing, restore purchases and server-verified entitlements. Verify webhook signatures and deduplicate event IDs. Do not trust a local boolean to grant paid access. Choose prices in the store console; the guide's prices are suggestions, not hardcoded offers.

## Complexity choices

- Native blocking: hash-set membership per window event plus a scan of enabled schedules.
- Usage: one chronological event pass, with day-boundary splitting.
- Streak: date hash set; one walk over consecutive completed days.
- Database access: composite keys and indexed membership filters; no per-member N+1 queries.
- No generic mediator/event-bus or one-line use-case classes are necessary here.
