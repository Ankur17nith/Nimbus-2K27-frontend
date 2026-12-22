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
    return Slip(
      minHeight: showClubs ? 698 : 722,
      children: [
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
        AnimatedSwitcher(
          duration: Motion.toggle,
          child: loading
              ? skeleton()
              : KeyedSubtree(key: ValueKey(showClubs), child: content()),
        ),
        gap(showClubs ? 27 : 20),
        const DashedDivider(solid: true),
        gap(14),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [Barcode(height: 28), Caption('TXN 0042')],
        ),
        gap(14),
        const Caption(
          '*** THANKS FOR SHOWING UP ***',
          center: true,
          bold: true,
        ),
      ],
    );
  }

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
  Widget content() {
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
    final isClub = showClubs;
    final entries = showClubs
        ? [for (final name in clubs) (name: name, points: 0)]
        : ref.watch(campusProvider).ranking;
    final visible = showClubs || expanded
        ? entries.length
        : entries.length.clamp(0, more ? 11 : 8);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (entries.isNotEmpty)
          RepaintBoundary(
            child: AnimatedBuilder(
              animation: progress,
              builder: (_, _) =>
                  Podium(entries, clubs: isClub, progress: progress.value),
            ),
          ),
        gap(14),
        for (int i = 3; i < visible; i++)
          RankRow(entries[i], i + 1, progress, club: showClubs),
        if (!showClubs) ...[
          gap(22),
          if (more && entries.length > visible)
            SecondaryButton(
              fetching ? 'LOADING NEXT 10 ...' : 'SHOW NEXT 10',
              fetching ? null : next,
              height: 44,
            )
          else ...[
            ownRow(),
            if (widget.variant.isEmpty && entries.length > visible) ...[
              gap(16),
              SecondaryButton(
                fetching ? 'LOADING NEXT 10 ...' : 'SHOW NEXT 10',
                fetching ? null : next,
                height: 44,
              ),
            ],
          ],
        ],
      ],
    );
  }

  Widget ownRow() {
    final user = ref.watch(campusProvider).student;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            border: Border.all(color: context.n.ink, width: 2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkText(user.name, size: 16),
              gap(6),
              InkText(
                widget.variant == 'unranked' || user.rank <= 0
                    ? 'NOT RANKED YET'
                    : '#${user.rank} · ${user.points} PTS${switch (widget.variant) {
                        'club' => ' · DRONE CLUB',
                        'solo' => ' · NO CLUB',
                        _ => '',
                      }}',
                bold: false,
              ),
              gap(5),
              Caption(
                widget.variant == 'unranked' || user.rank <= 0
                    ? 'Attend your first event to join the board.'
                    : widget.variant == 'solo'
                    ? '5 pts to #11 · JOIN A CLUB ›'
                    : user.rank == 1
                    ? 'TOP RANK'
                    : '5 pts to #${user.rank - 1}',
                bold: true,
                color: context.n.accent,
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
