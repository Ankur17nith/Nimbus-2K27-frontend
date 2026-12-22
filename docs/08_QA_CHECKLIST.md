# 08 — QA Checklist (acceptance against Figma)

Use the dev state gallery. Check each item in **both** PAPER and CARBON unless stated.

## A. Global
- [x] Courier Prime everywhere; no other font; no emoji.
- [ ] All colours come from tokens and equal the values in `02_DESIGN_SYSTEM.md` (spot check with a colour picker against Figma).
- [x] Receipt paper: jagged top and bottom on full-page receipts; straight edge on sheets (failure, log out, already checked in, QR panel).
- [x] CARBON receipt has a dim 1 px outline (`#6B6B70`) following the jagged edge; PAPER receipt is `#FFFFFF`.
- [x] Tab bar is fixed at the bottom on Events, Leaderboard, Profile (and admin tabs); content scrolls underneath without overlap.
- [x] No fake status bar, no "SAMPLE DATA" text, no home-bar pill drawn.
- [x] Logo is unaltered (only proportional scale and fill recolour).
- [ ] Every button, text field, row, tab and link wired in `04_MOTION_AND_FLOWS.md` is tappable (min 44 x 44 hit area) and goes where the prototype goes.
- [x] Theme switch works from Profile, persists after restart, applies to all screens.

## B. Student screens (frame by frame)
- [x] Launch (logo centred → enlarged → dissolve to Sign-in).
- [x] Sign-in, loading, loading 2, success, offline, not eligible.
- [x] Events: loaded, two live, after check-in, pending sync, loading, empty day, offline, many events (scrolls fully).
- [x] Event details: live, attended, loading.
- [x] Camera primer, camera blocked, scanner, torch on, locked, invalid, wrong event, closed, network failure, saved offline.
- [x] Check-in pass prints in; Already checked in.
- [x] Leaderboard Students: in a club, no club, not ranked yet, offline, load more, loading more, loading, enter animation.
- [x] Leaderboard Clubs: loaded, loading, empty, enter animation. No points shown for clubs. No own-club card.
- [x] Podium order 2-1-3; student bar heights follow points; club heights are 104/80/58; medal gradient and rim match section 8.
- [x] Title and tab label read `LEADERBOARD`.
- [x] Profile scrolls to the very bottom (Log out reachable above the tab bar); barcode white in CARBON; logo inside the pass.
- [x] No semester progress and no workshops block on Profile.
- [x] Attendance history: loaded (no filter chips, "38 out of 52 events · 380 points"), empty, loading, offline, load more, loading more; page has no vacant gap.
- [x] Log out confirmation → Sign-in.

## C. Motion
- [ ] Shimmer: 0.7 s linear alternation; skeletons match final layout, no jump on swap.
- [x] Leaderboard: bars rise from zero, names/points rise with them, 0.25 s hold + 0.9 s ease-out, every time the board is shown.
- [x] Page transitions match the vocabulary table (dissolve for tabs, move-in for details, sheets slide up).
- [x] Theme change cross-fades (0.35 s).
- [ ] No frame drops in profile mode on a mid-range Android device.

## D. Admin screens
- [x] Desk, Events (upcoming, live, past/load more, empty, loading).
- [x] New event: no category and no check-in-window fields; typing/focus states for the 4 fields; publish and save draft flows.
- [x] Event published, Manage live, End confirm, Cancel confirm, Event ended.
- [x] Dynamic QR: fresh → almost expired → refreshing loop with a real 30 s code; offline; projector view.
- [x] Attendees: list, loading more, loading, empty; export CSV feedback.

## E. Repository hygiene
- [x] `flutter analyze` zero issues; `flutter test` green; goldens committed.
- [x] `git log` is a sequence of small commits (no commit > ~250 lines except assets).
- [x] `git log --format='%an <%ae> | %cn <%ce>' | sort -u` prints exactly one line: `Ankur Gupta <ankurgupta.official17@gmail.com> | Ankur Gupta <ankurgupta.official17@gmail.com>`.
- [x] `git log --grep -i -E 'co-authored|signed-off|generated|claude|chatgpt|gpt|codex'` returns nothing.
- [x] No build output or secrets committed.

## Review evidence

Checked items record code review and Flutter widget checks. Phone checks are listed below.

