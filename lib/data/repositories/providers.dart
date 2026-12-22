import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nimbus/data/mock/campus.dart';
import 'package:nimbus/data/repositories/contracts.dart';

// Screens reach data only through these providers. The mock Campus answers
// them today. To connect a backend, override each one in main.dart with a
// class that implements the same interface.
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => ref.watch(campusProvider),
);
final eventsRepositoryProvider = Provider<EventsRepository>(
  (ref) => ref.watch(campusProvider),
);
final checkinRepositoryProvider = Provider<CheckinRepository>(
  (ref) => ref.watch(campusProvider),
);
final leaderboardRepositoryProvider = Provider<LeaderboardRepository>(
  (ref) => ref.watch(campusProvider),
);
final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ref.watch(campusProvider),
);
final attendanceRepositoryProvider = Provider<AttendanceRepository>(
  (ref) => ref.watch(campusProvider),
);
final adminRepositoryProvider = Provider<AdminRepository>(
  (ref) => ref.watch(campusProvider),
);
final qrRepositoryProvider = Provider<QrRepository>(
  (ref) => ref.watch(campusProvider).codes,
);
final bootstrapRepositoryProvider = Provider<BootstrapRepository>(
  (ref) => ref.watch(campusProvider),
);
