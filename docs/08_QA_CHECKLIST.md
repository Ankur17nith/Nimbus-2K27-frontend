# 08 — QA Checklist (acceptance against Figma)

Use the dev state gallery. Check each item in **both** PAPER and CARBON unless stated.

## A. Global
- [ ] Courier Prime everywhere; no other font; no emoji.
- [ ] All colours come from tokens and equal the values in `02_DESIGN_SYSTEM.md` (spot check with a colour picker against Figma).
- [ ] Receipt paper: jagged top and bottom on full-page receipts; straight edge on sheets (failure, log out, already checked in, QR panel).
- [ ] CARBON receipt has a dim 1 px outline (`#6B6B70`) following the jagged edge; PAPER receipt is `#FFFFFF`.
- [ ] Tab bar is fixed at the bottom on Events, Leaderboard, Profile (and admin tabs); content scrolls underneath without overlap.
- [ ] No fake status bar, no "SAMPLE DATA" text, no home-bar pill drawn.
- [ ] Logo is unaltered (only proportional scale and fill recolour).
- [ ] Every button, text field, row, tab and link wired in `04_MOTION_AND_FLOWS.md` is tappable (min 44 x 44 hit area) and goes where the prototype goes.
- [ ] Theme switch works from Profile, persists after restart, applies to all screens.

## B. Student screens (frame by frame)
- [ ] Launch (logo centred → enlarged → dissolve to Sign-in).
- [ ] Sign-in, loading, loading 2, success, offline, not eligible.
- [ ] Events: loaded, two live, after check-in, pending sync, loading, empty day, offline, many events (scrolls fully).
- [ ] Event details: live, attended, loading.
- [ ] Camera primer, camera blocked, scanner, torch on, locked, invalid, wrong event, closed, network failure, saved offline.
- [ ] Check-in pass prints in; Already checked in.
- [ ] Leaderboard Students: in a club, no club, not ranked yet, offline, load more, loading more, loading, enter animation.
- [ ] Leaderboard Clubs: loaded, loading, empty, enter animation. No points shown for clubs. No own-club card.
- [ ] Podium order 2-1-3; student bar heights follow points; club heights are 104/80/58; medal gradient and rim match section 8.
- [ ] Title and tab label read `LEADERBOARD`.
- [ ] Profile scrolls to the very bottom (Log out reachable above the tab bar); barcode white in CARBON; logo inside the pass.
- [ ] No semester progress and no workshops block on Profile.
- [ ] Attendance history: loaded (no filter chips, "38 out of 52 events · 380 points"), empty, loading, offline, load more, loading more; page has no vacant gap.
- [ ] Log out confirmation → Sign-in.

## C. Motion
- [ ] Shimmer: 0.7 s linear alternation; skeletons match final layout, no jump on swap.
- [ ] Leaderboard: bars rise from zero, names/points rise with them, 0.25 s hold + 0.9 s ease-out, every time the board is shown.
- [ ] Page transitions match the vocabulary table (dissolve for tabs, move-in for details, sheets slide up).
- [ ] Theme change cross-fades (0.35 s).
- [ ] No frame drops in profile mode on a mid-range Android device.

## D. Admin screens
- [ ] Desk, Events (upcoming, live, past/load more, empty, loading).
- [ ] New event: no category and no check-in-window fields; typing/focus states for the 4 fields; publish and save draft flows.
- [ ] Event published, Manage live, End confirm, Cancel confirm, Event ended.
- [ ] Dynamic QR: fresh → almost expired → refreshing loop with a real 30 s code; offline; projector view.
- [ ] Attendees: list, loading more, loading, empty; export CSV feedback.

## E. Repository hygiene
- [ ] `flutter analyze` zero issues; `flutter test` green; goldens committed.
- [ ] `git log` is a sequence of small commits (no commit > ~250 lines except assets).
- [ ] `git log --format='%an <%ae> | %cn <%ce>' | sort -u` prints exactly one line: `Ankur Gupta <ankurgupta.official17@gmail.com> | Ankur Gupta <ankurgupta.official17@gmail.com>`.
- [ ] `git log --grep -i -E 'co-authored|signed-off|generated|claude|chatgpt|gpt|codex'` returns nothing.
- [ ] No build output or secrets committed.

## Student review

- Rendered the student route matrix at 390 × 844 with bundled fonts on
  both stocks. Checked layout against the supplied frames. Corrected
  the Profile route, timeline spacing, receipt perforations, pass entry,
  duplicate stamp, loading placeholders and empty-state illustrations.
- Widget coverage includes sign-in, day list, event details, primer,
  scanner, receipt, both boards, Profile and attendance history.
- Remaining checks include real camera and OS permission prompts, text
  scaling, physical-device frame pacing and visual review of intermediate
  animation frames. The viewfinder uses a real QR in the demo, so its
  modules differ from the illustration. No pixel-identity claim.
