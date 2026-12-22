import 'package:nimbus/data/app_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nimbus/data/mock/campus.dart';
import 'package:nimbus/data/mock/network.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:nimbus/core/theme/nimbus_theme.dart';
import 'package:nimbus/core/theme/type.dart';
import 'package:nimbus/core/theme/spacing.dart';
import 'package:nimbus/core/widgets/ui.dart';
import 'package:nimbus/data/mock/fixtures.dart';
import 'package:nimbus/data/models/models.dart';
import 'package:nimbus/features/leaderboard/podium.dart';
import 'package:nimbus/features/leaderboard/row.dart';

class Board extends ConsumerStatefulWidget {
  const Board(this.variant, {super.key, this.initialClubs = false});
  final String variant;
  final bool initialClubs;
  @override
  ConsumerState<Board> createState() => _Board();
}

class _Board extends ConsumerState<Board> with SingleTickerProviderStateMixin {
  late final animation = AnimationController(
    vsync: this,
    duration: Motion.rise,
  );
  late final progress = animation.drive(CurveTween(curve: Curves.easeOut));
  int generation = 0;
  late bool more = widget.variant == 'more' || widget.variant == 'fetch';
  late bool fetching = widget.variant == 'fetch';
  bool expanded = false;
  Future<void> next() async {
    setState(() => fetching = true);
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (mounted) {
      setState(() {
        more = fetching = false;
        expanded = true;
      });
    }
  }

  bool loading = false;
  @override
  void initState() {
    super.initState();
    start();
  }

  Future<void> start() async {
    final token = ++generation;
    animation.reset();
    setState(
      () => loading =
          widget.variant.isEmpty || widget.variant.startsWith('loading'),
    );
    if (loading) {
      await Future<void>.delayed(Motion.beat * 2);
      if (!mounted ||
          token != generation ||
          widget.variant.startsWith('loading')) {
        return;
      }
      setState(() => loading = false);
    }
    await Future<void>.delayed(Motion.hold);
    if (mounted && generation == token) {
      await animation.forward();
    }
  }

  @override
  void dispose() {
    animation.dispose();
    super.dispose();
  }

  late bool showClubs = widget.initialClubs;
  void select(bool value) {
    if (value == showClubs) return;
    setState(() => showClubs = value);
    start();
  }

