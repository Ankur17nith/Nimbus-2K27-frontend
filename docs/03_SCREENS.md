# 03 — Screens and States

Figma file `KsmQBVrtsRocn7JnLFsaLg`, page "Page 1". Naming: light = `C10 / A / <name>` (student) and
`C10 / Admin / <name>`; dark = `C10 / A (dark) / <name>` and `C10 / Admin (dark) / <name>`.
Light and dark frames are identical in layout and differ only by theme tokens. **Build each screen once and
theme it.** Do not build separate dark screens. Node ids below are the **light** frames.

State rule: each row is one Flutter screen plus the listed visual states. States are driven by a view-state
(`loading | loaded | empty | offline | error | loadingMore`) from the controller, so the dev state gallery can force any of them.

Frame size is 390 x 844. Skip the fake status bar and "SAMPLE DATA" in every frame (see BUILD_GUIDE rule 11).

## Student app

### 1. Launch  (`lib/features/launch/`)
- `5:33` Launch · logo centred: bg `bg`, a receipt (310 x 740 at x=40,y=64) with the logo (84 x 94) centred, wordline
  `NIMBUS` below it, tagline `BE THERE. GET COUNTED.`, `NIT HAMIRPUR · STUDENT ATTENDANCE`, footer `TXN 0001 · PRINTING...`.
- `5:93` Launch · logo enlarged: the logo has scaled up (Smart Animate). Then dissolve to Sign-in.

### 2. Sign-in  (`features/auth/`)
- `5:105` Sign-in. Receipt slip (350 x 724 at x=20,y=60). Logo (96 x 108), `NO. 0000 / SAT 20 DEC / 10:42 AM` (right-aligned),
  hairline, headline `BE THERE. / GET COUNTED.`, helper `Use your @nith.ac.in Google account.`, leader lines
  (`1x SIGN-IN ..... FREE`, `EVERY EVENT ..... +10 PTS`, `EXCUSES ..... 0`), `Continue with Google` button,
  note `Only NIT Hamirpur student accounts can sign in.`, footer `TXN 0000 · NO SHOW, NO POINTS.`, `*** KEEP THIS SLIP ***`.
- States: `5:5103` loading (button text `SIGNING IN …`, line `[#####-----]  CHECKING @NITH.AC.IN`), `5:5184` loading 2
  (progress advances), `5:5265` success, `5:5346` offline, `5:1590` Not eligible (`NOT ELIGIBLE`,
  `THAT / ACCOUNT / ISN'T / SUPPORTED.`, account email row, `TRY ANOTHER ACCOUNT`, help-desk line, footer `TXN 0000 · REJECTED`).

### 3. Events — home tab  (`features/events/`)
- `5:191` Events. Header `EVENTS` (36 bold) with monogram square (`AS`) top right (opens Profile). `DayStrip` MON 15 … SUN 21
  (today SAT 20 selected). List of `EventRow`s with status: ATTENDED, `HAPPENING NOW` (+ `MARK ATTENDANCE` button, "Open until 12:30 PM"),
  upcoming (`+10`). Footer receipt lines: `5 EVENTS`, `SUBTOTAL ....... +30 PTS`, `NIMBUS FEST`, `LIVE` chip. Fixed `TabBar`.
- States: `5:2139` two live (two MARK ATTENDANCE buttons), `5:2235` after check-in (`view pass` link), `5:2330`/`5:2412`
  loading 1/2, `5:2494` pending sync, `5:1409` empty day (`go there` link back to Sat 20), `5:1479` offline (banner
  `You're offline. / Showing saved events.` with `RETRY`, `PENDING SYNC` section, `SAVED · TODAY` section, footer
  `Saved 10:31 AM. Live status unavailable offline.`), `5:7539` many events (9 events; the paper grows and scrolls).

### 4. Event details  (`features/events/details/`)
- `5:287` Event details: `BACK`, club label (`DRONE CLUB`), title `DRONE FLIGHT / DEMO` (large), `WHEN`, `WHERE`, description,
  `ATTENDANCE +10 PTS` with `OPENS IN 2H 15M`, `SERIES SCHEDULE 6 SESSIONS` with SESSION 1–6 rows (dates, `✓ ATTENDED` / `UPCOMING`),
  `ATTENDED 4 OF 4 SO FAR`, `TXN 0038`, `TODAY` marker. Scrolls.
- States: `5:2590` live, `5:2696` attended, `5:2799`/`5:7067` loading 1/2.

