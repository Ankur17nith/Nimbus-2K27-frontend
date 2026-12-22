# 01 — Product and MVP

## Product

**Nimbus**: tagline **"BE THERE. GET COUNTED."** (line under the wordmark: "NIT HAMIRPUR · STUDENT ATTENDANCE").
Audience: NIT Hamirpur students (Gen-Z) and club admins (volunteers who run events).

Core loop:
1. A club publishes an event. At the venue, a screen shows a **dynamic QR** that changes every 30 seconds.
2. A student opens Nimbus, taps **MARK ATTENDANCE**, scans the QR, and gets a **check-in pass** (a printed receipt).
3. Attendance earns **+10 points** per event for the student. Clubs have no points.
4. Students climb the **student leaderboard**. Clubs are ranked on a **club leaderboard** (no points shown).

Rules visible in the UI:
- Only `@nith.ac.in` Google accounts can sign in. Personal accounts see the "Not eligible" screen.
- Check-in is only possible inside the event's window; otherwise "Check-in closed".
- A code can be wrong, expired, for another event, or already used ("Already checked in").
- Offline scans are saved and retried ("PENDING SYNC", "Scan saved. Retrying when online.").

## Roles

- **Student**: Events, Event details, QR scanner, Check-in pass, Leaderboard (clubs/students), Profile, Attendance history.
- **Club admin**: Desk, Events (upcoming/live/past), New event, Event published, Manage live event,
  End/Cancel confirm, Dynamic QR (and projector view), Attendees list.
  An admin is also a student; the admin Profile tab opens the student Profile.

## MVP definition (frontend)

### MVP-1 — Student app (must ship first)
Launch, Sign-in (+ loading, success, offline, not eligible), Events (day strip, live/upcoming list, all states),
Event details (live, attended, loading), Camera permission primer, QR scanner (+ torch, camera blocked, locked,
all failure sheets, saved offline, network failure), Check-in pass, Already checked in, Leaderboard
(Clubs and Students, all states, animated bars), Profile (theme switch, log out), Attendance history (all states),
both themes, bottom tab bar, receipt paper, shimmer loading, mock data layer.

### MVP-2 — Club admin app
Admin Desk, Events (upcoming, live, past with load more, empty, loading), New event form (with typing/focus states),
Event published, Manage live event, End event confirm, Cancel event confirm, Event ended, Dynamic QR
(fresh, almost expired, refreshing, offline), Projector view, Attendees (list, loading more, loading, empty), Export CSV action (UI only).

### MVP-3 — Polish and hardening
Golden tests for components, widget tests for each screen state, accessibility labels, performance profiling,
splash/launcher icons from the Nimbus logo, README screenshots.

### Explicitly out of scope
Real backend or API, real Google OAuth, push notifications, analytics, payments, web or tablet layouts,
landscape orientation, localisation beyond English.

## Mock data (the only data source for now)

Keep every string below inside `lib/data/mock/`. Values are placeholders.

- Current user: Aarav Sharma, roll no. 22BCS045, B.Tech CSE, 5th semester. 380 points, rank #12, 38 events attended
  out of 52. "5 pts to #11". Clubs: Drone Club (rank #9), Programming Club (rank #2).
- Today: Sat 20 Dec. Day strip MON 15 … SUN 21. Time shown 10:42 AM.
- Events (Sat 20 Dec): 9:00 Inauguration Ceremony (Main Auditorium, attended); 10:30 Project Showcase (Main Ground,
  Robotics Club, live, open until 12:30 PM); 12:30 Hackathon Demo Round (CS Block Lab 2); 2:00 Drone Flight Demo
  (Sports Ground, Drone Club, 6-session series); 4:30 Circuit Design Contest (EC Block Hall 1). "5 EVENTS · SUBTOTAL +30 PTS".
- Student leaderboard: Meera K. 560, Rohan T. 545, Ishita B. 530, Kabir S. 515, Ananya R. 498, Dev P. 470,
  Sana M. 455, Arjun N. 430, … (continue to rank 12 = Aarav Sharma 380).
- Club leaderboard order: Robotics Club (1st), Programming Club (2nd), Electronics Society (3rd), then rows 4–10
  including Literary Society and Quiz Club. No points.
- Admin club: Robotics Club. Live event Project Showcase: 62 checked in, 80 expected, code `7F3A-17`,
  window closes 12:30 PM.
- Attendees: Aarav Sharma 22BCS045, Meera K. 22BEC012, Rohan T. 23BCS101, Ishita B. 22BME077, Kabir S. 23BEE020,
  Ananya R. 22BCS118, Dev P. 22BEC064 ("Showing 7 of 62", "LOAD NEXT 20").
