# 05 — Architecture

## Stack

- Flutter stable 3.x, Dart 3 (sound null safety, records/patterns allowed, `final class`/`sealed class` where useful).
- State: **flutter_riverpod** (`Notifier`/`AsyncNotifier`, no codegen).
- Routing: **go_router**.
- QR render: **qr_flutter**. QR scan: **mobile_scanner**.
- Dates/format: **intl**. Persistence: **shared_preferences** (theme, signed-in flag, dev flags).
- Tests: `flutter_test`; goldens with `matchesGoldenFile` (use `alchemist` only if needed). Lints: `flutter_lints` with the
  extra rules in `analysis_options.yaml` (`prefer_const_constructors`, `always_use_package_imports`, `avoid_print`, `unawaited_futures`).
- No code generation (no freezed/json_serializable/build_runner) to keep the project simple; write plain immutable classes.
- No other UI packages (no Material theming kits, no icon packs). Icons are drawn as `CustomPainter` or SVG-free paths to match Figma;
  if a vector asset is exported from Figma, use `flutter_svg`.

## Folder structure

```
lib/
  main.dart                  // ProviderScope, orientation lock, runApp
  app.dart                   // MaterialApp.router, theme from provider
  core/
    theme/                   // tokens (paper, carbon), text styles, NimbusTheme ThemeExtension
    motion/                  // durations, curves, transitions, shimmer controller
    widgets/                 // ReceiptPaper, buttons, chips, fields, TabBar, skeletons, leader line, dividers
    paint/                   // jagged path generator, medal gradients, icons
    utils/                   // formatters, clock
  data/
    models/                  // User, Event, Club, LeaderEntry, Attendance, Checkin, Attendee ...
    repositories/            // abstract interfaces
    mock/                    // mock implementations + fixtures + FakeNetwork (latency, offline switch)
  features/
    launch/  auth/  events/  scanner/  checkin/  leaderboard/  profile/  history/  admin/
      <feature>/
        <feature>_screen.dart
        <feature>_controller.dart      // Notifier + state
        widgets/
  router/
    app_router.dart          // routes, redirects (signed-out → sign-in)
  dev/
    state_gallery.dart       // /dev/states, debug builds only
assets/
  fonts/ CourierPrime-Regular.ttf CourierPrime-Bold.ttf
  images/ nimbus_logo.* (export from Figma as provided; do not redraw)
test/
  goldens/  features/  core/
```

## Data layer

Repositories (abstract): `AuthRepository`, `EventsRepository`, `CheckinRepository`, `LeaderboardRepository`,
`ProfileRepository`, `AttendanceRepository`, `AdminRepository`, `QrRepository`.
Each has a mock implementation that reads fixtures and passes every call through `FakeNetwork.delay()`:

- `FakeNetwork` has `latency` (default ~1.4 s for first loads, 0.6 s otherwise), and a mode `online | offline | failing`.
- Offline mode makes reads return cached "saved" data with a stale timestamp and writes return `queued` (→ `PENDING SYNC`).
- Controllers expose `ViewState<T>`: `loading`, `data`, `empty`, `offline(data?)`, `error`, `loadingMore(data)`.

QR payload (mock): `nimbus://checkin?e=<eventId>&c=<code>&t=<epochSeconds>`. Valid if `c` equals the current rotating code for
`e` and not older than 30 s. Errors map to the failure sheets: `expired` (ERR 0410), `wrongEvent`, `closed`, `alreadyCheckedIn`, `network`.

## Theme

`NimbusTheme` is a `ThemeExtension` holding all tokens. `ThemeMode` is stored in a provider (`paper` / `carbon`); `MaterialApp`
gets both themes but we always pick explicitly (no system follow) because the Profile selector is authoritative.
Widgets use `context.nimbus.ink`, never `Colors.*`. Disable Material ink splashes and elevation (`splashFactory: NoSplash`).

## Dev state gallery

`/dev/states` (debug builds only) lists every screen state from `03_SCREENS.md` as a tile. Tapping opens the screen in that state
(forces `ViewState`) so each can be compared side by side with its Figma frame in both themes. Also exposes the `FakeNetwork` mode,
a theme switch, and the scanner outcome selector (success / invalid / wrong event / closed / already / network). Keep it out of release.

## Conventions

- One widget per file when > 80 lines. Private widgets stay in the same file.
- `const` wherever possible. No business logic in `build`.
- Public APIs documented with `///` one-liners. No commented-out code. No `print`.
- File names `snake_case.dart`; classes `UpperCamelCase`.
- No magic numbers for layout inside screens when they are shared: promote to `Spacing`/`Sizes` constants. One-off Figma values may stay
  inline with a short comment giving the Figma frame (e.g. `// Figma: Events 5:191`).
- Accessibility: `Semantics` labels on buttons, tab items, QR, leaderboard rows; min tap target 44 x 44 even when the visual is smaller.
