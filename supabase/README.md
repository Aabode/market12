# Supabase backend

This project uses **Supabase only** for PostgreSQL, Auth, private Storage, and
Realtime. It does not use Firebase, Firestore, Firebase Authentication, Firebase
Storage, or Firebase Cloud Messaging.

## Apply migrations

Apply the core migrations in filename order. Do not use `supabase db push`
while the provisional Realtime migration is present unless you intend to use
public Postgres Changes envelopes. **Migration `20270101000500` must not be
applied unchanged to a project that requires private Realtime channels**; private
channels need a separate Broadcast/Presence authorization design and live
verification.

Core migrations:

1. `20270101000000_create_afghanistan_locations.sql`
2. `20270101000100_create_marketplace_schema.sql`
3. `20270101000200_auth_rls_messaging.sql`
4. `20270101000300_private_storage.sql`
5. `20270101000400_search_realtime.sql`
6. `20270101000500_realtime_authorization.sql` (only after confirming the
   public-envelope Realtime model)
7. `20270101000600_security_privacy.sql`
8. `20270101000700_admin_moderation.sql`
9. `20270101000800_advertisement_location_categories.sql`

Migration `20270101000600` is the security/privacy hardening increment. It can
also be applied after the core migrations when the provisional Realtime
migration is not used. It adds checked report input, stronger moderation and
conversation protections, and the explicit self-service account-deletion RPC.

Migration `20270101000700` adds the database-backed administrator allowlist,
administrator RLS/RPCs, advertisement review and disabling, category and
location management, report review, and reported-account suspension. It also
supports reports targeting either one advertisement or one Auth account. There
is deliberately no administrator Flutter UI in this backend-only increment.

The migration runner must have the normal Supabase migration privileges for
`auth.users`, `storage.buckets`, `storage.objects`, and `supabase_realtime`.

## Client configuration

Set these non-secret Dart defines at build/run time:

```text
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your-publishable-or-anon-key
SUPABASE_REDIRECT_TO=your-app-scheme://reset-password
```

`SUPABASE_REDIRECT_TO` is optional for email confirmation/password recovery but
must be allowlisted in Supabase Auth when used. For an Android custom-scheme
callback, configure the matching intent filter in `AndroidManifest.xml`; no
redirect scheme is hardcoded by the app. Onboarding **Skip** and the final arrow
open the public catalog; approved advertisements are intentionally readable by
anonymous users. Profile, own-ad, favorite, messaging, notification, and remote
location operations require authentication. The onboarding and profile **Sign in**
actions open the Supabase-backed authentication screen. The app uses PKCE,
automatic token refresh, and `flutter_secure_storage` 11.x for the SDK-owned
session and PKCE values. Android uses the plugin's Keystore-backed RSA-OAEP and
AES-GCM defaults (API 24+), and Android backup is disabled so credentials are
not copied to a backup. Passwords are sent only to Supabase Auth and are never
manually stored. Do **not** put a `service_role`/secret key in Android, iOS, Dart
defines, source, or logs.

Enable email/password Auth and configure the recovery redirect URL in the
Supabase dashboard. The database trigger `handle_new_user` creates a profile;
`AuthService.ensureProfile` is an idempotent fallback for interrupted signups.

## Location compatibility and schema_first

The original location migration remains compatible with the location screen:
`provinces.id` is text, `cities.id` is bigint identity, and `name_fa` (Dari),
`name_ps` (Pashto), and `name_en` (English) are retained. Existing location rows
are not deleted or rewritten.

No city rows are seeded or synthesized. Administrators must import verified
city data and set `is_verified = true`. Migration `20270101000800` adds
advertisement province/city and condition fields, validates city/province
matches, indexes those filters, and seeds the initial localized category set.
New advertisements require an active province; cities remain optional until
verified city data has been maintained by an administrator.
The search response includes translated province/city names and the first
private image path; the Android client requests short-lived signed URLs through
Storage RLS rather than storing public image URLs.

## Security model

- RLS is enabled on every user-accessible marketplace table. Approved ads are
  public; owners manage their own ads; profiles/favorites/notifications are
  owner-only; conversations/messages are participant-only.
