import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nimbus/app.dart';
import 'package:nimbus/core/theme/theme_mode.dart';
import 'package:flutter/widgets.dart';

void main() {
  testWidgets('Nimbus mounts', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [preferences.overrideWithValue(prefs)],
        child: const Nimbus(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pump(const Duration(milliseconds: 1100));
    await tester.pumpAndSettle();
    expect(find.byType(Nimbus), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
