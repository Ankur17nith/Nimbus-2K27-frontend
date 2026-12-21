import 'package:flutter/material.dart';

import 'package:nimbus/core/theme/type.dart';
import 'package:nimbus/core/theme/spacing.dart';
import 'package:nimbus/core/widgets/ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nimbus/data/mock/campus.dart';
import 'package:nimbus/data/mock/fixtures.dart';
import 'package:nimbus/data/models/models.dart';
import 'package:nimbus/core/widgets/avatar.dart';
import 'package:nimbus/features/events/day_strip.dart';
import 'package:nimbus/features/events/event_row.dart';

class Events extends ConsumerStatefulWidget {
  const Events(this.variant, {super.key});
  final String variant;
  @override
  ConsumerState<Events> createState() => _Events();
}

class _Events extends ConsumerState<Events> {
  late int day = widget.variant == 'empty' ? 21 : 20;
  late List<Event> items = schedule.take(5).toList();
  bool loading = false;
  String variant = '';
  @override
  void initState() {
    super.initState();
    variant = widget.variant;
    if (variant == 'two') {
      items[2] = Event(
        'hack',
        schedule[2].title,
        '11:00 AM',
        schedule[2].venue,
        status: Status.live,
        end: '1:00 PM',
      );
    }
    if (variant.isEmpty) {
      select(day);
    } else {
      loading = variant.startsWith('loading');
    }
  }

  Future<void> select(int value) async {
    setState(() {
      day = value;
      loading = true;
      variant = '';
    });
    final campus = ref.read(campusProvider);
    try {
      final result = await campus.events(value);
      if (!mounted || value != day) return;
      setState(() {
        items = result;
        variant = campus.network.offline
            ? 'offline'
            : items.isEmpty
            ? 'empty'
            : '';
        loading = false;
      });
    } on StateError {
      if (mounted) {
        setState(() {
          variant = 'offline';
          loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(campusProvider);
    return Slip(
      children: [
        Row(
          children: [
            const Expanded(child: InkText('EVENTS', size: 36)),
            Avatar('AS', size: 52, onTap: () => context.go('/profile')),
          ],
        ),
        gap(12),
        DayStrip(day, select),
        gap(9),
        const DashedDivider(),
        AnimatedSwitcher(
          duration: Motion.beat,
          child: loading
              ? ShimmerController(
                  reverse: variant == 'loading2',
                  child: const EventSkeleton(),
                )
              : timeline(data),
        ),
      ],
    );
  }

  Widget timeline(Campus data) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      gap(6),
      const Align(
        alignment: Alignment.centerRight,
        child: Sticker('NIMBUS FEST', angle: .05),
      ),
      gap(9),
      for (final event in items)
        EventRow(
          event,
          items.indexOf(event),
          last: event == items.last,
          checked: data.confirmed.contains(event.id) || variant == 'after',
          pending: data.pending.contains(event.id) || variant == 'pending',
          open: () => context.push(
            '/events/${Uri.encodeComponent(event.id)}',
            extra: event,
          ),
          scan: () => context.push('/scan?id=${event.id}'),
        ),
      const DashedDivider(solid: true),
      gap(14),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          InkText(
            variant == 'after' || data.confirmed.isNotEmpty
                ? '2 OF 5 DONE'
                : variant == 'pending' || data.pending.isNotEmpty
                ? '1 WAITING'
                : '${items.length} EVENTS',
            size: 12,
          ),
          InkText(
            variant == 'after' || data.confirmed.isNotEmpty
                ? 'EARNED TODAY ....... +20 PTS'
                : 'SUBTOTAL ....... +${items.length > 5 ? 70 : 30} PTS',
            size: 12,
          ),
        ],
      ),
    ],
  );
}

class EventSkeleton extends StatelessWidget {
  const EventSkeleton({super.key});
  @override
  Widget build(BuildContext context) => Column(
    children: [
      gap(38),
      for (int i = 0; i < 5; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Skeleton(width: 52, height: 12),
              space(12),
              const ClipOval(child: Skeleton(width: 16, height: 16)),
              space(24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Skeleton(width: i.isEven ? 190 : 150),
                    gap(6),
                    const Skeleton(width: 140, height: 11, alt: true),
                    if (i == 1) ...[
                      gap(12),
                      const Skeleton(height: 40, alt: true),
                    ],
                    gap(24),
                    const DashedDivider(),
                  ],
                ),
              ),
            ],
          ),
        ),
      gap(72),
      const Align(
        alignment: Alignment.centerLeft,
        child: Caption('LOADING EVENTS .', bold: true),
      ),
    ],
  );
}
