# Talaan

**Live demo:** coming soon (the Android APK will be on GitHub Releases)

An equipment log for a school publication. Staff pick camera gear on their phone and show a QR code. The admin scans it, takes a photo of the handover, and later marks each item returned. It works offline and syncs when there's a connection.

Built with Flutter and Supabase.

<!-- Screenshots go here once they're taken on a phone: docs/screenshots/*.png -->

## What it does

- **Sign in with a BISU Google account only.** The server refuses any other email. New accounts wait until an admin approves them.
- **Borrowers** pick one or more items from a photo grid, type the event, and get a QR code that expires after 10 minutes.
- **Admins** scan the QR, check the items, take a photo of the borrower holding the gear, and save. That works with no internet; it uploads later.
- **Returns** are marked per item, with a condition (OK, damaged, missing parts) and an optional note. The borrow closes when the last item comes back.
- **On loan** shows what's out, what's late (over 24 hours), what's in, and what's in repair. **History** searches by item, borrower, event or date.
- **Equipment** and **People** tabs let admins add gear and approve or deactivate accounts.

## How it's built

| Part | What it uses |
|---|---|
| App | Flutter (Android), Riverpod |
| Offline copy | drift (SQLite) plus an outbox that uploads the photo first, then the rows |
| Server | Supabase: Postgres with Row Level Security, Auth (Google), Storage |
| QR | qr_flutter to show, mobile_scanner to read |

The SQL for the database is in [`supabase/migrations`](supabase/migrations), and [`supabase/checks.sql`](supabase/checks.sql) tests the security rules.

## Run it yourself

1. Install Flutter and plug in an Android phone with USB debugging on.
2. Copy `env.example.json` to `env.json` and put in your Supabase project URL and publishable key. `env.json` is git-ignored.
3. Run:

   ```
   flutter pub get
   flutter run --dart-define-from-file=env.json
   ```

4. Build the APK:

   ```
   flutter build apk --release --dart-define-from-file=env.json
   ```

Google sign-in needs an OAuth client in Google Cloud for the package `ph.edu.bisu.talaan` with your signing key's SHA-1, and a Web client ID set in Supabase Auth → Google.

## Keep-awake

Supabase free projects pause after a week without activity. [`.github/workflows/keep-awake.yml`](.github/workflows/keep-awake.yml) pings the database every 3 days. It needs the repo secrets `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY`.
