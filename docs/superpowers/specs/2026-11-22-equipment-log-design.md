# Equipment Log App — Design

**Date:** 2026-11-22
**Status:** Approved 2026-11-22

## 1. Intent

The school publication uses campus-owned equipment (cameras, tripods, lenses, etc.) for events. Because the gear belongs to the campus, every borrow must be traceable: **who took what, for which event, when, and when it came back.** Today there's no reliable record.

This app makes each borrow a quick, provable log entry. The borrower picks the gear on their phone. The admin scans a QR code and photographs the borrower with the gear during the in-person handover.

**Success:** at any moment, the admin can answer "where is the Canon 80D, and who had it last?" from the app, with a photo as proof.

## 2. Users and scale

- **Borrowers:** about 20 publication staff.
- **Admin:** one or a few people who physically hand over and receive the gear.
- **Equipment:** about 20+ items.

## 3. Goals

- Borrowers select **one or more** items from a **photo grid** (each item has a PNG).
- Borrowers enter an **event/purpose title** (e.g. "Intramurals Day 2").
- The app generates a **QR code** for the request.
- The admin **scans the QR**, then the **camera opens automatically**, and the admin photographs the borrower holding the gear. That completes the borrow log.
- **Returns:** the admin marks items returned **per item** (items can come back on different days).
- **Admin dashboard:** what's currently out, who has it, overdue items, and full history per item and per borrower.
- Works **offline and online**, syncing when connected.

## 4. Non-goals (for now)

- QR stickers on the equipment itself. Selection is by photo grid.
- Approval workflow beyond the in-person handover.
- Integration with Harpooner accounts. Possible later; the database choice keeps this door open.
- Reservations or booking gear for future dates.
- A web dashboard. The admin uses the same mobile app.

## 5. Anti-goals (would count as failure even if it "works")

- The log disagrees with who actually holds the gear.
- A borrow can be logged without the admin being physically present (e.g. reusing an old QR screenshot).
- The app is unusable when campus Wi-Fi is down.

## 6. Flows

### 6.1 Borrow (borrower phone, then admin phone)

```
Borrower                                  Admin
────────                                  ─────
1. Select equipment (photo grid,
   multi-select; items already out
   are greyed out)
2. Enter event/purpose title
3. Tap "Generate" → QR shown on screen
                                          4. Scan QR
                                          5. Confirm screen: borrower name,
                                             items, title
                                             [Cancel] if items don't match
                                          6. Camera opens automatically
                                             → photo of borrower holding gear
                                             [Retake] allowed
                                          7. Save → borrow logged
                                             (who, items, title, time, photo,
                                              admin who handed over)
```

**QR rules:**
- The QR payload carries the whole request (borrow request ID, borrower ID, item IDs, title, created timestamp), so the admin can log it **with no connection on either phone**.
- The QR **expires 10 minutes** after it's generated, so an old screenshot can't be reused. *(My call.)*
- When the admin scans, the admin's app checks item availability against its own data and **warns** if an item already shows as out. This covers the borrower's stale offline cache.

### 6.2 Return (admin phone)

1. Admin opens **Currently Out** and taps the borrow.
2. Admin marks individual items **Returned** (optional condition note: OK / damaged / missing parts).
3. Each item gets its own return timestamp and the admin who received it.
4. When all items are returned, the borrow is closed.

No photo at return (the user decided photos are for proof of who borrowed).

### 6.3 Admin dashboard

- **Currently Out:** list of open borrows with borrower, items, title, time out, and photo thumbnail.
- **Overdue:** open borrows older than a threshold. *(My call: 24h by default, configurable.)*
- **History:** search or filter by item, borrower, and date. Tapping an entry shows the full record and photo.
- **Equipment:** add or edit items (name, PNG photo, status: available / under repair / retired).
- **Users:** approve pending BISU sign-ins, deactivate accounts, and assign roles.

## 7. Screens (sketch)

```
Borrower:  Sign in with Google (BISU) → [Pending approval] → Equipment grid → Event title → QR → (My borrows history)
Admin:     Login → Home (Scan | Currently Out | Overdue | History | Equipment | Users)
           Scan → Confirm → Camera → Saved
```

One app, with screens shown by role. *(My call; simpler to build and maintain than two apps.)*

## 8. Approaches considered

| Approach | Trade-off |
|---|---|
| **A. Flutter + Supabase + local SQLite** | Relational Postgres fits items/users/borrows and admin reports (SQL joins). Same DB family as Harpooner. **Offline isn't built in:** needs a local SQLite copy plus a sync queue (a few days of extra work). Free tier pauses after a week of inactivity (e.g. sembreak); the data is kept and can be resumed or kept awake with a scheduled ping. |
| B. Flutter + Firebase | Offline cache and queued writes are built in, so it's the fastest to build. NoSQL makes admin reports clunkier and doesn't fit any future Harpooner link. |
| C. QR stickers on equipment | Rejected. A photo grid is fast enough for ~20 items, and stickers wear off. |

**Chosen: A (Flutter + Supabase + local SQLite).** The user raised Supabase. The relational data and future Harpooner compatibility favor it, and the offline cost is contained because only a few kinds of writes happen offline.