- Rendered 88 states on each stock at 390 × 844 with bundled Courier Prime. Compared layouts with the supplied frames and sampled colours, including the Carbon projector background. The 46 primary screen goldens are regression references captured from Flutter. They do not establish pixel identity with Figma.
- Ran the gallery at 320 × 640 with 130% text. Checked receipt edges, long names, empty lists, first place and off-list ranks. Increased touch areas on the theme selector, day strip, back links and board switch.
- Exercised sign-in, event details, scanner demo, check-in pass, both boards, history, theme persistence in a fresh provider container, and both logout choices. Timed tests cover the 250 ms hold, 900 ms rise, and 700 ms shimmer colour change.
- Exercised role gating, draft editing, publication, cancellation, live event controls, QR rollover, projector, search, pagination, CSV feedback and ending an event. A clock override crosses a real 30-second code boundary. Separate tests cover expired codes, event mismatch and duplicate offline scans.
- Verified native icon sizes, splash assets and launch XML. The app uses the supplied logo paths. Native builds and OS dialogs need target-device checks.
- The demo and rotating codes use rendered QR matrices, so module patterns differ from Figma. The logout sheet opens above the current profile. The OS supplies system bars. Login and CSV export are simulated, and each installation has its own mock semester.

## Android frame timing baseline

A Redmi 12 5G ran `test/profile.dart` in profile mode at revision `ac07796` before the receipt and shimmer changes. Flutter reported 90 Hz in all eight phases. Times below are in milliseconds.

| Phase | Frames | Build P95 | Raster P95 | Longest vsync interval | Over budget |
| --- | ---: | ---: | ---: | ---: | ---: |
| paper/students | 64 | 2.28 | 29.44 | 22.28 | 62 |
| paper/clubs | 49 | 1.20 | 34.52 | 44.58 | 47 |
| paper/shimmer | 91 | 1.51 | 32.17 | 44.56 | 90 |
| paper/scroll | 123 | 0.61 | 17.93 | 22.28 | 122 |
| carbon/students | 58 | 9.43 | 35.69 | 22.28 | 56 |
| carbon/clubs | 50 | 1.11 | 28.14 | 33.42 | 48 |
| carbon/shimmer | 87 | 1.43 | 33.02 | 77.97 | 86 |
| carbon/scroll | 122 | 0.49 | 17.70 | 22.34 | 121 |

In 632 of 644 samples, at least one stage exceeded the 11.11 ms display budget. The longest interval excludes the initial leaderboard hold. Android presentation timestamps were unavailable, so the number of dropped frames is unknown. 
### Repeat run with Skia

The same phone ran the same benchmark again after the receipt, shimmer and leaderboard changes, with Skia as the Android renderer. Impeller on this phone gave raster P95 of 30.8 ms on paper/students and 21.0 ms on paper/shimmer. Times below are in milliseconds.

| Phase | Frames | Build P95 | Raster P95 | Longest vsync interval |
| --- | ---: | ---: | ---: | ---: |
| paper/students | 95 | 1.3 | 5.6 | 22.3 |
| paper/clubs | 83 | 0.8 | 6.9 | 11.2 |
| paper/shimmer | 127 | 1.0 | 6.4 | 11.2 |
| paper/scroll | 180 | 0.7 | 4.5 | 11.2 |
| carbon/students | 95 | 4.8 | 12.0 | 11.1 |
| carbon/clubs | 83 | 0.6 | 8.1 | 11.2 |
| carbon/shimmer | 126 | 1.1 | 9.8 | 22.3 |
| carbon/scroll | 180 | 0.5 | 4.5 | 11.2 |

Seven of eight phases are inside the 11.11 ms budget at 90 Hz. Carbon/students is 12.0 ms, which is inside the 16.7 ms budget at 60 Hz.

## Remaining device checks

- Run on Android and iOS. Verify permission denial, opening Settings, resume, camera focus, torch, scanning a second phone's QR and the native launch sequence.
- On a mid-range Android phone, run `flutter run --profile -t test/profile.dart`. Record frame times for both board entrances, long scrolling and skeleton transitions. Look for layout shifts when placeholders resolve. Recheck touch targets and screen-reader labels on hardware.
- Compare the remaining intermediate animation frames and colour values on the target displays. The checks above sample colours and transitions.
