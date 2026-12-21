import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nimbus/data/models/models.dart';
import 'package:nimbus/data/repositories/contracts.dart';
import 'package:nimbus/data/mock/fixtures.dart';
import 'package:nimbus/data/mock/network.dart';

final campusProvider = Provider((ref) => Campus());

/// One in-memory semester shared by student and club views.
class Campus
    implements
        AuthRepository,
        EventsRepository,
        LeaderboardRepository,
        ProfileRepository,
        AttendanceRepository,
        AdminRepository {
  final network = FakeNetwork();
  bool admin = false, allowed = false;
  Checkin outcome = Checkin.success;
  final confirmed = <String>{}, pending = <String>{};
  final managed = [
    live,
    schedule[2],
    schedule[3].update(Status.draft),
    schedule[4],
  ];
  Event event(String id) => managed
      .followedBy(schedule)
      .firstWhere((e) => e.id == id, orElse: () => live);
  @override
  Future<bool> login(String email) async {
    await network.delay();
    return !network.offline && email.endsWith('@nith.ac.in');
  }

  @override
  Future<List<Event>> events(int day) async {
    await network.delay();
    if (day == 20) return schedule.take(5).toList();
    return [
      for (final a in historyItems)
        if (a.day.contains(' $day '))
          Event(
            a.name,
            a.name,
            a.time,
            a.venue,
            status: Status.attended,
            day: a.day,
          ),
    ];
  }

  @override
  Future<List<LeaderEntry>> leaders(bool showClubs) async {
    await network.delay();
    return showClubs
        ? [for (final name in clubs) (name: name, points: 0)]
        : students;
  }

  @override
  Future<User> profile() async {
    await network.delay(first: false);
    return user;
  }

  @override
  Future<List<Attendance>> history() async {
    await network.delay();
    return historyItems;
  }

  @override
  Future<List<Attendee>> guests() async {
    await network.delay();
    return checkedIn;
  }
}
