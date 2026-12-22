// Run on a physical phone with flutter run --profile -t test/profile.dart.
// Keep the app in the foreground and leave it untouched until the report.
import 'dart:convert';
import 'dart:ui' show FrameTiming;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nimbus/app.dart';
import 'package:nimbus/core/motion/motion.dart';
import 'package:nimbus/core/theme/theme_mode.dart';
import 'package:nimbus/router/app_router.dart';

import 'profile_view.dart';

Future<void> main() async {
  if (!kProfileMode) throw StateError('Use flutter run --profile');
  final binding = WidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({'signed': true});
  final prefs = await SharedPreferences.getInstance();
  final scope = ProviderContainer(
    overrides: [preferences.overrideWithValue(prefs)],
  );
  final router = scope.read(routerProvider);
  runApp(
    UncontrolledProviderScope(
      container: scope,
      child: const ProfileRun(child: Nimbus()),
    ),
  );
  await binding.endOfFrame;
  router.go('/events?state=loaded');
  await Future<void>.delayed(const Duration(seconds: 1));

  final samples = <FrameTiming>[];
  final labels = <int, String>{};
  String? phase;
  // The engine may deliver timings in batches after a route has changed.
  binding.addPersistentFrameCallback((_) {
    if (phase != null) {
      labels[binding.platformDispatcher.frameData.frameNumber] = phase;
    }
  });
  binding.addTimingsCallback(samples.addAll);
  final display = binding.platformDispatcher.views.first.display;
  final hz = display.refreshRate;
  if (hz <= 0) throw StateError('Unknown display refresh rate');

  for (final dark in [false, true]) {
    await scope.read(carbonProvider.notifier).set(dark);
    await Future<void>.delayed(Motion.theme + Motion.tab);
    final stock = dark ? 'carbon' : 'paper';
    for (final board in ['students', 'clubs']) {
      phase = '$stock/$board';
      router.go('/leaderboard?state=loaded&tab=$board');
      await binding.endOfFrame;
      await Future<void>.delayed(Motion.hold + Motion.rise + Motion.tab);
    }

    phase = '$stock/shimmer';
    router.go('/events?state=loading');
    await binding.endOfFrame;
    await Future<void>.delayed(Motion.beat * 2);
    phase = null;
    router.go('/events?state=many');
    await binding.endOfFrame;
    await Future<void>.delayed(Motion.beat);
    final list = _verticalList(
      router.routerDelegate.navigatorKey.currentContext!,
    );
    if (list == null || list.maxScrollExtent <= 0) {
      throw StateError('The long event list did not mount');
    }
    phase = '$stock/scroll';
    for (final offset in [list.maxScrollExtent, 0.0]) {
      await list.animateTo(
        offset,
        duration: const Duration(seconds: 1),
        curve: Curves.linear,
      );
      if ((list.pixels - offset).abs() > 1) {
        throw StateError('Scroll interrupted');
      }
    }
    phase = null;
  }
  // Allow the raster thread to deliver its last batch.
  await Future<void>.delayed(const Duration(seconds: 2));
  binding.removeTimingsCallback(samples.addAll);
  final budget = Duration.microsecondsPerSecond / hz;
  final lines = <String>['${defaultTargetPlatform.name} / $hz Hz'];
  for (final label in labels.values.toSet()) {
    final frames = samples
        .where((f) => labels[f.frameNumber] == label)
        .toList();
    if (frames.length < 2) {
      throw StateError('Insufficient frame data for $label');
    }
    final build = [for (final f in frames) f.buildDuration.inMicroseconds]
      ..sort();
    final raster = [for (final f in frames) f.rasterDuration.inMicroseconds]
      ..sort();
    final p95 = (frames.length * .95).ceil() - 1;
    final report = {
      'phase': label,
      'hz': hz,
      'frames': frames.length,
      'buildP95Us': build[p95],
      'rasterP95Us': raster[p95],
      'buildMaxUs': build.last,
      'rasterMaxUs': raster.last,
      'overBudget': frames
          .where(
            (f) =>
                f.buildDuration.inMicroseconds > budget ||
                f.rasterDuration.inMicroseconds > budget,
          )
          .length,
    };
    debugPrintSynchronously('Nimbus profile ${jsonEncode(report)}');
    lines.add(
      '$label / ${frames.length} frames\n'
      'P95 build ${(build[p95] / 1000).toStringAsFixed(1)} ms / '
      'raster ${(raster[p95] / 1000).toStringAsFixed(1)} ms',
    );
  }
  if (lines.length != 9) throw StateError('Missing frame samples');
  runApp(ProfileResults(lines));
  await binding.endOfFrame;
  scope.dispose();
}

ScrollPosition? _verticalList(BuildContext root) {
  ScrollPosition? found;
  void visit(Element node) {
    if (node is StatefulElement && node.state is ScrollableState) {
      final position = (node.state as ScrollableState).position;
      if (position.axis == Axis.vertical && position.hasContentDimensions) {
        found = position;
      }
    }
    node.visitChildElements(visit);
  }

  root.visitChildElements(visit);
  return found;
}
