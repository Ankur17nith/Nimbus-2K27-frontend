# Nimbus Frontend — Master Build Guide

This is the one document that tells you **what to build and how to build it**. The numbered docs next to it
hold the detail. Read this file fully, then the others in order, then start on `06_TASKS.md`.

## 1. The goal in one paragraph

Build the Nimbus mobile app **frontend** in Flutter/Dart so that it looks and behaves exactly like the Figma
prototype: file key `KsmQBVrtsRocn7JnLFsaLg` ("final design"), page "Page 1". The file holds ~200 frames:
every screen, in both themes (PAPER light, CARBON dark), for both roles (student, club admin), including every
loading, empty, error, offline and in-between state. The prototype wires them together with click links,
timed transitions and Smart Animate. Your app reproduces all of it.

## 2. Reading order

1. `BUILD_GUIDE.md` (this file)
2. `01_PRODUCT_AND_MVP.md`: what the product is and what counts as MVP
3. `02_DESIGN_SYSTEM.md`: tokens and components. Build these before any screen.
4. `03_SCREENS.md`: each screen and state, mapped to Figma frame names and node ids
5. `04_MOTION_AND_FLOWS.md`: animation timings and navigation links
6. `05_ARCHITECTURE.md`: project structure and conventions
7. `06_TASKS.md`: the work, in order
8. `07_GIT_RULES.md`: commit rules
9. `08_QA_CHECKLIST.md`: how you prove you are done

## 3. Non-negotiable rules

1. **Frontend only.** No backend, no real Google sign-in, no real camera dependency for the demo path. All data
   is mocked behind repository interfaces (`05_ARCHITECTURE.md`).
2. **Figma is the source of truth.** If a number in these docs differs from Figma, use Figma. Inspect the frame
   (Dev Mode or the Figma API) for exact values. The docs give you the system and the known values so you do
   not start blind.
3. **Same colours, same type, same spacing.** Colours come only from the token files (`02_DESIGN_SYSTEM.md`).
   No hard-coded hex values inside widgets.
4. **Courier Prime only**, Regular (400) and Bold (700). Bundle the font files in `assets/fonts/`.
   Do not use `google_fonts` at runtime.
5. **Both themes everywhere.** Every screen and component must render correctly in PAPER and CARBON.
   Theme switching is part of the product (Profile screen), not a developer toggle.
6. **Every state in Figma is a state in code**: loading (shimmer), loading-more, empty, offline, error, success.
   A screen is not done until its state frames are done (`03_SCREENS.md`).
7. **Every button, field, row, tab and link that is wired in the Figma prototype must be tappable** and go where
   the prototype goes (`04_MOTION_AND_FLOWS.md`).
8. **Animations match the prototype**: same trigger, same duration, same curve. Leaderboard bars rise from zero,
   skeletons shimmer, the QR refreshes, the check-in pass prints in, the theme cross-fades.
9. **The tab bar never scrolls.** It is fixed at the bottom of Events, Leaderboard and Profile (and the admin
   equivalents). Only content scrolls.
10. **Receipt paper is a signature element.** The paper has a jagged (sawtooth) top and bottom edge, except on
    bottom sheets, which have a straight edge. See `02_DESIGN_SYSTEM.md`.
11. **Do not build the mock-up chrome.** The Figma frames draw a fake status bar ("10:42", signal, battery) and a
    "SAMPLE DATA" label. These are presentation chrome only. Use the real OS status bar. Do not render
    "SAMPLE DATA".
12. **Do not alter the Nimbus logo.** Use the provided artwork as is: proportional scaling, recolour fill only.
13. **Sample content is placeholder**: Aarav Sharma, 22BCS045, NIT Hamirpur, Robotics Club, Drone Club, etc.
    Keep it in the mock data layer, never in widgets.
14. **Clubs have no points. Students do.** The club leaderboard ranks clubs without showing points.
    The student leaderboard shows points.
15. **Git rules are strict**: small commits, author `Ankur Gupta <ankurgupta.official17@gmail.com>`, no co-author
    lines, no tool or AI attribution anywhere (`07_GIT_RULES.md`).

## 4. Design bans (from the project's design rules)

No Inter, Poppins, DM Sans, Space Grotesk, Space Mono or Onest. No emoji. No fake stats. No onboarding carousel.
No gradients, shadows or rounded "card" styling beyond what Figma shows. The one gradient use is the pixel-medal
leaderboard bars (`02_DESIGN_SYSTEM.md`, section 8). Corners are square by default.

## 5. How to get exact values from Figma

You must look at the file, not guess. Options, best first:

1. Figma MCP / Dev Mode: open `https://www.figma.com/design/KsmQBVrtsRocn7JnLFsaLg/final-design`, select a frame, read
   sizes, positions, fills, strokes, text styles.
2. If you cannot open Figma, ask the project owner for PNG exports of each frame at 2x into
   `design/screens/<frame-name>.png`, and work from those plus this documentation.

Frame naming in Figma: `C10 / A / <Screen>` is the student app, light. `C10 / A (dark) / <Screen>` is student, dark.
`C10 / Admin / <Screen>` and `C10 / Admin (dark) / <Screen>` are the club admin app. Names are listed in
`03_SCREENS.md`.

## 6. Working loop (repeat for every task)

1. Open the next unchecked task in `06_TASKS.md`.
2. Open the matching Figma frames. Note sizes, colours, text, spacing.
3. Implement the smallest slice that completes the task.
4. Run `flutter analyze` and `flutter test`. Fix everything.
5. Compare against the Figma frame in both themes (use the dev state gallery, `05_ARCHITECTURE.md`).
6. Tick the task's checkbox in `06_TASKS.md`.
7. Commit (small, conventional message, correct author). Push.
8. Go to the next task. Do not batch several tasks into one commit.

## 7. Definition of done (whole project)

- Every frame listed in `03_SCREENS.md` is reachable in the app and matches Figma in both themes.
- Every prototype link in `04_MOTION_AND_FLOWS.md` works.
- Every animation in `04_MOTION_AND_FLOWS.md` works at the documented timing.
- `flutter analyze` has zero issues; `flutter test` passes; golden tests exist for the core components.
- `08_QA_CHECKLIST.md` is fully ticked.
- `git log` shows only small commits, all by `Ankur Gupta <ankurgupta.official17@gmail.com>`, no co-authors.

## 8. What not to do

- Do not add features that are not in Figma (settings pages, search that is not drawn, social features).
- Do not "improve" the design. Do not swap fonts, round corners, add shadows or change copy.
- Do not rewrite or reformat docs, except ticking checkboxes in `06_TASKS.md`.
- Do not commit generated build output, `.dart_tool/`, `build/`, keystores or secrets.
