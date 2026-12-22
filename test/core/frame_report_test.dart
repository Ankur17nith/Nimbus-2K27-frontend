import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

import '../frame_report.dart';

FrameTiming frame(int id, int tick, {int cost = 1000}) => FrameTiming(
  frameNumber: id,
  vsyncStart: tick,
  buildStart: tick,
  buildFinish: tick + cost,
  rasterStart: tick + cost,
  rasterFinish: tick + cost * 2,
  rasterFinishWallTime: tick + cost * 2,
);

void main() {
  test('each frame uses its own budget, counting two slow stages once', () {
    final report = frameReport(
      [frame(1, 0, cost: 13000), frame(2, 16667, cost: 13000)],
      {1: 90, 2: 60},
      leaderboard: false,
    );
    expect(report['overBudget'], 1);
    expect(report['hzMin'], 60);
    expect(report['hzMax'], 90);
    expect(report['medianGapUs'], 16667);
  });

  test('board hold is excluded from cadence but entry costs are retained', () {
    final ticks = [0, 250000, 266667, 300000, 316667, 333334];
    final frames = [
      for (final tick in ticks)
        frame(tick, tick, cost: tick == 0 ? 20000 : 500),
    ];
    final rates = {for (final tick in ticks) tick: 90.0};
    final report = frameReport(
      frames.reversed.toList(),
      rates,
      leaderboard: true,
    );
    expect(report['longGaps'], 1);
    expect(report['maxGapUs'], 33333);
    expect(report['overBudget'], 1);
    expect(report['frames'], ticks.length);
    expect(frameReport(frames, rates, leaderboard: false)['longGaps'], 2);
  });

  test('missing data cannot produce a clean report', () {
    final frames = [frame(1, 0), frame(2, 16667)];
    expect(
      () => frameReport(frames, {1: 90}, leaderboard: false),
      throwsStateError,
    );
    expect(
      () => frameReport(frames, {1: 90, 2: 90}, leaderboard: true),
      throwsStateError,
    );
  });
}
