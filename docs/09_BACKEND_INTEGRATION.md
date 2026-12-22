# 09 — Backend integration audit

This page answers one question: can the backend team connect to this app, and what is still missing?

**Short answer.** The screens, states and models are ready for real data. The data layer is only partly ready.
Seven repository interfaces exist and each has a provider, so a backend can replace them one at a time.
Eight screens still read the mock `Campus` object directly, and the list below says which.

## What is ready

| Area | State |
|---|---|
| Interfaces | `lib/data/repositories/contracts.dart` has `AuthRepository`, `EventsRepository`, `CheckinRepository`, `LeaderboardRepository`, `ProfileRepository`, `AttendanceRepository`, `AdminRepository` and `QrRepository`. |
| Providers | `lib/data/repositories/providers.dart` has one provider per interface. The mock `Campus` answers all of them today. |
| Swapping | Override a provider in `main.dart` with a class that implements the same interface. `test/core/seam_test.dart` does this for events and passes. |
| Models | `lib/data/models/models.dart` holds plain immutable types: `Event`, `User`, `Club`, `LeaderEntry`, `Attendance`, `Attendee`, `Session`, `Checkin`, `Status`. |
| Wired through providers | Sign-in, events by day, check-in scan, attendee list, save event, end or cancel event, rotating QR code. |
| UI states | Loading, empty, offline and failure states exist for every list. A backend only has to throw `StateError` for a failed call, or return an empty list. |
| Android network | The manifest declares `INTERNET`. Release builds had no network permission before. |
| Role | The sign-in result (`Session.admin`) decides whether the app opens the student tabs or the club Desk. |

## What is not wired yet

These places still read `campusProvider` or the files in `lib/data/mock/fixtures.dart` directly. Each needs a repository call
(usually an `AsyncNotifier`) before real data can appear there.

| File | What it reads from the mock | Replace with |
|---|---|---|
| `features/leaderboard/board.dart` | `campus.ranking`, `campus.student`, `clubs`, `network.mode` | `LeaderboardRepository.leaders(clubs)` and `ProfileRepository.profile()` |
| `features/profile/profile.dart` | `campus.student`, `campus.admin` | `ProfileRepository.profile()` and the session |
| `features/profile/student_pass.dart` | `user`, `TXN 0038` | `ProfileRepository.profile()` |
| `features/history/history.dart` | `campus.receipts`, `campus.student`, `olderHistory()` | `AttendanceRepository.history()` with paging |
| `features/checkin/pass.dart` | `campus.student`, `today`, `clock` | the check-in result and the profile |
| `features/events/events.dart` | `campus.confirmed`, `campus.pending`, `live`, `schedule`, `clock` | `EventsRepository.events(day)` plus the pending queue |
| `features/events/details.dart` | the `Event` passed through the route | `EventsRepository` by id (add `event(id)`) |
| `features/scanner/capture.dart` | `campus.event(id)`, `campus.outcome`, `campus.allowed` | event by id. `outcome` and `allowed` are demo switches. |
| `features/admin/desk.dart`, `shell.dart`, `event_list.dart`, `manage.dart` | `campus.managed`, `headcounts` | `AdminRepository.events()` (add) and a checked-in count |
| `features/admin/code_screen.dart` | `campus.network.mode` | the connectivity state of the app |
| `router/app_router.dart` | `campus.admin`, `campus.event(id)` | the session role and an event lookup |

`lib/dev/` and `test/` may keep using the mock. They are demo and test tools.

## Values that are fixed in the code

A backend cannot change these until they come from data.

| Where | Fixed value | Should come from |
|---|---|---|
| `admin/desk.dart`, `admin/shell.dart`, `admin/manage.dart` | `ROBOTICS CLUB` | the signed-in club |
| `admin/manage.dart` | "The 62 students who already checked in" | the live check-in count |
| `admin/event_list.dart` | `62 checked in` fallback | the check-in count per event |
| `leaderboard/board.dart` | `SEM 5`, `Semester 5`, `DRONE CLUB`, `5 pts to #11` | semester, the student's club, the gap to the next rank |
| `events/details.dart` | `OPENS IN 2H 15M`, `ATTENDED 2:04 PM`, `6 SESSIONS`, `SESSION 5` as today | start time and the check-in timestamp |
| `events/events.dart` | `2 OF 5 DONE`, `+30 PTS`, `+70 PTS`, `Saved 10:31 AM` | counts and points from the list |
| `events/event_row.dart` | `CHECKED IN 10:44 AM` | the check-in timestamp |
| `auth/sign_in.dart` | `CSE · SEM 5`, `NO. 0000` | the profile and a server receipt number |
| Many receipts | `TXN 0038`, `TXN 0040`, `TXN 0042`, `TXN 0107` | a server transaction id |
| Many rows | `+10` points | a `points` field on each event |
| `today`, `clock` in `fixtures.dart` | `Sat 20 Dec`, `10:42 AM` | the device clock and the server time |
| `events/events.dart` | the day strip `15` to `21` December | the current week |

## Data the backend needs to supply

Field names are suggestions. The app needs these values, and the types come from `models.dart`.

| Model | Fields the screens show |
|---|---|
| `Session` | email, role (`admin` or student), name, roll number, course, semester, club |
| `Event` | id, title, venue, club, day, start time, end time, status (`draft`, `upcoming`, `live`, `attended`, `ended`, `cancelled`), points, description, sessions of a series |
| `Checkin` result | one of `success`, `invalid`, `expired`, `wrongEvent`, `closed`, `already`, `network`, `queued`, plus a timestamp and the new points total |
| `User` | name, roll, course, points, rank, attended count, clubs with their rank |
| `LeaderEntry` | name, points (students), or name, rank (clubs) |
| `Attendance` | date, event name, time, venue |
| `Attendee` | name, roll, check-in time |
| Admin counts | checked in per event, events this week |

## Rules the backend must keep

1. **The role comes from the server.** Do not trust the app for `admin`. The long press on the sign-in logo is a demo shortcut and must be deleted when the real role arrives. It is in `features/auth/sign_in.dart` and `login.dart`.
2. **QR codes are made on the device today.** `data/mock/display_codes.dart` builds a 30-second code from the event id and the clock, and `decode.dart` checks it on the student phone. Move both to the server. The admin screen should ask for the current code, and `CheckinRepository.scan` should send the scanned payload and return a `Checkin`.
3. **Check-in must work offline.** The app already shows `queued` and a pending badge, and it expects `CheckinRepository.scan` to return `Checkin.queued` when the phone has no network. A real queue that retries must live behind that call.
4. **Failures.** A thrown `StateError` shows the offline or failure design. An empty list shows the empty design.
5. **Session storage.** Only a `signed` flag is stored in `shared_preferences`. Add a secure token store before real sign-in.
6. **Google sign-in** is a button that simulates the flow. A real Google flow must restrict to `@nith.ac.in`.

## Platform support

| Platform | Result |
|---|---|
| Android 7.0 and newer (API 24+) | Supported. Built and installed on a Redmi 12 5G (Android, 90 Hz). Camera permission is declared and optional in the manifest. |
| iOS 13 and newer | Configured: camera usage text, portrait only, deployment target 13. Not built or run here because it needs a Mac. Run it once on a device before release. |
| iPad | Portrait only. Layouts are phone layouts. |
| Small phones (320 px wide) and 130 % text | Covered by `test/core/layout_test.dart`. Short screens switch the receipt to one scrolling page. |
| Landscape, web, desktop | Not supported. Portrait lock is set in `main.dart`. |
| Renderer | Android uses Skia (`EnableImpeller` is off in the manifest). Impeller was about three times slower on the test phone. |
