import 'package:flutter/material.dart';
import 'package:nimbus/core/theme/nimbus_theme.dart';
import 'package:nimbus/core/theme/type.dart';
import 'package:nimbus/core/theme/spacing.dart';
import 'package:nimbus/core/widgets/ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nimbus/data/mock/campus.dart';
import 'package:nimbus/data/mock/fixtures.dart';
import 'package:nimbus/data/models/models.dart';
import 'package:nimbus/features/admin/shell.dart';
import 'package:nimbus/features/admin/desk.dart';

class AdminEvents extends ConsumerStatefulWidget {
  const AdminEvents(this.variant, {super.key});
  final String variant;
  @override
  ConsumerState<AdminEvents> createState() => _AdminEvents();
}

class _AdminEvents extends ConsumerState<AdminEvents> {
  static const filters = ['UPCOMING', 'LIVE', 'PAST'];
  late int filter = widget.variant == 'live'
      ? 1
      : widget.variant == 'past'
      ? 2
      : 0;
  late bool loading =
      widget.variant.isEmpty || widget.variant.startsWith('loading');
  @override
  void initState() {
    super.initState();
    if (widget.variant.isEmpty) {
      Future<void>.delayed(Motion.beat * 2, () {
        if (mounted) {
          setState(() => loading = false);
        }
      });
    }
  }

  bool expanded = false;
  Future<void> more() async {
    setState(() => loading = true);
    await Future<void>.delayed(Motion.beat * 2);
    if (mounted) {
      setState(() {
        expanded = true;
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final n = context.n;
    final items = ref
        .watch(campusProvider)
        .managed
        .where(
          (e) => switch (filter) {
            1 => e.status == Status.live,
            2 => e.status == Status.ended || e.status == Status.cancelled,
            _ => e.status == Status.upcoming || e.status == Status.draft,
          },
        )
        .toList();
    if (expanded && filter == 2) {
      for (final e in schedule.skip(2)) {
        items.add(e.update(Status.ended));
      }
    }
    final empty = items.isEmpty || widget.variant == 'empty' && filter == 0;
    return Slip(
      children: [
        const AdminHeader('EVENTS', '12 this semester'),
        Row(
          children: [
            for (int i = 0; i < 3; i++)
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() {
                    filter = i;
                    loading = false;
                  }),
                  child: Container(
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: filter == i ? n.ink : n.paper,
                      border: Border.all(color: n.ink, width: 1.5),
                    ),
                    child: InkText(
                      filters[i],
                      color: filter == i ? n.paper : n.ink,
                    ),
                  ),
                ),
              ),
          ],
        ),
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: empty && !loading ? 264 : 494),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (loading)
                ShimmerController(
                  reverse: widget.variant == 'loading2',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (int j = 0; j < 6; j++) ...[
                        gap(22),
                        Row(
                          children: [
                            Expanded(child: Skeleton(width: 140 + j * 7)),
                            space(66),
                            const Skeleton(width: 50, alt: true),
                          ],
                        ),
                        gap(8),
                        const Skeleton(width: 240, height: 11, alt: true),
                        gap(12),
                        const DashedDivider(),
                      ],
                      gap(22),
                      const Caption('LOADING EVENTS .', bold: true),
                    ],
                  ),
                )
              else if (empty) ...[
                gap(92),
                const InkText('NO EVENTS\nYET.', center: true, size: 28),
                gap(20),
                const Caption(
                  'Create your first event. Students can check in once you show the QR.',
                  center: true,
                ),
                gap(48),
              ] else ...[
                gap(6),
                for (final e in items)
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      if (filter == 0) {
                        context.push(
                          e.status == Status.draft
                              ? '/admin/events/new'
                              : '${manage(e)}?state=cancel',
                          extra: e,
                        );
                      } else {
                        context.push(
                          filter == 1 ? manage(e) : '${manage(e)}/attendees',
                        );
                      }
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        gap(14),
                        Row(
                          children: [
                            Expanded(child: InkText(e.title)),
                            EventStatus(e),
                          ],
                        ),
                        gap(3),
                        Caption(
                          filter == 1
                              ? 'Started ${e.time} · 62 checked in'
                              : '${e.day} · ${e.time} · ${filter == 2 ? '${headcounts[e.id] ?? 62} checked in' : e.venue}',
                        ),
                        gap(10),
                        const DashedDivider(),
                      ],
                    ),
                  ),
                if (filter == 2 && !expanded) ...[
                  gap(14),
                  Caption('Showing ${items.length} of 12'),
                  gap(8),
                  SecondaryButton('LOAD MORE', more, height: 44),
                ],
              ],
            ],
          ),
        ),
        if (!loading) const NewButton(),
      ],
    );
  }
}
