import 'package:nimbus/data/mock/display_codes.dart';
import 'package:nimbus/data/mock/decode.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nimbus/data/models/app_data.dart';
import 'package:nimbus/data/models/models.dart';
import 'package:nimbus/data/repositories/contracts.dart';
import 'package:nimbus/data/mock/fixtures.dart';
import 'package:nimbus/data/mock/network.dart';
import 'package:nimbus/data/time.dart';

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
        FeedbackRepository,
        AdminRepository,
        BootstrapRepository {
  final codes = const DisplayCodes();

  // The supplied profile snapshot already includes the showcase receipt.
  Iterable<Event> get additions =>
      confirmed.where((id) => id != live.id).map(event);
  List<Attendance> get receipts => [
    for (final e in additions.toList().reversed)
      (at: DateTime(2025, 12, 20, 10, 42), name: e.title, venue: e.venue),
    ...historyItems,
    ...olderHistory,
  ];
  User get student {
    final attended = user.attended + additions.length;
    final points = attended * checkInPoints;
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
      (e) => e.day == live.day && e.status == Status.live,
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
  Future<Session> login() async {
    await network.delay();
    if (network.offline) throw StateError('Offline');
    return (
      email: demoSession.email,
      name: demoSession.name,
      admin: admin,
      club: demoSession.club,
      clubId: null,
    );
  }

  @override
  Future<void> logout() async {}

  @override
  Future<List<Event>> events(DateTime day) async {
    await network.delay();
    sync();
    if (sameDay(day, DateTime(2025, 12, 20))) return todayEvents;
    return [
      for (final a in receipts)
        if (sameDay(a.at, day))
          Event(
            a.name,
            a.name,
            clockLabel(a.at),
            a.venue,
            status: Status.attended,
            day: dayLabel(a.at),
          ),
      for (final e in managed)
        if (e.status != Status.draft && e.day == dayLabel(day)) e,
    ];
  }

  @override
  Future<List<LeaderEntry>> leaders(bool showClubs, {int offset = 0}) async {
    await network.delay();
    return (showClubs
            ? [for (final name in clubs) (name: name, points: 0)]
            : ranking)
        .skip(offset)
        .toList();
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
  Future<AppData> bootstrap() async {
    sync();
    return AppData(
      student: student,
      ranking: ranking,
      clubs: [for (final name in clubs) (name: name, points: 0)],
      history: receipts,
      managed: List.of(managed),
      events: [
        for (final e in [...todayEvents, ...schedule, planned.first])
          confirmed.contains(e.id) ? e.update(e.status, markedAt: clock) : e,
      ],
      confirmed: {...confirmed},
      pending: {...pending},
      feedback: await pendingFeedback(),
      updatedAt: DateTime(2025, 12, 20, 10, 42),
    );
  }

  @override
  Future<List<Event>> pendingFeedback() async => [
    for (final e in managed)
      if (e.status == Status.ended &&
          confirmed.contains(e.id) &&
          !feedback.containsKey(e.id))
        e,
  ];

  final feedback = <String, Feedback>{};
  @override
  Future<void> sendFeedback(String eventId, Feedback value) async =>
      feedback[eventId] = value;

  @override
  Future<List<Attendee>> guests(String eventId) async {
    await network.delay();
    return guestList;
  }

  @override
  Future<Event> saveEvent(Event event) async {
    if (event.id.isEmpty) {
      return saveEvent(event.withId('club-${managed.length}'));
    }
    final index = managed.indexWhere((e) => e.id == event.id);
    if (index < 0) {
      managed.insert(0, event);
    } else {
      managed[index] = event;
    }
    return event;
  }

  @override
  Future<void> extendEvent(Event event, String end) =>
      saveEvent(event.update(event.status, end: end));

  @override
  Future<void> closeEvent(String id, {required bool cancel}) async {
    final index = managed.indexWhere((e) => e.id == id);
    final closed = event(id).update(cancel ? Status.cancelled : Status.ended);
    if (index >= 0) managed[index] = closed;
  }

  @override
  Future<String> attendanceCsv(String eventId) async {
    await network.delay();
    return [
      'name,roll_number,marked_at',
      for (final a in guestList) '${a.name},${a.roll},${a.time}',
    ].join('\n');
  }
}