### 5. Camera permission primer and QR scanner  (`features/scanner/`)
- `5:1681` Camera permission primer: `ONE-TIME ASK`, `ALLOW / CAMERA.`, body, rows `SCANS QR CODES YES / RECORDS VIDEO NO /
  SAVES PHOTOS NO`, buttons `ALLOW CAMERA`, `NOT NOW`, help line. Tab bar visible. Shown before the first camera request.
- `5:2894` Camera blocked (permission denied): same shape with blocked copy and `ALLOW CAMERA` re-ask.
- `5:391` QR scanner: full-bleed dark (`cameraBg`), top title `SCAN TO CHECK IN`, event caption
  `PROJECT SHOWCASE · ROBOTICS CLUB`, viewfinder (280 x 300) with corner brackets, instruction
  `Point at the event's QR. It scans on its own.`, bottom panel: `TORCH`, `CAN'T SCAN? ASK A VOLUNTEER`, `Help desk, Main Auditorium lobby`, close `X`.
- States: `5:2947` torch on, `5:1822` locked (scan recognised: frame locks, then goes to Check-in pass),
  failure sheets (straight-edge bottom sheet over the dimmed scanner): `5:515`/`5:3071` Invalid code
  (`ERR 0410 · EXPIRED CODE`, `REJECTED.`, `THIS CODE / HAS EXPIRED.`), `5:3189` Wrong event, `5:3307` Check-in closed;
  buttons `SCAN AGAIN`, `CLOSE`. `5:1548` Scanner · network failure (`try again`, `done`). `5:3425` Scanner · saved offline.
- Dev-only affordance: the scanner shows a "simulate fail" caption in the prototype; in code expose it in the dev gallery,
  and let a debug flag choose success / failure outcomes for the mock scanner. Real camera scanning uses `mobile_scanner`
  and decodes the mock QR payload format (`05_ARCHITECTURE.md`).

### 6. Check-in pass  (`features/checkin/`)
- `5:633` Check-in pass (`PAID IN ATTENDANCE`): `DONE`, `View attendance`, `Checked in.`, date/time/venue lines,
  event title `PROJECT / SHOWCASE`, stamp `CHECKED IN.`, `POINTS EARNED +10`, `SEMESTER TOTAL 380`, `RANK #12`, `ATTENDED 38`,
  `NEXT RANK #11 NEEDS 5 MORE POINTS`, footer `TXN 0038 · KEEP THIS SLIP`. The receipt "prints in" (`04_MOTION_AND_FLOWS.md`).
- `5:1944` enter state (receipt offscreen/collapsed). `5:1783` Already checked in (sheet).

### 7. Leaderboard tab  (`features/leaderboard/`)
- `5:919` Students, `5:789` Clubs. Title `LEADERBOARD`, sub-line `Semester 5 · Updated 10:42 AM · Points from event attendance`,
  segmented toggle `CLUBS | STUDENTS`, podium (section 8 of design system), list rows, own row `Aarav Sharma · #12 · 380 PTS`
  with `5 pts to #11`, footer `TXN 0042`, `*** THANKS FOR SHOWING UP ***`.
- Students states: `5:3887` in a club, `5:4026` no club, `5:4165` not ranked yet, `5:4302` offline, `5:4442` load more
  (`SHOW NEXT 10`), `5:4544` loading more, `5:4646`/`5:7161` loading 1/2, `5:7400` enter (bars at 0 height).
- Clubs states: `5:3544`/`5:3667` loading 1/2, `5:3791` empty (`see this week's events` link), `5:15693` enter.
- Clubs list has rows 4–10 and no points anywhere. No "own club" card, no "You're not in a club" box.

