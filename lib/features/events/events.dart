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
  void select(int value) => setState(() => day = value);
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
        timeline(data),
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
          open: () => context.push(
            '/events/${Uri.encodeComponent(event.id)}',
            extra: event,
          ),
          scan: () => context.push('/scan?id=${event.id}'),
        ),
      const DashedDivider(solid: true),
      gap(14),
      const Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          InkText('5 EVENTS', size: 12),
          InkText('SUBTOTAL ....... +30 PTS', size: 12),
        ],
      ),
    ],
  );
}
