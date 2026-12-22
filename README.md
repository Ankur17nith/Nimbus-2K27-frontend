# Nimbus — Student Attendance App (Frontend)

**Be there. Get counted.** Nimbus is a campus events and attendance app for NIT Hamirpur students.
Students sign in with their college Google account, scan an event QR to mark attendance, earn points,
and climb the club and student leaderboards. Club admins create events and run a rotating (dynamic) QR.

This repository contains **only the Flutter (Dart) frontend**. There is no backend. All data comes from
a mock data layer that sits behind repository interfaces, so a real API can replace it later.

The look is a **thermal-receipt / paper-slip** aesthetic, set entirely in **Courier Prime**, in two themes:
**PAPER** (light) and **CARBON** (dark).

## Source of truth

| What | Where |
|---|---|
| Visual design, every screen, every state | Figma file `KsmQBVrtsRocn7JnLFsaLg` ("final design"), page "Page 1" |
| What to build, in what order, how | `docs/BUILD_GUIDE.md` (start here) |
| Task list with checkboxes | `docs/06_TASKS.md` |

The app must be a **pixel-faithful** copy of the Figma file: same colours, type, spacing, animations,
loading states, empty states, offline states and prototype flows. If this repo's docs and Figma disagree
on a visual detail, **Figma wins**.

## Documentation map

| File | Contents |
|---|---|
| `docs/BUILD_GUIDE.md` | Master guide: rules, workflow, reading order |
| `docs/01_PRODUCT_AND_MVP.md` | Product, users, scope, MVP tiers |
| `docs/02_DESIGN_SYSTEM.md` | Colours (both themes), type, components, receipt paper, medal bars |
| `docs/03_SCREENS.md` | All screens and their states mapped to Figma frames and Flutter files |
| `docs/04_MOTION_AND_FLOWS.md` | Every animation, timing and navigation link from the Figma prototype |
| `docs/05_ARCHITECTURE.md` | Flutter project structure, packages, state, routing, mock data |
| `docs/06_TASKS.md` | The full ordered task list, with commit suggestions |
| `docs/07_GIT_RULES.md` | Commit and author rules (strict) |
| `docs/08_QA_CHECKLIST.md` | Final acceptance checklist against Figma |
| `docs/PROMPT_FOR_GPT.md` | Ready-to-paste kickoff prompt for the coding agent |
| `AGENTS.md` | Short standing instructions for any coding agent |

## Tech

Flutter (stable channel, 3.x) and Dart 3 with sound null safety. Target: Android and iOS phones, portrait only.
Design canvas is 390 x 844 logical pixels.

## Run

```bash
flutter pub get
flutter run
flutter analyze
flutter test
```