### 8. Profile tab  (`features/profile/`)
- `5:1058` Profile: title `PROFILE`, `STUDENT PASS` card (name `AARAV / SHARMA`, `B.Tech CSE · 5th semester`, `Roll no. 22BCS045`,
  logo inside the pass bottom right at 0.8 scale, barcode — white in dark theme), `POINTS 380`, `RANK #12`, `ATTENDED 38`,
  `TXN 0038`, `NEXT RANK / 5 points to reach #11`, `CLUBS` list (Drone Club #9, Programming Club #2), `RECENT ATTENDANCE`
  (3 items with +10) with `See all 38 >`, then below the fold: `THEME` row (`PAPER | CARBON` selector) and `LOG OUT`.
  **The page scrolls vertically; only the tab bar is fixed.** No semester-progress or workshop-in-progress blocks.
- `5:7660` Profile · switching to carbon (selector animating). Dark counterpart `5:8988` switching to paper.
- `5:1734` Log out confirmation (straight bottom sheet: `LOG OUT`, `CANCEL`).

### 9. Attendance history  (`features/history/`)
- `5:1177` Attendance history: `BACK`, `ATTENDANCE`, `38 out of 52 events · 380 points`, month group `DECEMBER 5 EVENTS · +50 PTS`,
  date headers (`SAT 20 DEC`) with entries (title, `10:42 AM · Main Ground`, `+10`), footer `Missed it? There's always the next one.`
  No filter chips. The list fills the page; no vacant gap.
- States: `5:4771` empty (`see today's events` link), `5:4796`/`5:4844` loading 1/2, `5:4892` offline,
  `5:4961` load more (`LOAD OLDER EVENTS`), `5:5032` loading more.

## Club admin app (MVP-2)  (`features/admin/`)

Bottom tab bar on Desk/Events/Attendees screens: `EVENTS`, `DESK` and `PROFILE`. This replaces the `REPORTS` tab in Figma.
An upcoming event opens `EDIT EVENT` with its details filled in: `SAVE CHANGES`, plus `PUBLISH EVENT` for a draft.

- `5:5428` Desk: header `CLUB DESK · ROBOTICS CLUB`, `DESK`, `Sat 20 Dec · 3 events this week`, `ADMIN` sticker, stats
  (`148 CHECK-INS`, `3 EVENTS`, `62 LIVE NOW`), live event card (`LIVE`, `Project Showcase`, venue/time, `checked in`, buttons
  `SHOW QR`, `END EVENT`), `UPCOMING` list (`PUBLISHED` / `DRAFT` chips), `+ NEW EVENT`, footer `*** CLUB DESK · ROBOTICS CLUB ***`.
- Events: `5:5505` upcoming, `5:5564` live, `5:5607` past with load more, `5:5670` empty, `5:5711`/`5:7285` loading 1/2.
- `5:5770` New event: `BACK`, `NEW EVENT`, `Robotics Club · it goes live when you publish`, fields `EVENT TITLE`, `VENUE` (dropdown `⌄`),
  `DATE`, `TIME`, `POINTS PER CHECK-IN +10 FIXED`, `PUBLISH EVENT`, `SAVE DRAFT`. No category and no check-in-window fields.
  Typing states `5:7779` title, `5:7825` venue, `5:7871` date, `5:7917` time (focused field: accent border + caret).
- `5:5815` Event published (`SHOW DYNAMIC QR`, `BACK TO DESK`). `5:5857` Manage live (`62 CHECKED IN`, `62 OF 80 EXPECTED`,
  `CLOSES 12:30 PM · 1H 12M`, buttons `SHOW DYNAMIC QR`, `EXTEND WINDOW`, `END EVENT`, `LATEST CHECK-INS`, `VIEW ALL 62 ATTENDEES ›`).
- `5:5915` End event · confirm (`END EVENT`, `KEEP IT OPEN`). `5:5984` Cancel event · confirm (`KEEP EVENT`). `5:6053` Event ended
  (`BACK TO DESK`, `export attendance (csv)`).
- Dynamic QR: `5:6100` fresh (`PROJECT SHOWCASE · DYNAMIC QR`, `CODE 7F3A-17`, `REFRESHES IN 0:24`, `62 CHECKED IN`, `80 EXPECTED`,
  `Code changes every 30 seconds. Screenshots stop working.`, `SHOW ON PROJECTOR`, `CLOSE`), `5:6281` almost expired, `5:6465` refreshing,
  `5:6494` offline (`TRY AGAIN`, `CLOSE`), `5:6673` projector view (large QR on dark).
- Attendees: `5:6848` list (`Search name or roll no.`, rows with avatar letter, name, roll no., time; `Showing 7 of 62`, `LOAD NEXT 20`,
  `EXPORT CSV`), `5:6916` loading more, `5:6984`/`5:7343` loading, `5:7040` empty (`show dynamic qr` link).
- Confirm sheets and QR screens use `cameraBg` (dark) in both themes.

## Frame-to-route table (go_router)

| Route | Screen |
|---|---|
| `/launch` | Launch |
| `/sign-in` | Sign-in (+states) |
| `/events` | Events |
| `/events/:id` | Event details |
| `/scan` | Scanner (+primer, failure sheets) |
| `/checkin/:eventId` | Check-in pass |
| `/leaderboard` | Leaderboard (`?tab=students|clubs`) |
| `/profile` | Profile |
| `/history` | Attendance history |
| `/admin/desk`, `/admin/events`, `/admin/events/new`, `/admin/events/:id`, `/admin/events/:id/qr`, `/admin/events/:id/attendees` | Admin |
| `/dev/states` | Debug-only state gallery (`kDebugMode`) |
