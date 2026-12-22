import 'package:nimbus/data/models/app_data.dart';
import 'package:nimbus/data/models/models.dart';

abstract interface class AuthRepository {
  /// Returns null when the account is not allowed to sign in.
  Future<Session?> login(String email);
}

abstract interface class EventsRepository {
  Future<List<Event>> events(int day);
}

abstract interface class CheckinRepository {
  Future<Checkin> scan(String id, String payload);
}

abstract interface class LeaderboardRepository {
  Future<List<LeaderEntry>> leaders(bool clubs);
}

abstract interface class ProfileRepository {
  Future<User> profile();
}

abstract interface class AttendanceRepository {
  Future<List<Attendance>> history();
}

abstract interface class AdminRepository {
  /// Everyone who checked in to [eventId].
  Future<List<Attendee>> guests(String eventId);

  /// Creates or edits an event. A draft stays hidden from students. Any other
  /// status publishes it.
  Future<Event> saveEvent(Event event);

  /// Moves the time check-in closes for a live event to [end], such as
  /// `1:00 PM`.
  Future<Event> extendEvent(String id, String end);

  /// Ends a live event or cancels one that has not started.
  Future<Event> closeEvent(String id, {required bool cancel});
}

abstract interface class QrRepository {
  /// The short code printed under the QR for [id] at [now].
  String currentCode(String id, DateTime now);

  /// The text encoded in the QR for [id] at [now].
  String payload(String id, DateTime now);
}

abstract interface class BootstrapRepository {
  /// One call that returns everything the tabs show. The app calls it at
  /// launch, after sign-in and after every change. Build it from several
  /// endpoints or from one.
  Future<AppData> bootstrap();
}