- Moderation fields and ownership are protected by PostgreSQL triggers. Admin
  status comes only from the database-backed `public.admin_users` allowlist;
  JWT `app_metadata`, user metadata, and Flutter state are not credentials.
  `public.is_admin()` is a Security Definer function with an empty `search_path`.
  The allowlist has RLS enabled and no client read/write policy; only trusted
  backend roles can assign or disable administrators. Trigger guards reject
  client roles without a JWT subject; only the Postgres backend roles
  (`postgres`, `supabase_admin`) and `service_role` may operate without one.
- Reports have no reporter SELECT policy. Only admins can read/moderate them.
  Each report targets exactly one approved advertisement or one different Auth
  account (`reported_user_id`); reporters cannot forge another reporter or report
  themselves. Account suspension requires an open/reviewed account report, so an
  arbitrary user UUID is not sufficient.
- `advertisement-images` and `profile-images` are private buckets with MIME and
  5 MB limits. Storage policies check strict owner/advertisement paths. Approved
  ad images can be read through signed URLs; profile images are owner-only.
- `ImageService` validates source signatures, compresses to bounded JPEG bytes,
  generates random safe paths, and manages upload/delete/signed URLs. Replacing
  a profile image removes the previous owned object after the new profile update
  succeeds; deletion requires an affected profile row before object removal.
  Private object uploads use `Cache-Control: private, no-store`; the services do
  not cache signed URLs. Server RLS/Storage policies remain authoritative.
- Messaging RPCs validate authentication and participation in PostgreSQL.
  Notification triggers are security definer and do not expose message bodies.
  Participants cannot rewrite or delete a shared conversation; message identity
  is immutable and only the recipient can change read state.
- Reports use a closed, non-null reason vocabulary (`spam`, `fraud`,
  `prohibited_item`, `inappropriate_content`, `other`), bounded details, and
  database checks that prevent owners from reporting their own ads or accounts.
  Reporters still have no SELECT policy; only admins can review reports.
- Only verified admins/backend roles can approve, reject, or disable ads. The
  `disabled` state is hidden from the anonymous/public catalog; owners can read
  their own rows but cannot change that state, and admins can review it.
  Disabled advertisements are not republished automatically when an account is
  reactivated. Internal moderation notes are
  cleared on approved rows because RLS is row-based and a public `SELECT *` must
  not disclose them. Owners retain status and notes on their own non-approved
  rows.
- Administrators can review pending ads and private image metadata, manage
  categories/provinces/cities, review reports, and suspend/reactivate reported
  accounts through checked RPCs. Suspension disables the account's ads and
  revokes available Auth sessions/tokens; it also sets `banned_until` when the
  deployed Auth schema exposes that column. These Auth effects require live
  Supabase verification.
- Profile input is bounded and profile identity/creation time is immutable.
  Anonymous users have no profile SELECT privilege.
- `delete_own_account('DELETE MY ACCOUNT')` is an authenticated, security-definer
  RPC. It checks `auth.uid()` in PostgreSQL, removes app-owned private Storage
  objects and profile/data rows, revokes Auth sessions/refresh tokens when those
  tables are present, then deletes the Auth user. The Flutter flow is
  **Profile → Settings → Delete account**; it requires the exact confirmation
  phrase and signs out locally after success. Local sign-out/deletion also
  removes the app-owned session and all PKCE verifier values from secure
  storage without deleting other app secrets. Deletion is immediate and
  irreversible. Operator logs/backups may have separate retention policies.
- The app provides a plain-language Privacy Policy at
  **Profile → Settings → Privacy Policy**. It does not claim offline messaging,
  offline publishing, or features that are not implemented.

## Administrator backend operations

No default administrator is created. After applying the migrations, assign the
first administrator only through a trusted Supabase SQL/dashboard operation (or
another trusted backend), using the Auth user's UUID:

```sql
insert into public.admin_users (user_id)
select id from auth.users where email = 'admin@example.com';
```

Do not expose an administrator-assignment RPC to clients and do not put a
`service_role` key in Flutter or any other client. To temporarily disable an
administrator, a trusted operator can set `disabled_at`, `disabled_by`, and
`disabled_reason` directly in `public.admin_users`; `is_admin()` then returns
false. Account suspension is separate and is performed by an administrator.

The authenticated admin API uses these security-definer RPCs; each derives the
actor from `auth.uid()` and checks `public.is_admin()` before writing:

