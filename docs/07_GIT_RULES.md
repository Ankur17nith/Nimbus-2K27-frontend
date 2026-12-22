# 07 — Git Rules (strict)

## Identity

Every commit has **author and committer** `Ankur Gupta <ankurgupta.official17@gmail.com>`.

Set this before the first commit, in this repository only:

```bash
git config user.name  "Ankur Gupta"
git config user.email "ankurgupta.official17@gmail.com"
```

If your environment overrides identity, also export:

```bash
export GIT_AUTHOR_NAME="Ankur Gupta"   GIT_AUTHOR_EMAIL="ankurgupta.official17@gmail.com"
export GIT_COMMITTER_NAME="Ankur Gupta" GIT_COMMITTER_EMAIL="ankurgupta.official17@gmail.com"
```

Verify after every few commits:

```bash
git log --format='%h | author: %an <%ae> | committer: %cn <%ce>' -10
```

Every line must show the identity above, twice. If not, fix it (`git rebase -r --exec 'git commit --amend --no-edit --reset-author' <base>`)
before pushing.

## Forbidden in commits, code, comments, docs, PR text

- `Co-authored-by:` lines of any kind.
- `Signed-off-by:` lines, `Reviewed-by:`, `Generated with ...`, `Claude`, `ChatGPT`, `GPT`, `Codex`, `AI`, `assistant`, or any bot/tool name.
- Emoji.
- Merge commits created by tooling with another identity. Rebase instead.

## Commit size and shape

- **Small commits.** One logical change each: one component, one screen state, one animation, one fix. A good commit touches 1–6 files
  and is under roughly 250 changed lines (generated/asset files excepted). If you wrote "and" in the message, split it.
- The tree must build after every commit (`flutter analyze` clean). Tests for a thing go in the same commit as the thing.
- Tick the task checkbox in `docs/06_TASKS.md` in the same commit that finishes the task.
- Do not squash everything at the end. History should read like a build log.

## Message format

Conventional Commits, imperative mood, lower-case type, no trailing period, subject ≤ 72 chars:

```
<type>(<scope>): <what changed>
```

Types: `feat`, `fix`, `style`, `refactor`, `test`, `docs`, `chore`, `build`, `perf`.
Scopes: `core`, `theme`, `receipt`, `events`, `scanner`, `checkin`, `leaderboard`, `profile`, `history`, `auth`, `admin`, `motion`, `data`, `router`, `dev`.

Examples:

```
chore(build): create flutter project and set android/ios app id
feat(theme): add paper and carbon colour tokens
feat(receipt): draw jagged top and bottom edge path
feat(leaderboard): animate podium bars rising from zero
fix(profile): keep tab bar fixed while content scrolls
test(receipt): add golden for light and dark paper
```

Optional body: why, not what, wrapped at 72 columns. No trailers.

## Branching and pushing

- Work on `main` unless the owner asks for branches. Push after each completed task: `git push origin main`.
- Never force-push `main`. Never rewrite pushed history.
- Do not commit: `build/`, `.dart_tool/`, `.idea/`, `*.iml`, `local.properties`, keystores, `.env`, `ios/Pods/`, `*.log`.
- Binary assets (fonts, logo) are committed once, in their own commit.
