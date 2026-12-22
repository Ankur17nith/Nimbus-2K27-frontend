# 04 — Motion and Prototype Flows

Everything here was read from the Figma prototype (reactions). Timings in seconds. Curves: `EASE_OUT` →
`Curves.easeOut`, linear → `Curves.linear`. Put durations in `lib/core/motion/motion.dart` as named constants.

## 1. Transition vocabulary

| Figma | Flutter |
|---|---|
| `DISSOLVE` 0.15 | tab switches between Events / Leaderboard / Profile: cross-fade, no slide (`FadeTransition`) |
| `DISSOLVE` 0.20 | day selection, toggles, links to empty states, leaderboard toggle |
| `DISSOLVE` 0.30 | primary buttons that change state (sign-in, publish, end event, show QR) |
| `MOVE_IN` 0.32 | push a detail page from the right (Events → Event details, Check-in → History, Profile → History, `BACK` reverses with `MOVE_OUT`) |
| `MOVE_IN` 0.28 | bottom sheets slide up (failure sheets, Log out) |
| `MOVE_IN` / `MOVE_OUT` 0.32 | scanner opens from the bottom/right and closes the same way |
| `SMART_ANIMATE` | implicit animation between two states of the **same screen** (matching layers animate size, position, opacity, colour) |

Use a custom `PageRouteBuilder` per type in `lib/core/motion/transitions.dart`; use `go_router` `CustomTransitionPage`.

## 2. Timed (automatic) chains

| From | Wait | To | Transition |
|---|---|---|---|
| Launch · logo centred | 1.3 | Launch · logo enlarged | Smart Animate 1.0 ease-out (logo scales up) |
| Launch · logo enlarged | 0.1 | Sign-in | Dissolve 0.4 |
| Scanner · locked | 0.12 | Check-in pass · enter | Dissolve 0.12 |
| Check-in pass · enter | 0.05 | Check-in pass | Smart Animate 0.5, custom cubic-bezier (receipt prints in: slides/expands from collapsed) |
| any `loading 1` | 0.7 | `loading 2` | Smart Animate 0.7 linear (skeleton colour swap) |
| `loading 2` (Events, Event details, Attendance history, Admin events, Admin attendees, Sign-in) | 0.7 | real content | Smart Animate 0.7 linear |
| Clubs loading 2 | 0.7 | Clubs · enter | Dissolve 0.2 |
| Students loading 2 (`loading 1 2`) | 0.7 | Students · enter | Dissolve 0.2 |
| `Students · loading more` / `Attendance · loading more` / `Attendees · loading more` | 1.2 | list with more rows | Dissolve 0.3 |
| Sign-in · loading | 0.7 | Sign-in · loading 2 | Smart Animate 0.7 linear; loading 2 → success after 0.7 |
| Profile · switching to carbon / paper | 0.45 | Profile in the other theme | Dissolve 0.35 |

Time-based chains must be driven by real state in code: e.g. the Events screen starts in `loading`, the mock repository
returns after ~1.4 s (two shimmer beats) and the screen swaps to content with a 0.7 s fade.

## 3. Leaderboard entrance (important)

Every time a leaderboard is shown (Students, Clubs, after toggling, after the tab is selected, after loading ends):

1. Start state ("enter"): all three podium bars at height ≈ 0; rank numerals, names and points at opacity 0 and offset
   downward by the bar's final height; list-row progress bars at width ≈ 0.
2. Hold 0.25 s.
3. Animate 0.9 s `easeOut` to final state: bars grow from the baseline upward; name, points and numeral rise with the
   bar top and fade in; row progress bars extend to `220 * points / 560`.

Implement with one `AnimationController` (900 ms) started after a 250 ms delay on mount and on each toggle. Never
leave the screen in the enter state.

## 4. Theme switching (Profile)

`THEME` row has two segments `PAPER` and `CARBON`. Tapping the other one:
1. 0.25 s Smart-Animate-style selector move (the filled segment slides, label colours invert).
2. After 0.45 s total, the whole app cross-fades (0.35 s) to the new theme. Persist the choice (`shared_preferences`).
Default theme: PAPER. The new theme applies to every screen immediately, including the tab bar.

## 5. Dynamic QR (admin)

Cycle (compressed in the prototype; real timings in brackets):
`fresh code` (countdown `REFRESHES IN 0:24` running down, [30 s total]) → after the countdown nears the end
`almost expired` (countdown low, emphasised in `danger` colour; prototype 2.5 s) → `refreshing` (QR blurs/greys,
prototype 2.0 s, real ≈0.8 s) → new code fades in (Dissolve 0.2–0.8) and the loop repeats.
Code format `7F3A-17` (4 hex, dash, 2 digits). Screenshots-stop-working copy is shown at all times.
The student-side mock scanner accepts the current code, rejects expired codes (`ERR 0410 · EXPIRED CODE`).

