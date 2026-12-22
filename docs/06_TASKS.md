# 06 — Task List

Work top to bottom. One task = one small commit (split further if it grows). Tick `[x]` in the same commit.
`MVP-1` student, `MVP-2` admin, `MVP-3` polish. Each task lists a suggested commit message.
"Figma" means check the frames named in `03_SCREENS.md`; "both themes" means verified in PAPER and CARBON.

## Phase 0 — Project setup

- [x] T0.1 `flutter create` (org `in.ac.nith`, name `nimbus`, platforms android+ios), remove the counter demo. `chore(build): create flutter project`
- [x] T0.2 Add `.gitignore` additions, `analysis_options.yaml` with `flutter_lints` + extra rules. `chore(build): configure lints`
- [x] T0.3 Add dependencies to `pubspec.yaml` (flutter_riverpod, go_router, qr_flutter, mobile_scanner, intl, shared_preferences, flutter_svg). `build(deps): add app dependencies`
- [x] T0.4 Add Courier Prime fonts to `assets/fonts` and declare in pubspec. `chore(assets): add courier prime fonts`
- [x] T0.5 Add the Nimbus logo asset exactly as exported from Figma (no edits). `chore(assets): add nimbus logo`
- [x] T0.6 Lock portrait, set up `main.dart`/`app.dart` skeleton with `ProviderScope`. `feat(core): app bootstrap and orientation lock`
- [x] T0.7 Android permission for camera, iOS `NSCameraUsageDescription` ("Nimbus scans the event QR to mark you present."). `chore(platform): declare camera permission`
- [x] T0.8 Set launcher icon/name `Nimbus`. `chore(platform): set app name`

## Phase 1 — Design system (MVP-1)

- [x] T1.1 Colour tokens PAPER and CARBON (`02_DESIGN_SYSTEM.md` §2). `feat(theme): add paper and carbon colour tokens`
- [x] T1.2 `NimbusTheme` ThemeExtension and `context.nimbus` accessor. `feat(theme): add theme extension`
- [x] T1.3 Text styles (all sizes in §3) with Courier Prime. `feat(theme): add courier prime text styles`
- [x] T1.4 Theme mode provider + persistence. `feat(theme): persist theme choice`
- [x] T1.5 Spacing and sizes constants. `feat(core): add spacing constants`
- [x] T1.6 Jagged path generator (depth 5, pitch ~11, top/bottom flags) + unit test. `feat(receipt): add jagged edge path`
- [x] T1.7 `ReceiptPaper` widget: fill + clip + dark 1 px `#6B6B70` outline; straight-edge variant for sheets. `feat(receipt): add receipt paper widget`
- [x] T1.8 Golden tests for `ReceiptPaper` in both themes (jagged and straight). `test(receipt): add paper goldens`
- [x] T1.9 `PrimaryButton`, `SecondaryButton`, `TextLinkButton`, `GoogleButton`. `feat(core): add buttons`
- [x] T1.10 `Sticker/Chip` badges (ADMIN, LIVE, PENDING, PUBLISHED, DRAFT). `feat(core): add status stickers`
- [x] T1.11 `DashedDivider`, `LeaderLine`, `StatBlock`. `feat(core): add divider, leader line and stat block`
- [x] T1.12 `InputField` with idle/focused/typing states and dropdown glyph. `feat(core): add input field`
- [x] T1.13 `Avatar` (circle + square variants). `feat(core): add avatar`
- [x] T1.14 Icon painters (tab icons, back arrow, torch, close, check, chevron). `feat(core): add icon painters`
- [x] T1.15 `TabBar` (student): fixed, 3 tabs, active/inactive, cross-fade. `feat(core): add fixed tab bar`
- [x] T1.16 `ShimmerController` + `Skeleton` blocks (700 ms linear swap). `feat(motion): add skeleton shimmer`
- [x] T1.17 `Banner` (offline/info). `feat(core): add banner`
- [x] T1.18 `ConfirmSheet` (straight bottom-sheet receipt). `feat(core): add confirm sheet`
- [x] T1.19 Motion constants and page transitions (dissolve 0.15/0.2/0.3, move-in 0.32/0.28). `feat(motion): add transitions`
- [x] T1.20 Goldens for buttons, chips, fields, tab bar, banner in both themes. `test(core): add component goldens`

## Phase 2 — Data layer and routing (MVP-1)

