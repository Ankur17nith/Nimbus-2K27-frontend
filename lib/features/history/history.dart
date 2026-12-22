import 'package:nimbus/data/repositories/providers.dart';
import 'package:nimbus/data/app_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nimbus/data/mock/campus.dart';
import 'package:nimbus/data/models/models.dart';
import 'package:flutter/material.dart';
import 'package:nimbus/core/theme/nimbus_theme.dart';
import 'package:nimbus/core/theme/type.dart';
import 'package:nimbus/core/theme/spacing.dart';
import 'package:nimbus/core/widgets/ui.dart';
import 'package:nimbus/data/mock/fixtures.dart';
import 'package:go_router/go_router.dart';

class History extends ConsumerStatefulWidget {
  const History(this.variant, {super.key});
  final String variant;
  @override
  ConsumerState<History> createState() => _History();
}

class _History extends ConsumerState<History> {
  int month = 0;
  late bool loading =
      widget.variant.startsWith('loading') || widget.variant.isEmpty;
  late bool fetching = widget.variant == 'fetch',
      offline = widget.variant == 'offline';
  List<Attendance> items = historyItems;
  @override
  void initState() {
    super.initState();
    if (widget.variant.isEmpty) load();
  }

  Future<void> load() async {
    final data = ref.read(campusProvider);
    try {
      items = await ref.read(attendanceRepositoryProvider).history();
      offline = data.network.offline;
    } on StateError {
      offline = true;
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> older() async {
    setState(() => fetching = true);
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (mounted) {
      setState(() {
        fetching = false;
        month = (month + 1).clamp(0, 3);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final n = context.n;
    final user = ref.watch(appDataProvider).student;
    final name = const ['DECEMBER', 'NOVEMBER', 'OCTOBER', 'SEPTEMBER'][month];
    final empty = widget.variant == 'empty';
    final rows = month == 0 ? items : olderHistory(month);
    return Scaffold(
      body: Slip(
        backInset: 13,
        minHeight: 756,
        children: [
          BackLink(
            () => context.canPop() ? context.pop() : context.go('/profile'),
            inset: 13,
          ),
          const InkText('ATTENDANCE', size: 36),
          gap(6),
          Caption(
            loading
                ? 'Loading your attendance .'
                : empty
                ? '0 of 52 events · 0 points'
                : offline
                ? 'OFFLINE · SAVED COPY FROM $clock'
                : '${user.attended} out of 52 events · ${user.points} points',
          ),
          gap(12),
          if (empty) ...[
            gap(84),
            const BlankReceipt(
              'NOTHING\nCOUNTED YET.',
              'Every event you check in to shows up here, with the points it earned.',
            ),
            gap(56),
            PrimaryButton(
              'SEE TODAY’S EVENTS',
              () => context.go('/events'),
              height: 48,
            ),
          ] else if (loading)
            ShimmerController(
              reverse: widget.variant == 'loading2',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Skeleton(height: 44),
                  for (int j = 0; j < 6; j++) ...[
                    gap(30),
                    const Skeleton(width: 100, height: 12),
                    gap(12),
                    Skeleton(width: 230, alt: j.isEven),
                    gap(8),
                    const Skeleton(width: 150, height: 10, alt: true),
                  ],
                ],
              ),
            )
          else ...[
            Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 2),
              foregroundDecoration: BoxDecoration(
                border: Border.all(color: n.ink, width: 2),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final step in [1, 0, -1])
                    if (step == 0)
                      InkText(name)
                    else
                      Semantics(
                        button: true,
                        label: step > 0 ? 'Previous month' : 'Next month',
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => setState(
                            () => month = (month + step).clamp(0, 3),
                          ),
                          child: SizedBox(
                            width: 44,
                            child: Center(
                              child: glyph(
                                step > 0 ? Mark.back : Mark.next,
                                n.ink,
                              ),
                            ),
                          ),
                        ),
                      ),
                ],
              ),
            ),
            gap(12),
            Container(
              color: n.ink,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                children: [
                  Caption(name, color: n.paper, bold: true, tracking: 1),
                  Caption('5 EVENTS · +50 PTS', color: n.paper),
                ],
              ),
            ),
            for (final a in rows) ...[
              if (rows.indexOf(a) == 0 ||
                  rows[rows.indexOf(a) - 1].day != a.day) ...[
                gap(14),
                LeaderLine(a.day, '', n.muted, 12),
              ] else
                const DashedDivider(),
              gap(12),
              Row(
                children: [
                  Container(
                    width: 16,
                    height: 16,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: n.bg,
                      border: Border.all(width: 1.5, color: n.ink),
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: n.ink,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  space(12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(child: InkText(a.name)),
                            InkText('+10', color: n.accent),
                          ],
                        ),
                        gap(5),
                        Caption('${a.time} · ${a.venue}'),
                      ],
                    ),
                  ),
                ],
              ),
              gap(8),
            ],
            gap(16),
            if ((widget.variant.isEmpty ||
                    widget.variant == 'more' ||
                    fetching) &&
                month < 3)
              SecondaryButton(
                fetching ? 'LOADING …' : 'LOAD OLDER EVENTS',
                fetching ? null : older,
              )
            else
              const Caption("Missed it? There's always the next one."),
          ],
        ],
      ),
    );
  }
}