- `moderate_advertisement(advertisement_id, status, moderation_note)` accepts
  `pending`, `approved`, `rejected`, or `disabled` (`archived` is mapped to
  `disabled` for compatibility). Non-approved moderation states clear the
  featured flag.
- `review_report(report_id, status)` accepts `open`, `reviewed`, `resolved`, or
  `dismissed` and records the admin as reviewer.
- `moderate_reported_account(user_id, action, reason)` accepts `suspend` or
  `reactivate`. Suspension requires an open/reviewed report whose
  `reported_user_id` is that account; reactivation requires a report or an
  existing suspension. Self-moderation and moderation of administrator accounts
  are rejected.

Administrators can query pending/disabled ads, profiles, reports, account
moderations, and private image metadata through the additional RLS policies.
Category, province, city, and user-location writes remain subject to the admin
RLS policies. There is no administrator UI in the Flutter app for this task.

## Search, pagination, caching, and Realtime

`search_advertisements` is retained for compatibility. The client uses
`search_advertisements_v2`, a security-invoker RPC with full-text
search/category/price/location/condition/date/status/owner filters, bounded
page size (maximum 50), newest/price sorting, and RLS enforcement. Indexes
cover the commonly filtered fields and the GIN full-text vector.

`PublicCategoryCache` caches only active public categories for five minutes.
Public search caching is limited to approved results, hashes raw search text in
keys, and strips signed image URLs and moderation notes before persistence.
The cache exposes only its `public_marketplace:search:v1:` namespace. No
sensitive or user-specific data is cached by the backend services.

`RealtimeService` creates screen-scoped **public Postgres Changes channels**
for message/conversation inserts and updates and the current user's notification
inserts/updates. It registers no Broadcast or Presence listeners and never calls
`track` or `send`. Leave **Allow public access** enabled for this configuration:
turning it off rejects non-private channel joins. Do not confuse that transport
setting with row security. Postgres Changes still applies the SELECT grants and
RLS policies on `public.messages`, `public.conversations`, and
`public.notifications` using the user's JWT; a public channel envelope does not
make those rows public.

Realtime Authorization policies on `realtime.messages` govern Broadcast and
Presence, not Postgres Changes. A private-channel join requires at least one
Broadcast/Presence read permission, so such policies cannot implement a
"Postgres Changes only" restriction. The migration removes the two obsolete
policies from the earlier design and does not alter Supabase-owned Realtime
schema objects. If private channels are required later, they need a separate
Broadcast/Presence authorization design and additional live testing.

The service deliberately does not subscribe to DELETE events because Postgres
Changes cannot apply RLS to deleted rows; screens should refetch after a delete.
Each screen must call `RealtimeSubscription.dispose()` from its own disposal
lifecycle. The SQL migrations add the three tables to `supabase_realtime` and
use default replica identity: INSERT/UPDATE carry the new row, while DELETE
old_records are limited to primary keys rather than complete private rows.

## Validation status

The eight SQL files pass PostgreSQL execution in an ephemeral PGlite PostgreSQL
harness with minimal Supabase schemas (including the provisional Realtime
migration). Smoke tests cover public/owner/admin RLS, forged JWT-admin denial,
database-backed role assignment, advertisement approval/rejection/disabling,
category/province/city management, advertisement and account reports, report
review, account suspension/reactivation, Auth session/token cleanup when those
tables exist, messaging and notification triggers, private Storage paths,
search, removal of obsolete Realtime join policies, shared-conversation mutation
restrictions, account-deletion cleanup, missing-JWT-subject trigger denial, and
default replica identities. PGlite simulates PostgreSQL, not Supabase Auth,
Storage, or Realtime WebSocket delivery. This is not a live Supabase or WebSocket
test; verify admin bootstrap, Auth ban/session revocation, Storage cascade
behavior, and the account-deletion RPC against the configured project before
release.

Flutter/Dart SDK and a running Supabase project are not available in this
workspace, so dependency resolution, analyzer, compilation, Flutter tests, and
live Auth/Storage/Realtime tests still need to be run in the development
environment. In particular, verify public Postgres Changes
channel joins, row-level filtering for each user, JWT refresh/revocation,
signed-URL cache behavior, and delete/refetch behavior against the configured
project.