- [x] T2.1 Models: User, Club, Event (with series sessions), Attendance, LeaderEntry, ClubEntry, Checkin, Attendee. `feat(data): add models`
- [x] T2.2 Repository interfaces. `feat(data): add repository interfaces`
- [x] T2.3 `FakeNetwork` (latency, offline, failing). `feat(data): add fake network`
- [x] T2.4 Mock fixtures from `01_PRODUCT_AND_MVP.md` and mock repositories. `feat(data): add mock repositories`
- [x] T2.5 `ViewState<T>` type and shared controller helpers. `feat(core): add view state`
- [x] T2.6 Router with all routes, signed-out redirect, tab shell that keeps the tab bar fixed. `feat(router): add app router`
- [x] T2.7 Dev state gallery scaffold (`kDebugMode`). `feat(dev): add state gallery scaffold`

## Phase 3 — Launch and sign-in (MVP-1)

- [x] T3.1 Launch screen, logo centred. `feat(auth): add launch screen`
- [x] T3.2 Launch logo enlarge animation (1.3 s hold, 1.0 s scale, then dissolve to sign-in). `feat(motion): animate launch logo`
- [x] T3.3 Sign-in screen layout and copy. `feat(auth): add sign-in screen`
- [x] T3.4 Sign-in loading (progress line animates `[#####-----]`), success, offline states. `feat(auth): add sign-in states`
- [x] T3.5 Not-eligible screen. `feat(auth): add not eligible screen`
- [x] T3.6 Mock auth (`@nith.ac.in` ok, other rejected) and redirect to Events. `feat(auth): wire mock sign-in`

## Phase 4 — Events (MVP-1)

- [x] T4.1 `DayStrip` widget. `feat(events): add day strip`
- [x] T4.2 `EventRow` variants (attended, live, upcoming, pending). `feat(events): add event row`
- [x] T4.3 Events screen (loaded), header + monogram, footer lines. `feat(events): add events screen`
- [x] T4.4 Events loading (skeleton) and fade to content. `feat(events): add events loading state`
- [x] T4.5 Events: two live, after check-in (`view pass`), pending sync. `feat(events): add live and pending variants`
- [x] T4.6 Events: empty day, offline banner + saved sections. `feat(events): add empty and offline states`
- [x] T4.7 Events: many events scroll with spacer, tab bar fixed. `feat(events): support long scrolling list`
- [x] T4.8 Event details screen (+ series schedule). `feat(events): add event details`
- [x] T4.9 Event details: attended and loading states. `feat(events): add event details states`
- [x] T4.10 Wire all Events navigation per `04_MOTION_AND_FLOWS.md`. `feat(events): wire navigation`

## Phase 5 — Scanner and check-in (MVP-1)

- [x] T5.1 Camera primer screen. `feat(scanner): add camera primer`
- [x] T5.2 Permission handling and Camera blocked screen. `feat(scanner): add camera blocked state`
- [x] T5.3 Scanner screen (viewfinder, brackets, scan line, bottom panel). `feat(scanner): add scanner screen`
- [x] T5.4 Torch toggle state. `feat(scanner): add torch toggle`
- [x] T5.5 `mobile_scanner` integration + mock QR payload parser. `feat(scanner): decode mock qr payload`
- [x] T5.6 Locked state then transition to check-in pass. `feat(scanner): add locked state`
- [x] T5.7 Failure sheets: invalid/expired, wrong event, closed (straight sheet). `feat(scanner): add failure sheets`
- [x] T5.8 Network failure and saved-offline states. `feat(scanner): add offline states`
- [x] T5.9 Check-in pass screen. `feat(checkin): add check-in pass`
- [x] T5.10 Check-in pass print-in animation (0.5 s custom cubic). `feat(motion): animate pass print-in`
- [x] T5.11 Already checked in sheet. `feat(checkin): add already checked in sheet`
- [x] T5.12 Mock check-in logic (points, rank, queued when offline). `feat(data): add mock check-in`

## Phase 6 — Leaderboard (MVP-1)

- [x] T6.1 Medal gradient painter (hard-stop gold/silver/bronze) + golden. `feat(leaderboard): add medal bar painter`
- [x] T6.2 `PodiumBar` + student podium with points-based heights. `feat(leaderboard): add student podium`
- [x] T6.3 Student list rows with progress bars. `feat(leaderboard): add student rows`
- [x] T6.4 Leaderboard header, `CLUBS | STUDENTS` toggle, own-row summary. `feat(leaderboard): add header and toggle`
- [x] T6.5 Club podium (fixed heights 104/80/58, no points) and rows 4–10. `feat(leaderboard): add club board`
- [x] T6.6 Entrance animation (hold 0.25 s, 0.9 s ease-out, bars/names/points rise). `feat(motion): animate podium entrance`
- [x] T6.7 Loading skeleton for both boards. `feat(leaderboard): add loading states`
- [x] T6.8 Student states: in a club, no club, not ranked yet, offline. `feat(leaderboard): add student variants`
- [x] T6.9 Load more / loading more. `feat(leaderboard): add pagination`
- [x] T6.10 Club empty state. `feat(leaderboard): add club empty state`
- [x] T6.11 Wire tab switching (always enters Students with animation). `feat(leaderboard): wire navigation`

