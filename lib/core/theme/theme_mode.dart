import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final preferences = Provider<SharedPreferences>(
  (ref) => throw StateError('Preferences not loaded'),
);
final carbonProvider = NotifierProvider<StockController, bool>(
  StockController.new,
);

class StockController extends Notifier<bool> {
  @override
  bool build() => ref.watch(preferences).getBool('carbon') ?? false;
  Future<void> set(bool carbon) async {
    state = carbon;
    await ref.read(preferences).setBool('carbon', carbon);
  }
}
