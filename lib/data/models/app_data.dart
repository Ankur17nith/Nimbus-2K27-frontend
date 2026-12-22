import 'package:nimbus/data/models/models.dart';

/// Everything the tabs read without waiting: the signed-in student, both
/// boards, the history, today's events and the events a club manages.
class AppData {
  const AppData({
    required this.student,
    this.ranking = const [],
    this.clubs = const [],
    this.history = const [],
    this.managed = const [],
    this.events = const [],
    this.confirmed = const {},
    this.pending = const {},
  });

  static const empty = AppData(
    student: (
      name: '',
      roll: '',
      course: '',
      points: 0,
      rank: 0,
      attended: 0,
      clubs: [],
    ),
  );

  final User student;

  /// Students, best first.
  final List<LeaderEntry> ranking;

  /// Clubs, best first.
  final List<LeaderEntry> clubs;
  final List<Attendance> history;

  /// Events the signed-in club admin manages.
  final List<Event> managed;

  /// Events the student side can open or scan, today's and upcoming.
  final List<Event> events;

  /// Ids of events with a confirmed check-in, and of check-ins still waiting
  /// to sync.
  final Set<String> confirmed, pending;

  /// Looks an event up by id in everything this snapshot holds.
  Event? find(String id) {
    for (final e in [...managed, ...events]) {
      if (e.id == id) return e;
    }
    return null;
  }
}
