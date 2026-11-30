# AL-MARINA DATES billing: setup

Files: `index.html` (app), `sw.js` + `manifest.webmanifest` (offline and install), `supabase.js` (login and sync library), `config.js` (your keys), `supabase_setup.sql` (database).

1. In your Supabase Dashboard (`https://supabase.com/dashboard/project/zzabwcwylnfqhrklweia`):
   - Go to **SQL Editor** -> **New query**.
   - Copy all of [supabase_setup.sql](file:///c:/Users/admi/Downloads/al-marina-app1/al-marina-app/supabase_setup.sql) and paste it into the editor.
   - Click **Run**. This grants full permissions to `authenticated`, creates all tables/policies/triggers idempotently, and automatically configures `arorahardik2005@gmail.com` as the owner.
2. In **Authentication -> Users**:
   - Verify `arorahardik2005@gmail.com` is created.
   - Staff accounts can be added here with their own email and password.
3. In **Authentication -> Providers -> Email** (or Sign-in / Sign-up settings):
   - Turn OFF "Confirm email" if you want users to log in immediately without verifying email.
4. Run the app locally (e.g. via Live Server or `npx serve .`) or host on Cloudflare Pages / Vercel / Netlify.
5. Log in with `arorahardik2005@gmail.com` and password `123456`.

Test before handing over: log in on a phone, turn on airplane mode, make a bill, turn airplane mode off, wait a few seconds, and see it appear in the owner's Reports.

How it behaves
- Owner: New bill, Bills (everyone's), Reports, Setup (varieties, shop details), delete bills, CSV download.
- Staff: New bill and Bills (their own bills only).
- Bill numbers look like S01/K4/0007 (staff code, phone code, counter), so two phones can never clash, even offline.
- Other phones' bills show up within about 30 seconds, or when the app is opened again.
- Log out is blocked while bills are still waiting to sync, so nothing is lost.

## Existing project: run fix_permissions.sql once
If you already ran an older supabase_setup.sql, run `fix_permissions.sql` in the SQL Editor. It stops staff from being able to change their own role and limits database access to what the app needs. Safe to run again.

## If varieties do not show on staff phones
Log in as the owner, open Setup, and press "Send all varieties to cloud again". Then open the app on a staff phone and wait a few seconds.

## Version 3 (phone first): run add_photos.sql first
Run `add_photos.sql` once in the SQL Editor, then upload the folder. Owner: Setup, tap "Add photo" next to each variety (camera or gallery works).
