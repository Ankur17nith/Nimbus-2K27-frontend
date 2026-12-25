import 'package:nimbus/data/api/client.dart';
import 'package:nimbus/data/models/app_data.dart';
import 'package:nimbus/data/models/models.dart';
import 'package:nimbus/data/repositories/contracts.dart';
import 'package:nimbus/data/time.dart';

/// Reads and writes everything except sign-in and QR codes through the API.
class ApiRepository
    implements
        CheckinRepository,
        EventsRepository,
        LeaderboardRepository,
        ProfileRepository,
        AttendanceRepository,
        FeedbackRepository,
        AdminRepository,
        BootstrapRepository {
  ApiRepository(this.api);
  final ApiClient api;

  static List<Json> _items(Json data) => (data['items'] as List).cast<Json>();
  static DateTime _time(Object? value) =>
      DateTime.parse(value! as String).toLocal();
  static Tier _tier(Object? name) =>
      Tier.values.asNameMap()[name] ?? Tier.standard;

  static Event _event(Json e, Status status, {DateTime? markedAt}) =>
      Event.dated(
        e['id'] as String,
        e['title'] as String,
        e['venue'] as String? ?? '',
        startsAt: _time(e['startTime']),
        endsAt: _time(e['endTime']),
        status: status,
        club: (e['club'] as Json?)?['name'] as String? ?? '',
        description: e['description'] as String? ?? '',
        markedAt: markedAt == null ? null : clockLabel(markedAt),
        count: e['attendanceCount'] as int? ?? 0,
        tier: _tier(e['pointTier']),
      );

  Future<List<Event>>? _loading;

  /// Every published event. Calls made at the same time share one request.
  Future<List<Event>> _events() =>
      _loading ??= _loadEvents().whenComplete(() => _loading = null);

  Future<List<Event>> _loadEvents() async {
    final events = <Event>[];
    String? cursor;
    do {
      final data = await api.get(
        '/events?status=all&sort=asc&limit=50'
        '${cursor == null ? '' : '&cursor=${Uri.encodeQueryComponent(cursor)}'}',
      );
      for (final e in _items(data)) {
        final marked = (e['attendance'] as Json)['markedAt'];
        events.add(
          _event(e, switch (e['displayStatus']) {
            'active' => Status.live,
            'completed' => marked == null ? Status.ended : Status.attended,
            'cancelled' => Status.cancelled,
            _ => Status.upcoming,
          }, markedAt: marked == null ? null : _time(marked)),
        );
      }
      cursor = (data['pagination'] as Json)['nextCursor'] as String?;
    } while (cursor != null);
    return events;
  }

  @override
  Future<List<Event>> events(DateTime day) async => [
    for (final e in await _events())
      if (sameDay(e.startsAt!, day)) e,
  ];

  Future<List<Event>> _managed() async {
    final data = await api.get('/events/manage');
    // The phone's clock may be wrong, so the server says what time it is.
    final now = _time(data['serverTime']);
    return [
      for (final e in _items(data))
        _event(e, switch (e['status']) {
          'draft' => Status.draft,
          'cancelled' => Status.cancelled,
          _ when now.isBefore(_time(e['startTime'])) => Status.upcoming,
          _ when now.isAfter(_time(e['endTime'])) => Status.ended,
          _ => Status.live,
        }),
    ];
  }

  static LeaderEntry _leader(Json e) =>
      (name: e['name'] as String, points: e['totalPoints'] as int? ?? 0);

  Future<Json> _board(String name, [int offset = 0]) =>
      api.get('/leaderboards/$name?limit=100&offset=$offset');

  @override
  Future<List<LeaderEntry>> leaders(bool clubs, {int offset = 0}) async =>
      _items(
        await _board(clubs ? 'clubs' : 'students', offset),
      ).map(_leader).toList();

  static Attendance _record(Json a) {
    final event = a['event'] as Json;
    return (
      at: _time(a['markedAt']),
      name: event['title'] as String,
      venue: event['venue'] as String? ?? '',
    );
  }

  static List<Attendance> _records(Json profile) =>
      _items(profile['attendance'] as Json).map(_record).toList();

  static User _user(Json p, Json students, List<LeaderEntry> clubs) {
    final details = p['studentProfile'] as Json?;
    final year = details?['yearOfStudy'];
    return (
      name: p['name'] as String? ?? '',
      roll: details?['rollNumber'] as String? ?? '',
      course: [
        ?details?['department'] as String?,
        if (year != null) 'Year $year',
      ].join(' · '),
      points: p['totalPoints'] as int,
      rank: (students['me'] as Json?)?['rank'] as int? ?? 0,
      attended: p['attendedCount'] as int,
      clubs: [
        for (final m in (p['memberships'] as List).cast<Json>())
          if (m['club'] case {'name': final String name})
            (name: name, rank: 1 + clubs.indexWhere((c) => c.name == name)),
      ],
    );
  }

  @override
  Future<User> profile() async {
    final (me, students, clubs) = await (
      api.get('/profile/me?limit=1'),
      _board('students'),
      leaders(true),
    ).wait;
    return _user(me, students, clubs);
  }

  @override
  Future<List<Attendance>> history() async {
    final records = <Attendance>[];
    String? cursor;
    do {
      final data = await api.get(
        '/profile/me?limit=50${cursor == null ? '' : '&cursor=$cursor'}',
      );
      records.addAll(_records(data));
      cursor = (data['attendance'] as Json)['nextCursor'] as String?;
    } while (cursor != null);
    return records;
  }

  @override
  Future<AppData> bootstrap() async {
    final admin = api.session.value?.admin ?? false;
    final answers = await Future.wait<Object>([
      api.get('/profile/me?limit=50'),
      _board('students'),
      leaders(true),
      _events(),
      pendingFeedback(),
      if (admin) _managed(),
    ]);
    final profile = answers[0] as Json, students = answers[1] as Json;
    final clubs = answers[2] as List<LeaderEntry>;
    final events = answers[3] as List<Event>;
    return AppData(
      student: _user(profile, students, clubs),
      ranking: _items(students).map(_leader).toList(),
      rankingTotal: (students['pagination'] as Json)['total'] as int,
      clubs: clubs,
      history: _records(profile),
      managed: admin ? answers[5] as List<Event> : const [],
      events: events,
      confirmed: {
        for (final e in events)
          if (e.markedAt != null) e.id,
      },
      feedback: answers[4] as List<Event>,
      updatedAt: DateTime.now(),
    );
  }

  @override
  Future<Checkin> scan(String id, String payload) async {
    try {
      await api.post('/attendance/scan', {
        'payload': payload,
        'eventId': id,
        'deviceId': await api.deviceId(),
      });
      return Checkin.success;
    } on StateError {
      // The code on the screen dies within seconds, so a scan cannot wait on
      // the phone for the network to come back.
      return Checkin.network;
    } on ApiException catch (e) {
      return switch (e.code) {
        'ALREADY_MARKED' => Checkin.already,
        'WRONG_EVENT' => Checkin.wrongEvent,
        'DEVICE_ALREADY_USED' => Checkin.device,
        'QR_CODE_EXPIRED' => Checkin.expired,
        'ATTENDANCE_NOT_OPEN_YET' => Checkin.early,
        'RATE_LIMITED' => Checkin.busy,
        'QR_SESSION_REVOKED' ||
        'QR_SESSION_EXPIRED' ||
        'ATTENDANCE_CLOSED' ||
        'EVENT_CANCELLED' ||
        'EVENT_NOT_PUBLISHED' => Checkin.closed,
        _ => Checkin.invalid,
      };
    }
  }

  @override
  Future<List<Event>> pendingFeedback() async => [
    for (final e in _items(await api.get('/feedback/pending')))
      Event(
        e['eventId'] as String,
        e['title'] as String,
        '',
        '',
        status: Status.ended,
      ),
  ];

  @override
  Future<void> sendFeedback(String eventId, Feedback feedback) async {
    try {
      await api.post('/events/$eventId/feedback', {
        'rating': feedback.rating,
        'options': [
          for (final option in feedback.options) option.replaceAll(' ', '_'),
        ],
        'comment': ?feedback.comment,
      });
    } on ApiException catch (e) {
      // An earlier try reached the server but its answer got lost.
      if (e.code != 'FEEDBACK_ALREADY_SUBMITTED') rethrow;
    }
  }

  @override
  Future<List<Attendee>> guests(String eventId) async {
    final guests = <Attendee>[];
    bool more;
    do {
      final data = await api.get(
        '/events/$eventId/attendance?limit=100&offset=${guests.length}',
      );
      for (final item in _items(data)) {
        final user = item['user'] as Json;
        guests.add((
          name: user['name'] as String? ?? '',
          roll: user['rollNumber'] as String? ?? user['email'] as String,
          time: clockLabel(_time(item['markedAt'])),
        ));
      }
      more = (data['pagination'] as Json)['hasMore'] as bool;
    } while (more);
    return guests.reversed.toList();
  }

  @override
  Future<Event> saveEvent(Event event) async {
    String iso(DateTime time) => time.toUtc().toIso8601String();
    final body = {
      'title': event.title,
      'venue': event.venue,
      'startTime': iso(event.startsAt!),
      'endTime': iso(event.endsAt!),
      'pointTier': event.tier.name,
    };
    final created = event.id.isEmpty;
    final data = created
        ? await api.post('/events', {
            ...body,
            'clubId': ?api.session.value?.clubId,
          })
        : await api.patch('/events/${event.id}', body);
    final saved = data['event'] as Json;
    if (event.status == Status.live && saved['status'] == 'draft') {
      try {
        await api.post('/events/${saved['id']}/publish');
      } on Object catch (e) {
        if (created) throw SavedAsDraft(failure(e));
        rethrow;
      }
    }
    return _event(saved, event.status);
  }

  @override
  Future<void> extendEvent(Event event, String end) =>
      api.patch('/events/${event.id}', {
        'endTime': at(
          event.endsAt!,
          clockMinutes(end)!,
        ).toUtc().toIso8601String(),
      });

  @override
  Future<void> closeEvent(String id, {required bool cancel}) => cancel
      ? api.post('/events/$id/cancel')
      : api.patch('/events/$id', {
          'endTime': DateTime.now().toUtc().toIso8601String(),
        });

  @override
  Future<String> attendanceCsv(String eventId) =>
      api.text('/events/$eventId/attendance/export');
}
