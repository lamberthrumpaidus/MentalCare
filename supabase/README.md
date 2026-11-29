# MentalCare — Shared Backend

Draft migration for a new Supabase project. Not deployed and not runtime tested. The current local Flutter/Netlify deployment is deliberately unchanged.

## Activation
1. Create a Supabase project; review and apply the SQL migration in `supabase/migrations/`.
2. Enable email confirmation, configure the site URL, allowed redirect URLs and a suitable SMTP provider. Provision exactly one administrator privately in Supabase Auth, then insert its verified user UUID into the singleton `public.mentalcare_admin` table using the SQL editor. Never commit the password, service-role key or SMTP credentials. Reserve the administrator email before opening sign-up.
3. Integrate `supabase_flutter` into `app/`: authenticate against Supabase Auth, use UUIDs for identity, and obtain the role from `mc_is_admin()`. Do not grant roles based on user metadata or email alone. Replace local CRUD calls with the matching protected queries/RPCs. Upload receipts into the private bucket and use short-lived signed URLs. Set the project URL and publishable key via build configuration for both Android and Web.
4. Retain the existing report-based screens. Use authenticated data refresh when pages open and secure realtime subscriptions as appropriate. Do not automatically upload old local health records.
5. Verify two different accounts cannot read each other's journal/mood, admin cannot read journals, the user cannot approve payments, and a private receipt is not publicly accessible. Test email confirmation, sign-in, web-to-phone synchronization, logout, account recovery, data deletion, and reservation contention. The draft stores schedule labels as text; replace with canonical slots before accepting real bookings. Add community moderation before public use.

This draft does not establish a production service. A public academic demo should use fictional data; server authentication, privacy review, and security testing are required before collecting real mental-health information.
