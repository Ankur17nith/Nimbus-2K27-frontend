import 'package:nimbus/data/models/app_data.dart';
import 'package:nimbus/data/models/models.dart';

/// The account may not use Nimbus.
class SignInRejected implements Exception {
  const SignInRejected(this.email);
  final String email;
}

/// The student closed the account chooser.
class SignInCancelled implements Exception {
  const SignInCancelled();
}

/// The event exists on the server, but publishing it failed.
class SavedAsDraft implements Exception {
  const SavedAsDraft(this.reason);
  final String reason;
}

abstract interface class AuthRepository {
  /// Opens the Google account chooser and signs in. Throws [SignInRejected]
  /// or [SignInCancelled].
  Future<Session> login();
  Future<void> logout();
}

abstract interface class EventsRepository {
  Future<List<Event>> events(DateTime day);
}

abstract interface class CheckinRepository {
  Future<Checkin> scan(String id, String payload);
}

abstract interface class LeaderboardRepository {
  /// One page of students or clubs, best first, starting after [offset].
  Future<List<LeaderEntry>> leaders(bool clubs, {int offset = 0});
}

abstract interface class ProfileRepository {
  Future<User> profile();
}

abstract interface class AttendanceRepository {
  /// Every check-in of the student, newest first.
  Future<List<Attendance>> history();
}

abstract interface class FeedbackRepository {
  Future<void> sendFeedback(String eventId, Feedback feedback);

  /// Ended events the student attended and has not rated yet.
  Future<List<Event>> pendingFeedback();
}

abstract interface class AdminRepository {
  /// Everyone who checked in to [eventId], newest first.
  Future<List<Attendee>> guests(String eventId);

  /// Creates an event when its id is empty, or edits it. A draft stays hidden
  /// from students. [Status.live] publishes it. Returns it with its id.
  /// Throws [SavedAsDraft] when it was created but not published.
  Future<Event> saveEvent(Event event);

  /// Moves the time check-in closes for a live event to [end], such as
  /// `1:00 PM`.
  Future<void> extendEvent(Event event, String end);

  /// Ends a live event or cancels one that has not started.
  Future<void> closeEvent(String id, {required bool cancel});

  /// The attendee list of [eventId] as a CSV file.
  Future<String> attendanceCsv(String eventId);
}

/// What the QR screen shows at one moment. [label] is the short code printed
/// under the QR, when there is one.
typedef QrFrame = ({
  String payload,
  String? label,
  int secondsLeft,
  int every,
  int? count,
});

abstract interface class QrRepository {
  /// The code for [id] at [now], or null while the first one loads. The screen
  /// asks a few times a second, and that keeps the code fresh. Throws
  /// [StateError] or another exception when there is no valid code to show.
  QrFrame? frame(String id, DateTime now);

  /// Tries again after a failure.
  void retry(String id);
}

abstract interface class BootstrapRepository {
  /// One call that returns everything the tabs show. The app calls it at
  /// launch, after sign-in and after every change. Build it from several
  /// endpoints or from one.
  Future<AppData> bootstrap();
}