  @override
  Widget build(BuildContext context) {
    final n = context.n;
    final entries = showClubs
        ? ref.watch(appDataProvider).clubs
        : ref.watch(appDataProvider).ranking;
    final pinned = !loading && !(showClubs && widget.variant == 'empty');
    return Slip(
      header: [
        const Caption('ITEMISED BILL · SEM 5', tracking: 1),
        gap(2),
        const FittedBox(
          alignment: Alignment.centerLeft,
          fit: BoxFit.scaleDown,
          child: InkText('LEADERBOARD', size: 36),
        ),
        gap(6),
        SizedBox(
          height: 34,
          child: Caption(
            widget.variant == 'offline' ||
                    ref.read(campusProvider).network.mode != NetworkMode.online
                ? 'OFFLINE · SAVED COPY FROM $clock'
                : showClubs
                ? 'Updated $clock'
                : 'Semester 5 · Updated $clock · Points from event attendance',
          ),
        ),
        Container(
          height: 44,
          foregroundDecoration: BoxDecoration(
            border: Border.all(color: n.ink, width: 2),
          ),
          child: Row(
            children: [
              for (final value in [true, false])
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: showClubs == value,
                    child: GestureDetector(
                      onTap: () => select(value),
                      child: AnimatedContainer(
                        duration: Motion.toggle,
                        color: value == showClubs ? n.ink : n.paper,
                        alignment: Alignment.center,
                        child: InkText(
                          value ? 'CLUBS' : 'STUDENTS',
                          color: value == showClubs ? n.paper : n.ink,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        // The podium never scrolls. Ranks from 4 downwards do.
        if (pinned && entries.isNotEmpty) ...[
          gap(4),
          RepaintBoundary(
            key: ValueKey(showClubs),
            child: Podium(entries, clubs: showClubs, progress: progress),
          ),
          gap(6),
        ],
      ],
      bottom: [
        if (!loading && !showClubs) ...[gap(8), ..._actions(entries)],
      ],
      tail: [
        gap(8),
        const DashedDivider(solid: true),
        gap(10),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [Barcode(height: 24), Caption('TXN 0042')],
        ),
        gap(8),
        const Caption(
          '*** THANKS FOR SHOWING UP ***',
          center: true,
          bold: true,
        ),
      ],
      children: [
        AnimatedSwitcher(
          duration: Motion.toggle,
          child: loading
              ? skeleton()
              : KeyedSubtree(key: ValueKey(showClubs), child: content(entries)),
        ),
      ],
    );
  }

  int visibleCount(List<LeaderEntry> entries) =>
      expanded ? entries.length : entries.length.clamp(0, more ? 11 : 10);

  List<Widget> _actions(List<LeaderEntry> entries) {
    final visible = visibleCount(entries);
    if (more && entries.length > visible) {
      return [_next()];
    }
    return [
      ownRow(),
      if (expanded) ...[
        gap(8),
        SecondaryButton(
          'SHOW LESS',
          () => setState(() => expanded = false),
          height: 40,
        ),
      ] else if (entries.length > visible) ...[
        gap(8),
        _next(),
      ],
    ];
  }

  Widget _next() => SecondaryButton(
    fetching ? 'LOADING NEXT 10 ...' : 'SHOW NEXT 10',
    fetching ? null : next,
    height: 40,
  );

  Widget skeleton() => ShimmerController(
    reverse: widget.variant == 'loading2',
    child: Column(
      children: [
        SizedBox(
          height: 150,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final h
                  in showClubs ? [80.0, 104.0, 58.0] : [46.0, 74.0, 32.0])
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Skeleton(height: 12, width: 76, alt: true),
                        gap(showClubs ? 8 : 46),
                        Skeleton(height: h),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        gap(14),
        for (int j = 0; j < 6; j++) ...[
          SizedBox(
            height: 37,
            child: Row(
              children: [
                const Skeleton(width: 8, height: 12, alt: true),
                space(18),
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(width: 2, color: context.n.skeleton),
                  ),
                ),
                space(12),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Skeleton(width: 110 + j % 3 * 15),
                  ),
                ),
                if (!showClubs)
                  const Skeleton(width: 40, height: 12, alt: true),
              ],
            ),
          ),
          const DashedDivider(),
        ],
        gap(42),
        const Caption('LOADING BOARD .', center: true, bold: true),
        gap(10),
      ],
    ),
  );
  Widget content(List<LeaderEntry> entries) {
    if (showClubs && widget.variant == 'empty') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          gap(62),
          const BlankReceipt(
            'NO CHECK-INS\nYET.',
            'Clubs appear here after the first event of the semester is checked in.',
          ),
          gap(54),
          const Caption(
            'THIS BOARD FILLS UP AS EVENTS HAPPEN',
            center: true,
            bold: true,
          ),
          gap(12),
          PrimaryButton(
            'SEE THIS WEEK’S EVENTS',
            () => context.go('/events'),
            height: 48,
          ),
          gap(7),
        ],
      );
    }
    final visible = showClubs ? entries.length : visibleCount(entries);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int i = 3; i < visible; i++)
          RankRow(entries[i], i + 1, progress, club: showClubs),
      ],
    );
  }

  Widget ownRow() {
    final user = ref.watch(appDataProvider).student;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
          decoration: BoxDecoration(
            border: Border.all(color: context.n.ink, width: 2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkText(user.name, size: 14),
              gap(3),
              Row(
                children: [
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: InkText(
                        widget.variant == 'unranked' || user.rank <= 0
                            ? 'NOT RANKED YET'
                            : '#${user.rank} · ${user.points} PTS${switch (widget.variant) {
                                'club' => ' · DRONE CLUB',
                                'solo' => ' · NO CLUB',
                                _ => '',
                              }}',
                        bold: false,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Caption(
                        widget.variant == 'unranked' || user.rank <= 0
                            ? 'Attend an event to join.'
                            : widget.variant == 'solo'
                            ? '5 pts to #11 · JOIN A CLUB ›'
                            : user.rank == 1
                            ? 'TOP RANK'
                            : '5 pts to #${user.rank - 1}',
                        bold: true,
                        color: context.n.accent,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const Positioned(
          right: 12,
          top: -12,
          child: Sticker('YOU', solid: true, angle: -.06),
        ),
      ],
    );
  }
}