## Phase 7 — Profile and history (MVP-1)

- [x] T7.1 Student pass card (name, roll no., logo scaled inside, barcode white in dark). `feat(profile): add student pass`
- [x] T7.2 Stats, next rank, clubs list, recent attendance. `feat(profile): add profile sections`
- [x] T7.3 Theme row (PAPER/CARBON) + switch animation + cross-fade. `feat(profile): add theme switch`
- [x] T7.4 Log out row + confirmation sheet + sign-out. `feat(profile): add log out flow`
- [x] T7.5 Profile scrolling with fixed tab bar and bottom spacer. `fix(profile): scroll full page above tab bar`
- [x] T7.6 Attendance history screen (grouped by month/date, header counts). `feat(history): add attendance history`
- [x] T7.7 History states: empty, loading, offline, load more, loading more. `feat(history): add history states`
- [x] T7.8 Wire profile/history navigation. `feat(history): wire navigation`

## Phase 8 — MVP-1 review

- [x] T8.1 Compare every student frame (both themes) against Figma in the dev gallery; fix diffs, one commit per fix. `fix(<scope>): <diff>`
- [x] T8.2 Widget tests for each screen's main states. `test(<scope>): add screen tests`
- [x] T8.3 Run `08_QA_CHECKLIST.md` sections A–C. `docs(qa): record mvp-1 review`

## Phase 9 — Admin (MVP-2)

- [x] T9.1 Admin tab bar variant and role gate (admin sees Desk). `feat(admin): add admin shell`
- [x] T9.2 Desk screen (stats, live card, upcoming list). `feat(admin): add desk`
- [x] T9.3 Admin events: upcoming, live, past + load more, empty, loading. `feat(admin): add events lists`
- [x] T9.4 New event form (fields: title, venue dropdown, date, time, fixed points row). `feat(admin): add new event form`
- [x] T9.5 Typing/focus states for each field. `feat(admin): add field focus states`
- [x] T9.6 Publish → Event published; Save draft → Events. `feat(admin): add publish flow`
- [x] T9.7 Manage live event screen. `feat(admin): add manage live`
- [x] T9.8 End event confirm, Cancel event confirm, Event ended. `feat(admin): add end and cancel flows`
- [x] T9.9 Dynamic QR: fresh, almost expired, refreshing loop (real 30 s timer). `feat(admin): add dynamic qr`
- [x] T9.10 QR offline state and projector view. `feat(admin): add qr offline and projector`
- [x] T9.11 Attendees list, search field, loading, loading more, empty. `feat(admin): add attendees`
- [x] T9.12 Export CSV (UI feedback only). `feat(admin): add export action`
- [x] T9.13 Hook the student scanner to the admin's current mock code. `feat(data): share rotating code with scanner`
- [x] T9.14 Wire admin navigation per `04_MOTION_AND_FLOWS.md`. `feat(admin): wire navigation`

## Phase 10 — Dev gallery completion and QA (MVP-3)

- [x] T10.1 Register every state from `03_SCREENS.md` in the gallery. `feat(dev): list all screen states`
- [x] T10.2 Golden tests for each screen's primary state in both themes. `test(<scope>): add screen goldens`
- [x] T10.3 Accessibility pass (semantics, tap targets, text scaling up to 1.3 without overflow). `fix(core): improve accessibility`
- [ ] T10.4 Performance pass (profile mode, no jank on leaderboard entrance, shimmer, scrolling). `perf(core): reduce rebuilds` The Redmi 12 5G baseline showed uneven frame intervals. Recheck the receipt and shimmer changes against [the baseline](08_QA_CHECKLIST.md#android-frame-timing-baseline).
- [x] T10.5 Error/edge pass: long names, 0 events, rank 1, rank beyond list. `fix(<scope>): handle edge cases`
- [x] T10.6 App icon and splash from the Nimbus logo. `chore(platform): add icon and splash`
- [x] T10.7 README screenshots from the running app. `docs(readme): add screenshots`
- [x] T10.8 Final run of `08_QA_CHECKLIST.md`; fix leftovers. `docs(qa): record final review`
