import 'package:nimbus/data/models/models.dart';

abstract interface class AuthRepository {
  Future<bool> login(String email);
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
  Future<List<Attendee>> guests();
}

abstract interface class QrRepository {
  String payload(String id, DateTime now);
}
