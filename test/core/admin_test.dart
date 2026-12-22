import 'package:nimbus/data/session.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nimbus/app.dart';
import 'package:nimbus/features/admin/code_screen.dart';
import 'package:nimbus/core/theme/theme_mode.dart';
import 'package:nimbus/router/app_router.dart';
import 'package:nimbus/data/mock/campus.dart';
import 'package:nimbus/core/widgets/ui.dart' show NimbusLogo;
import 'components_test.dart' show loadFonts;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadFonts);
  testWidgets('Desk, publishing, attendees, search and ending an event', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    SharedPreferences.setMockInitialValues({'signed': true});
    final prefs = await SharedPreferences.getInstance();
    var now = DateTime.fromMillisecondsSinceEpoch(329000);
    final container = ProviderContainer(
      overrides: [
        preferences.overrideWithValue(prefs),
        displayClock.overrideWithValue(() => now),
      ],
    );
    addTearDown(container.dispose);
    final router = container.read(routerProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const Nimbus()),
    );

    final data = container.read(campusProvider);
    router.go('/admin/desk');
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('DESK'), findsNothing);
    container.read(isAdminProvider.notifier).set(true);
    router.go('/admin/desk');
    await tester.pumpAndSettle();
    expect(find.text('DESK'), findsNWidgets(2));
    Future<void> tap(String label) async {
      final text = find.text(label).last;
      await tester.ensureVisible(text);
      await tester.pump();
      await tester.tap(text);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));
      await tester.pump();
    }

    await tap('+ NEW EVENT');
    expect(find.byType(TextField), findsNWidgets(4));
    final title = find.byType(TextField).first;
    final focus = tester.widget<TextField>(title).focusNode!;
    await tester.tap(title);
    await tester.pump();
    expect(focus.hasFocus, isTrue);
    await tester.tap(title);
    await tester.pump();
    expect(focus.hasFocus, isFalse);
    await tester.enterText(title, 'Sample Workshop');
    await tap('SAVE DRAFT');
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(data.managed.first.status.name, 'draft');
    await tap('Sample Workshop');
    expect(tester.widget<TextField>(title).controller!.text, 'Sample Workshop');
    await tap('PUBLISH EVENT');
    expect(find.text('Sample Workshop'), findsOneWidget);
    await tap('SHOW DYNAMIC QR');
    expect(find.text('REFRESHES IN'), findsOneWidget);
    expect(find.text('0:01'), findsOneWidget);
    now = now.add(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('NEW CODE IN A MOMENT'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('NEW CODE IN A MOMENT'), findsNothing);
    expect(find.text('0:30'), findsOneWidget);
    await tap('SHOW ON PROJECTOR');
    expect(find.text('SCAN TO CHECK IN'), findsOneWidget);
    router.go('/admin/desk');
    await tester.pumpAndSettle();
    expect(find.text('REPORTS'), findsNothing);
    router.go('/admin/events/showcase');
    await tester.pumpAndSettle();
    await tap('VIEW ALL 62 ATTENDEES  ›');
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await tap('LOAD NEXT 20');
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Showing 27 of 62'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '22BCS045');
    await tester.pumpAndSettle();
    expect(find.text('Showing 1 of 1'), findsOneWidget);
    await tap('EXPORT CSV');
    expect(find.text('EXPORTING ...'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    router.go('/admin/desk');
    await tester.pumpAndSettle();
    await tap('END EVENT');
    await tester.pumpAndSettle();
    await tap('KEEP IT OPEN');
    await tester.pumpAndSettle();
    await tap('END EVENT');
    await tester.pumpAndSettle();
    await tap('END EVENT');
    await tester.pumpAndSettle();
    expect(find.text('EVENT\nENDED.'), findsOneWidget);
    expect(data.managed.first.status.name, 'ended');
    router.go('/admin/events/hack?state=cancel');
    await tester.pumpAndSettle();
    await tap('KEEP EVENT');
    await tester.pumpAndSettle();
    expect(find.text('DESK'), findsNWidgets(2));
    router.go('/admin/events/hack?state=cancel');
    await tester.pumpAndSettle();
    await tap('CANCEL EVENT');
    await tester.pumpAndSettle();
    expect(data.event('hack').status.name, 'cancelled');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('A long press on the sign-in logo opens the admin Desk', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [preferences.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);
    container.read(routerProvider).go('/sign-in');
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const Nimbus()),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.longPress(find.byType(NimbusLogo));
    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(container.read(isAdminProvider), isTrue);
    expect(
      container.read(routerProvider).routeInformationProvider.value.uri.path,
      '/admin/desk',
    );
  });
}
