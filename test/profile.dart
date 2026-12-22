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

import 'frame_report.dart';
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
  final rates = <int, double>{};
  String? phase;
  // The engine may deliver timings in batches after a route has changed.
  binding.addPersistentFrameCallback((_) {
    if (phase != null) {
      final dispatcher = binding.platformDispatcher;
      final id = dispatcher.frameData.frameNumber;
      labels[id] = phase;
      rates[id] = dispatcher.views.first.display.refreshRate;
    }
  });
  binding.addTimingsCallback(samples.addAll);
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
  final lines = <String>[
    '${defaultTargetPlatform.name} / Flutter frame timings',
  ];
  for (final label in labels.values.toSet()) {
    final frames = samples
        .where((f) => labels[f.frameNumber] == label)
        .toList();
    final report = frameReport(
      frames,
      rates,
      leaderboard: label.endsWith('/students') || label.endsWith('/clubs'),
    );
    final data = {'phase': label, ...report};
    debugPrintSynchronously('Nimbus profile ${jsonEncode(data)}');
    String ms(String key) => (report[key]! / 1000).toStringAsFixed(1);
    final low = report['hzMin']!.round();
    final high = report['hzMax']!.round();
    final hz = low == high ? '$low' : '$low-$high';
    lines.add(
      '$label / ${frames.length} frames / $hz Hz\n'
      'P95 build ${ms('buildP95Us')} ms / raster ${ms('rasterP95Us')} ms\n'
      'Gap median ${ms('medianGapUs')} ms / max ${ms('maxGapUs')} ms',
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