## 9. Technical design

**Stack:** Flutter (Dart), Supabase (Postgres, Auth, Storage), `drift` (local SQLite), `mobile_scanner` (QR scan), `qr_flutter` (QR display), `camera` or `image_picker` (photo), `flutter_image_compress`.

**Data model (Postgres, mirrored locally):**

- `profiles`: id (= auth user id), email (`@bisu.edu.ph`), full_name, avatar_path (nullable; initials shown when empty), role (`borrower` | `admin`), status (`pending` | `approved` | `deactivated`), approved_by, approved_at
- `equipment`: id, name, category, photo_path, status (`available` | `repair` | `retired`)
- `borrows`: id (UUID generated on the borrower's phone), borrower_id, title, requested_at, handed_over_at, handed_over_by (admin id), photo_path, status (`open` | `closed`)
- `borrow_items`: borrow_id, equipment_id, returned_at, returned_to (admin id), condition (`ok` | `damaged` | `missing_parts`), note

An item is "out" if it has a `borrow_items` row with `returned_at IS NULL` on an open borrow.

**Storage:** Supabase Storage buckets `equipment-photos` (PNGs), `borrow-photos` (handover photos, compressed to about 200 KB JPEG) and `avatars` (profile photos, square, about 50 KB; each user writes only their own).

**Offline sync:**
- All IDs are UUIDs created on the device, so offline records never collide.
- The admin device writes borrows, returns and photos into local SQLite plus an **outbox** queue. When connected, the outbox uploads photos first, then rows, and retries on failure.
- On connect, both roles pull the latest `equipment`, `borrows` and `borrow_items` into local SQLite.
- Conflicts are rare by design: only admins write borrows and returns, and they happen in person.

**Security (Supabase Row Level Security):**
- Only `approved` users can read or write anything beyond their own profile.
- Borrowers can read equipment and their own borrows only.
- Only admins can insert or update `borrows` and `borrow_items`, edit equipment, and manage users.

**Accounts and sign-in (user requirement: BISU email only, must be verified):**
- Sign-in uses **"Sign in with Google" restricted to `@bisu.edu.ph` accounts**. BISU emails are Google Workspace accounts, so Google has already verified the email, and nobody needs a password. *(My call on the method.)*
- The domain is enforced **server-side**: a Supabase auth hook or trigger rejects any non-`@bisu.edu.ph` email. The client-side `hd=bisu.edu.ph` hint alone isn't trusted.
- **Admin verification:** any BISU student could sign in, so new accounts start as `pending`. An admin must approve them (Users screen) before they can borrow. Pending users see a "Waiting for admin approval" screen. *(My call: "verified" = verified BISU email + approved by an admin.)*
- The first admin is set manually in the database.
- Offline: the session persists on the device after the first online sign-in. The first sign-in needs a connection.

## 10. Name, look and screens (locked 2026-11-22)

**Name:** Talaan ("record / log").

**Logo:** blue rounded square with a white outlined page (two lines) and a lens circle at its lower right. Used as the app icon and in the admin top bar.

**Look:** "accent-ladder" style from the design-taste skill. Simple, flat, little text.
- Font: DM Sans only. Title 24px/700, body 14-15px, small 12-13px. Tabular figures on numbers.
- Colors: ground `#F8F9FC`, cards `#FFFFFF` with a 1px `#E5E7EB` border, row rules `#F2F2F2`, text `#111827`, muted `#5F6672`.
- Brand blue `#2952CC` only on small marks (selected chip, active tab icon, links). Pale tint `#EEF2FD` with ink `#1F3A93` for selected areas.
- Primary buttons near-black `#111827`. Late/negative `#C4242A`. "In" pill `#DCFCE7` / `#14532D`.
- Radius 8 for cards, 6 for buttons. No shadows, gradients or icon tiles.
- People shown by their profile photo, or initials on a pale tint of their own.

**Screens** (mockups: https://claude.ai/artifact/L3iP9e7qRYbzj3XP7DdaFY):
- Borrower: Sign in → Pick equipment (search + 2-column photo grid, event title, Continue) → QR (countdown) · Profile (change/remove photo, sign out). Tabs: Borrow, My borrows, Profile.
- Admin: On loan (Scan QR button, Out/Late/In/Repair filter chips, Overdue and Out today lists) → Confirm (borrower, event, items, Take photo) → Borrow detail (large handover photo, per-item Returned). Tabs: On loan, History, Equipment, People (count = pending approvals).
- The borrower mockups still use Inter; the build uses DM Sans and the tokens above everywhere.

## 11. Left to the builder

- Exact folder and state-management structure (e.g. Riverpod).
- The keep-awake ping for the Supabase free tier (scheduled GitHub Action or similar).
- Overdue threshold UI.

## 12. Calls I made (please check)

1. Supabase over Firebase, following your lean toward Supabase.
2. One app with role-based screens, not two apps.
3. The QR expires after 10 minutes.
4. Sign-in is Google with a BISU account only (enforced server-side). New users stay pending until an admin approves them.
5. Overdue means open for more than 24h (configurable).
6. Optional condition note on return; no return photo.
7. Harpooner integration is out of scope for v1.
