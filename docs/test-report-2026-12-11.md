# Talaan phone test report (2026-12-11)

Tested on: OPPO CPH2773 (720x1604), debug build, Supabase project `ybimbkltexcoyomowkqw`.
Account: wendell.jotojot@bisu.edu.ph (switched between borrower and admin with SQL to test both sides on one phone).

## What passed

| Area | Result |
|---|---|
| Google sign-in (BISU) | Pass. New account lands on "Waiting for admin approval". |
| Approval gate | Pass. After the admin SQL, "Check again" opens the admin home. |
| Admin: On loan | Pass. Out / Late / In / Repair split the 12 items with no overlap (2+1+9 and 2+0+10). |
| Admin: borrow detail + return | Pass. Condition sheet works; returning the last item closes the borrow. |
| Admin: History, Equipment, People, Profile | Pass. |
| Admin: scanner | Opens, camera starts after permission. Full scan not tested (needs a second screen). |
| Borrower: pick items, event title, QR | Pass. QR shows with a live 10-minute countdown. |
| Borrower: My borrows, Profile | Pass. |
| Database security checks | 7/7 pass on the new project. |

## Findings and fixes

| # | Finding | Severity | Fix |
|---|---|---|---|
| 1 | App icon and splash show the Flutter logo | High | Adaptive icon from the Talaan logo (`res/mipmap-anydpi-v26`, `drawable/ic_launcher_foreground.xml`) |
| 2 | Coming back from the QR screen re-opens the keyboard over the tabs | Medium | Unfocus the title field before opening the QR (`equipment_grid_screen.dart`) |
| 3 | Overdue list said "2 days", detail said "1 day late" for the same borrow | Medium | List now says "N late", same as detail (`on_loan_screen.dart`) |
| 4 | Scanner had no frame or hint | Medium | White frame + "Point at the borrower's QR" (`scan_screen.dart`) |
| 5 | Names from Google show in ALL CAPS | Low | Server stores names in Title Case (`0006_name_case.sql`) |
| 6 | QR screen item names were centered | Low | Left-aligned (`qr_screen.dart`) |
| 7 | "Missing parts" wrapped; condition picker was a pill | Low | One line, 6px corners, Talaan tint (`borrow_detail_screen.dart`) |
| 8 | Google button had no "G" | Low | Blue "G" added (`sign_in_screen.dart`) |

Not a bug: the On loan chips first looked off (Out 2 with 3 items out), but Late is counted apart from Out.

## Recheck after fixes

Rebuilt and reinstalled. Confirmed on the phone: new splash/icon, Title Case names, scanner frame. `flutter analyze` clean, 56/56 tests pass.

## Still to test (needs Dewdew)

- Full handover: borrower QR scanned by the admin, photo, save, then offline save and sync.
- Equipment photo upload and profile photo upload.
- Sign-in button "G" and the QR item alignment were checked in code, not re-screenshotted.
