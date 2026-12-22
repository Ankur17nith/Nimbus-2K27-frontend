typedef Club = ({String name, int rank});
typedef User = ({
  String name,
  String roll,
  String course,
  int points,
  int rank,
  int attended,
  List<Club> clubs,
});
typedef LeaderEntry = ({String name, int points});
typedef Attendance = ({String day, String name, String time, String venue});
typedef Attendee = ({String name, String roll, String time});

/// Who signed in. The backend decides [admin]; the app never guesses it.
typedef Session = ({String email, bool admin});

enum Checkin {
  success,
  invalid,
  expired,
  wrongEvent,
  closed,
  already,
  network,
  queued,
}

enum Status { attended, live, upcoming, draft, ended, cancelled }

class Event {
  const Event(
    this.id,
    this.title,
    this.time,
    this.venue, {
    this.status = Status.upcoming,
    this.club = '',
    this.day = 'Sat 20 Dec',
    this.sessions = const [],
    this.description = '',
    this.end = '12:30 PM',
  });
  final String id, title, time, venue, club, day, description, end;
  final Status status;
  final List<String> sessions;
  Event update(Status status, {String? end}) => Event(
    id,
    title,
    time,
    venue,
    status: status,
    club: club,
    day: day,
    description: description,
    sessions: sessions,
    end: end ?? this.end,
  );
}
