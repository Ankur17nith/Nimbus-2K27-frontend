import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nimbus/core/motion/shimmer.dart';
import 'package:nimbus/core/theme/nimbus_theme.dart';
import 'package:nimbus/features/leaderboard/board.dart';
import 'package:nimbus/features/leaderboard/podium.dart';
import 'components_test.dart' show loadFonts;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadFonts);
  testWidgets('Podium holds for 250 ms then rises over 900 ms on both boards', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: NimbusTheme.build(false),
          home: const Scaffold(body: Board('loaded')),
        ),
      ),
    );
    double progress() => tester.widget<Podium>(find.byType(Podium)).progress;
    for (final clubs in [false, true]) {
      if (clubs) {
        await tester.tap(find.text('CLUBS'));
        await tester.pump();
      }
      await tester.pump(const Duration(milliseconds: 249));
      expect(progress(), 0);
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump(const Duration(milliseconds: 450));
      expect(progress(), closeTo(Curves.easeOut.transform(.5), .001));
      await tester.pump(const Duration(milliseconds: 450));
      expect(progress(), 1);
      expect(tester.widget<Podium>(find.byType(Podium)).clubs, clubs);
    }
  });
  testWidgets('Skeleton alternates its two ink colours every 700 ms', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: NimbusTheme.build(false),
        home: const Scaffold(body: ShimmerController(child: Skeleton())),
      ),
    );
    Color? fill() => tester
        .widget<Container>(
          find.descendant(
            of: find.byType(Skeleton),
            matching: find.byType(Container),
          ),
        )
        .color;
    final stock = tester.element(find.byType(Skeleton)).n;
    expect(fill(), stock.skeleton);
    await tester.pump(const Duration(milliseconds: 350));
    expect(fill(), Color.lerp(stock.skeleton, stock.alt, .5));
    await tester.pump(const Duration(milliseconds: 350));
    expect(fill(), stock.alt);
    await tester.pump(const Duration(milliseconds: 700));
    expect(fill(), stock.skeleton);
  });
}
