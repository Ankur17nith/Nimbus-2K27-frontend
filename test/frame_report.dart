import 'dart:ui' show FramePhase, FrameTiming;

import 'package:nimbus/core/motion/motion.dart';

/// Stage costs include the route transition. For cadence, skip the initial
/// leaderboard hold when the animation intentionally requests no frames.
/// Vsync gaps describe Flutter scheduling, not compositor drop counts.
Map<String, num> frameReport(
  List<FrameTiming> frames,
  Map<int, double> refreshRates, {
  required bool leaderboard,
}) {
  if (frames.length < 2) throw StateError('Insufficient frame samples');
  final rates = <double>[];
  var overBudget = 0;
  for (final frame in frames) {
    final hz = refreshRates[frame.frameNumber];
    if (hz == null || !hz.isFinite || hz <= 0) {
      throw StateError('Missing refresh rate for frame ${frame.frameNumber}');
    }
    rates.add(hz);
    final budget = Duration.microsecondsPerSecond / hz;
    if (frame.buildDuration.inMicroseconds > budget ||
        frame.rasterDuration.inMicroseconds > budget) {
      overBudget++;
    }
  }
  rates.sort();
  final build = [for (final f in frames) f.buildDuration.inMicroseconds]
    ..sort();
  final raster = [for (final f in frames) f.rasterDuration.inMicroseconds]
    ..sort();
  final p95 = (frames.length * .95).ceil() - 1;
  final ticks = [
    for (final f in frames) f.timestampInMicroseconds(FramePhase.vsyncStart),
  ]..sort();
  final start = ticks.first + (leaderboard ? Motion.hold.inMicroseconds : 0);
  final gaps = [
    for (var i = 1; i < ticks.length; i++)
      if (ticks[i - 1] >= start) ticks[i] - ticks[i - 1],
  ]..sort();
  if (gaps.isEmpty || gaps.first <= 0) {
    throw StateError('Missing continuous frame timings');
  }
  final median = gaps[gaps.length ~/ 2];
  return {
    'frames': frames.length,
    'hzMin': rates.first,
    'hzMax': rates.last,
    'buildP95Us': build[p95],
    'rasterP95Us': raster[p95],
    'buildMaxUs': build.last,
    'rasterMaxUs': raster.last,
    'overBudget': overBudget,
    'firstUs': ticks.first,
    'lastUs': ticks.last,
    'medianGapUs': median,
    'maxGapUs': gaps.last,
    'longGaps': gaps.where((gap) => gap > median * 1.5).length,
  };
}
