# Talaan (equipment log)

**Status:** In progress (started 2026-11-22)

An Android app for the school publication's campus-owned equipment. Borrowers pick gear and show a QR; the admin scans it, photographs the handover, and marks returns per item. Works offline and syncs to Supabase.

- Spec: `docs/superpowers/specs/2026-11-22-equipment-log-design.md`
- Plan: `docs/superpowers/plans/2026-11-22-talaan.md`
- Screen mockups: https://claude.ai/artifact/L3iP9e7qRYbzj3XP7DdaFY
- Stack: Flutter (`D:\flutter`), Riverpod, drift, Supabase, Google sign-in (BISU only)
- Test on a physical phone, not the emulator.
- Supabase project: `talaan`, ref `ybimbkltexcoyomowkqw` (ap-southeast-1), in the second Supabase account ("Dewdew Org"). The Supabase MCP connector is logged in to the first account, so manage this one in the dashboard. The old `talaan` project (`ykcnynhfkjkwnvfsaipq`, first account) is paused and unused. Google provider is enabled with the Web client ID only (no secret needed for native ID-token sign-in); email provider is off.
- Google Cloud project: `talaan-515510`. OAuth consent screen is External, still in **Testing** (publishing needs a privacy policy URL; do it in Task 11). Until then, add each sign-in email as a test user (max 100).
- Web OAuth client (used by Supabase and as `serverClientId` in the app): `5639497006-3mndnmq18hugh2mtto1iq5aco8krkiae.apps.googleusercontent.com`. Its secret lives only in Dewdew's downloaded JSON and the Supabase dashboard; never commit it.
- Android OAuth client: package `ph.edu.bisu.talaan`, debug SHA-1 `04:BF:D0:E8:E5:38:C5:08:ED:43:52:2E:BD:CD:B4:B4:96:E3:12:FE`. Add the release SHA-1 before shipping the APK.
- Run / build: `flutter run --dart-define-from-file=env.json` and `flutter build apk --release --dart-define-from-file=env.json`. `env.json` (git-ignored) holds `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY`; copy `env.example.json`.
- The release APK is still signed with the debug key (so the debug SHA-1 above works). Make a real upload keystore and add its SHA-1 before a public release.
- `android/gradle.properties` has `kotlin.incremental=false` because the pub cache (C:) and project (D:) are on different drives.

## Done checklist
- [ ] Installable build (APK on GitHub Releases)
- [ ] README with screenshots
- [ ] 30-second demo video (short MP4 + full YouTube demo)
- [ ] "Problem I solved" note
- [x] Pushed to GitHub: https://github.com/dewdew-del/talaan (2026-11-29)
