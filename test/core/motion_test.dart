import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nimbus/core/motion/shimmer.dart';
import 'package:nimbus/core/theme/nimbus_theme.dart';
import 'package:nimbus/core/widgets/ui.dart' show Slip;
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
    double progress() =>
        tester.widget<Podium>(find.byType(Podium)).progress.value;
    for (final clubs in [false, true]) {
      if (clubs) {
        await tester.tap(find.text('CLUBS'));
        await tester.pump();
      }
      await tester.pump(const Duration(milliseconds: 249));
      expect(progress(), 0);
      final podium = tester.widget<Podium>(find.byType(Podium));
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump(const Duration(milliseconds: 450));
      expect(progress(), closeTo(Curves.easeOut.transform(.5), .001));
      await tester.pump(const Duration(milliseconds: 450));
      expect(progress(), 1);
      expect(tester.widget<Podium>(find.byType(Podium)), same(podium));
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
    final skeleton = find.byType(Skeleton);
    final box = find.descendant(
      of: skeleton,
      matching: find.byType(CustomPaint),
    );
    final initial = tester.widget<CustomPaint>(box);
    void checkFill(Color color) {
      expect(tester.widget<CustomPaint>(box), same(initial));
      expect(box, paints..rect(color: color));
    }

    final stock = tester.element(find.byType(Skeleton)).n;
    checkFill(stock.skeleton);
    await tester.pump(const Duration(milliseconds: 350));
    checkFill(Color.lerp(stock.skeleton, stock.alt, .5)!);
    await tester.pump(const Duration(milliseconds: 350));
    checkFill(stock.alt);
    await tester.pump(const Duration(milliseconds: 700));
    checkFill(stock.skeleton);
  });

  testWidgets('Round placeholders pulse without clipping a rectangle', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: NimbusTheme.build(false),
        home: const Center(
          child: ShimmerController(child: Skeleton.circle(16)),
        ),
      ),
    );
    final dot = find.byType(Skeleton);
    final stock = tester.element(dot).n;
    expect(tester.getSize(dot), const Size.square(16));
    expect(dot, paints..circle(x: 8, y: 8, radius: 8, color: stock.skeleton));
    await tester.pump(const Duration(milliseconds: 700));
    expect(dot, paints..circle(x: 8, y: 8, radius: 8, color: stock.alt));
  });

  testWidgets('Scrolling retains the printed receipt', (tester) async {
    final probe = _PaintProbe();
    await tester.pumpWidget(
      MaterialApp(
        theme: NimbusTheme.build(false),
        home: Scaffold(
          body: Slip(
            children: [
              CustomPaint(painter: probe, size: const Size(300, 1500)),
            ],
          ),
        ),
      ),
    );
    final start = probe.calls;
    expect(start, greaterThan(0));
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -250),
    );
    await tester.pumpAndSettle();
    final list = tester.state<ScrollableState>(find.byType(Scrollable));
    expect(list.position.pixels, greaterThan(0));
    expect(probe.calls, start);
  });

  testWidgets('A position marker shows only when the receipt can scroll', (
    tester,
  ) async {
    Future<void> show(double height) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: NimbusTheme.build(false),
          home: Scaffold(
            body: Slip(children: [SizedBox(height: height)]),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
    }

    final marker = find.byWidgetPredicate(
      (w) => w is CustomPaint && '${w.painter.runtimeType}' == '_Marker',
    );
    await show(2000);
    expect(
      tester.renderObject(marker),
      paints
        ..rect()
        ..rect(),
    );
    await show(100);
    expect(tester.renderObject(marker), isNot(paints..rect()));
  });
}

class _PaintProbe extends CustomPainter {
  int calls = 0;
  @override
  void paint(Canvas canvas, Size size) {
    calls++;
  }

  @override
  bool shouldRepaint(_PaintProbe old) => false;
}
