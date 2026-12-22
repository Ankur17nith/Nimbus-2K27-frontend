import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nimbus/data/models/app_data.dart';
import 'package:nimbus/data/repositories/providers.dart';

/// Holds the latest [AppData]. It loads itself the first time a screen reads
/// it. Call [refresh] after anything that changes the data on the server.
final appDataProvider = NotifierProvider<AppDataNotifier, AppData>(
  AppDataNotifier.new,
);

class AppDataNotifier extends Notifier<AppData> {
  @override
  AppData build() {
    Future.microtask(refresh);
    return AppData.empty;
  }

  Future<void> refresh() async {
    try {
      final next = await ref.read(bootstrapRepositoryProvider).bootstrap();
      if (ref.mounted) state = next;
    } on StateError {
      // Offline. Keep what the screens already have.
    }
  }
}
