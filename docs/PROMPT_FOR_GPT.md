# Kickoff prompt (paste this to the coding agent)

You are building the Flutter/Dart **frontend** of the Nimbus app in this repository.

Figma (source of truth, build exactly this): https://www.figma.com/design/KsmQBVrtsRocn7JnLFsaLg/final-design?node-id=0-1
Repository: https://github.com/Ankur17nith/Nimbus-Frontend-2k27

Start by reading, in order: `README.md`, `AGENTS.md`, `docs/BUILD_GUIDE.md`, then docs 01 to 05, `docs/06_TASKS.md`, `docs/07_GIT_RULES.md`.
Then execute `docs/06_TASKS.md` from the first unchecked task, one task at a time.

Requirements:
1. The app must look and behave **exactly** like the Figma file: same colours (PAPER and CARBON themes), Courier Prime typography,
   spacing, receipt-paper look with jagged edges, medal leaderboard bars, every animation and loading/empty/offline/error state,
   and every prototype link. Open the Figma frames to read exact values. If docs and Figma differ, Figma wins.
2. Frontend only: use the mock data layer; no backend.
3. Commit rules (strict):
   - Make **small commits**: one logical change per commit, conventional commit messages.
   - Author and committer for every commit: `Ankur Gupta <ankurgupta.official17@gmail.com>`
     (`git config user.name "Ankur Gupta"` and `git config user.email "ankurgupta.official17@gmail.com"` before the first commit).
   - Do **not** add yourself as author, co-author or committer. No `Co-authored-by`, no `Signed-off-by`, no "Generated with" text,
     no mention of any AI or tool in commits, code, comments or docs.
   - Tick the finished task's checkbox in `docs/06_TASKS.md` in the same commit. Push to `main` after each task.
4. Run `flutter analyze` and `flutter test` before every push; both must pass.
5. Do not add features that are not in Figma. Do not change the logo. Do not use any font other than Courier Prime.

If you cannot open Figma, stop and ask the owner for PNG exports of the frames (2x) into `design/screens/`.
Report progress after each phase of `docs/06_TASKS.md` with: tasks completed, anything that deviates from Figma, and what is next.
