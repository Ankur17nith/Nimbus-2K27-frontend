import 'package:nimbus/data/mock/display_codes.dart';
import 'package:nimbus/data/mock/decode.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nimbus/data/models/app_data.dart';
import 'package:nimbus/data/models/models.dart';
import 'package:nimbus/data/repositories/contracts.dart';
import 'package:nimbus/data/mock/fixtures.dart';
import 'package:nimbus/data/mock/network.dart';

final campusProvider = Provider((ref) => Campus());

/// One in-memory semester shared by student and club views.
class Campus
    implements
        CheckinRepository,
        AuthRepository,
        EventsRepository,
        LeaderboardRepository,
        ProfileRepository,
        AttendanceRepository,
        AdminRepository,
        BootstrapRepository {
  final codes = const DisplayCodes();

  // The supplied profile snapshot already includes the showcase receipt.
  Iterable<Event> get additions =>
      confirmed.where((id) => id != live.id).map(event);
  List<Attendance> get receipts => [
    for (final e in additions.toList().reversed)
      (name: e.title, day: e.day.toUpperCase(), time: clock, venue: e.venue),
    ...historyItems,
  ];
  User get student {
    final attended = user.attended + additions.length;
    final points = attended * 10;
    final rank =
        1 +
        students.where((s) => s.name != user.name && s.points > points).length;
    return (
      name: user.name,
      roll: user.roll,
      course: user.course,
      points: points,
      rank: rank,
      attended: attended,
      clubs: user.clubs,
    );
  }

  List<LeaderEntry> get ranking {
    final me = student;
    return [
      for (final entry in students)
        if (entry.name != me.name) entry,
      (name: me.name, points: me.points),
      ...nextStudents,
    ]..sort((a, b) => b.points.compareTo(a.points));
  }

  List<Event> get todayEvents {
    final upcoming = managed.where(
      (e) => e.day == today && e.status == Status.live,
    );
    return [
      schedule.first,
      ...upcoming,
      for (final e in schedule.skip(2).take(3))
        if (!upcoming.any((item) => item.id == e.id) &&
            event(e.id).status != Status.cancelled)
          e,
    ];
  }

  Event? simulation;

  @override
  Future<Checkin> scan(String id, String payload) async {
    final now = DateTime.now();
    if (network.mode == NetworkMode.failing) return Checkin.network;
    if (confirmed.contains(id) || pending.contains(id)) {
      return Checkin.already;
    }
    if (outcome == Checkin.queued) {
      pending.add(id);
      return outcome;
    }
    if (outcome != Checkin.success) return outcome;
    if (payload.isNotEmpty) {
      final status = decode(payload, id, now, codes.currentCode(id, now));
      if (status != Checkin.success) return status;
    }
    if (event(id).status != Status.live) {
      return Checkin.closed;
    }
    if (network.offline) {
      pending.add(id);
      return Checkin.queued;
    }
    confirmed.add(id);
    return Checkin.success;
  }

  void sync() {
    if (network.mode == NetworkMode.online) {
      confirmed.addAll(pending);
      pending.clear();
    }
  }

  final network = FakeNetwork();
  bool admin = false, allowed = false;
  Checkin outcome = Checkin.success;
  final confirmed = <String>{}, pending = <String>{};
  final managed = [
    live,
    schedule[2],
    schedule[3].update(Status.draft),
    schedule[4],
    ...planned,
    ...past,
  ];
  Event event(String id) => simulation?.id == id
      ? simulation!
      : managed
            .followedBy(schedule)
            .firstWhere((e) => e.id == id, orElse: () => live);
  @override
  Future<Session?> login(String email) async {
    await network.delay();
    if (network.offline || !email.endsWith('@nith.ac.in')) return null;
    return (email: email, admin: admin);
  }

  @override
  Future<List<Event>> events(int day) async {
    await network.delay();
    sync();
    if (day == 20) return todayEvents;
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
        : ranking;
  }

  @override
  Future<User> profile() async {
    await network.delay(first: false);
    return student;
  }

  @override
  Future<List<Attendance>> history() async {
    await network.delay();
    return receipts;
  }

  @override
  Future<AppData> bootstrap() async => AppData(
    student: student,
    ranking: ranking,
    clubs: [for (final name in clubs) (name: name, points: 0)],
    history: receipts,
    managed: List.of(managed),
    events: [...todayEvents, ...schedule],
    confirmed: {...confirmed},
    pending: {...pending},
  );

  @override
  Future<List<Attendee>> guests(String eventId) async {
    await network.delay();
    return guestList;
  }

  @override
  Future<Event> saveEvent(Event event) async {
    final index = managed.indexWhere((e) => e.id == event.id);
    if (index < 0) {
      managed.insert(0, event);
    } else {
      managed[index] = event;
    }
    return event;
  }

  @override
  Future<Event> extendEvent(String id, String end) async {
    final open = event(id);
    return saveEvent(open.update(open.status, end: end));
  }

  @override
  Future<Event> closeEvent(String id, {required bool cancel}) async {
    final index = managed.indexWhere((e) => e.id == id);
    final closed = event(id).update(cancel ? Status.cancelled : Status.ended);
    if (index >= 0) managed[index] = closed;
    return closed;
  }
}