## 6. Scroll behaviour

- Events (many), Event details, Profile, Attendance history, leaderboards with more rows: vertical scroll of the paper
  content. Use `CustomScrollView`/`SingleChildScrollView` with `ClampingScrollPhysics` on Android and
  `BouncingScrollPhysics` on iOS.
- **The tab bar stays fixed** (use `Scaffold.bottomNavigationBar` or a `Stack` with `Positioned`, never inside the scrollable).
- Reserve 130 px of bottom padding inside the scroll view so the last content (e.g. Log out) scrolls above the tab bar.
- Status text updates ("Updated 10:42 AM") come from the mock clock, not from `DateTime.now()` at build time, so goldens are stable.

## 7. Navigation links (what taps go where)

Student app:

| Screen | Tap target | Destination |
|---|---|---|
| Launch | auto | Sign-in |
| Sign-in | `Continue with Google` | sign-in loading → success → Events (loading → loaded). Offline variant shown when the mock network is offline |
| Sign-in · not eligible | `TRY ANOTHER ACCOUNT` | Sign-in |
| Events | `MARK ATTENDANCE` (each live row) | QR scanner (first time: Camera primer) |
| Events | event row | Event details |
| Events | monogram `AS` | Profile |
| Events | any day in strip | that day's list; Sun 21 shows empty day; Sat 20 returns to list |
| Events (offline) | `RETRY` | reload Events |
| Events (after check-in) | `view pass` | Check-in pass |
| Tab bar | EVENTS / LEADERBOARD / PROFILE | respective tab (cross-fade 0.15 / 0.2 / 0.15). LEADERBOARD always opens Students (enter state) |
| Event details | `BACK` | Events |
| Scanner | close `X` | Events |
| Scanner | tap on viewfinder (demo) | Scanner locked → Check-in pass |
| Scanner failure sheet | `SCAN AGAIN` / `CLOSE` | Scanner / Events |
| Scanner network failure | `TRY AGAIN` / `DONE` | Scanner / Events (offline) |
| Camera primer / blocked | `ALLOW CAMERA` / `NOT NOW` | Scanner / Events |
| Check-in pass | `DONE` | Events |
| Check-in pass | `View attendance` | Attendance history |
| Already checked in | `DONE` / `View attendance` | Events / Attendance history |
| Leaderboard | `CLUBS`/`STUDENTS` toggle | the other board (enter state, dissolve 0.2) |
| Leaderboard (students load more) | `SHOW NEXT 10` | loading more → more rows |
| Leaderboard clubs empty | `see this week's events` | Events |
| Profile | `PAPER`/`CARBON` | theme switch (section 4) |
| Profile | `LOG OUT` | Log out confirmation → `LOG OUT` → Sign-in; `CANCEL` → Profile |
| Profile | `See all 38 >` | Attendance history |
| Attendance history | `BACK` | Profile |
| Attendance history (load more) | `LOAD OLDER EVENTS` | loading more → more rows |
| Attendance empty | `see today's events` | Events |

Admin app:

| Screen | Tap target | Destination |
|---|---|---|
| Desk / Events (all) | `+ NEW EVENT` | New event |
| Desk | `SHOW QR` | Dynamic QR |
| Desk | `END EVENT` | End event · confirm |
| Admin tab bar | EVENTS / DESK / PROFILE | Admin events / Desk / Profile |
| Admin tab bar | PROFILE | student Profile |
| Events (past) | `LOAD MORE` | Events loading |
| New event | each input | focus state of that input (typing frames), tapping the focused field returns to idle |
| New event | `PUBLISH EVENT` | Event published |
| New event | `SAVE DRAFT` | Events · upcoming |
| New event | `BACK` | back |
| Event published | `SHOW DYNAMIC QR` / `BACK TO DESK` | Dynamic QR / Desk |
| Manage live | `SHOW DYNAMIC QR` / `END EVENT` / `EXTEND WINDOW` | QR / End confirm / Events · live |
| End confirm | `END EVENT` / `KEEP IT OPEN` | Event ended / Manage live |
| Cancel confirm | `KEEP EVENT` | Desk |
| Event ended | `BACK TO DESK` / export csv | Desk / Attendees list |
| QR (all) | `CLOSE` | Manage live |
| QR | `SHOW ON PROJECTOR` | Projector view |
| QR offline | `TRY AGAIN` | QR fresh |
| Attendees | `LOAD NEXT 20` | loading more → list |
| Attendees | `EXPORT CSV` | export-in-progress (UI only) |
| Attendees empty | `show dynamic qr` | QR |

Back button / system back follows each screen's `BACK` target.
