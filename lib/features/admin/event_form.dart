import 'package:flutter/material.dart';
import 'package:nimbus/core/theme/nimbus_theme.dart';
import 'package:nimbus/core/theme/type.dart';
import 'package:nimbus/core/theme/spacing.dart';
import 'package:nimbus/core/widgets/ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:nimbus/data/mock/fixtures.dart';
import 'package:nimbus/data/models/models.dart';
import 'package:nimbus/features/admin/shell.dart';
import 'package:nimbus/core/widgets/input.dart';

class EventForm extends ConsumerStatefulWidget {
  const EventForm(this.variant, {super.key, this.edit});
  final String variant;
  final Event? edit;
  @override
  ConsumerState<EventForm> createState() => _EventForm();
}

class _EventForm extends ConsumerState<EventForm> {
  late final source = widget.edit ?? live;
  late final values = [
    source.title,
    source.venue,
    source.day,
    "${source.time.split(' ').first} – ${source.end.split(' ').first}",
  ].map((s) => TextEditingController(text: s)).toList();
  @override
  void dispose() {
    for (final c in values) {
      c.dispose();
    }
    super.dispose();
  }

  Widget field(int i) => InputField(
    const ['EVENT TITLE', 'VENUE', 'DATE', 'TIME'][i],
    values[i],
    focus: widget.variant == const ['title', 'venue', 'date', 'time'][i],
    dropdown: i == 1,
    options: {for (final e in schedule) e.venue}.toList(),
  );
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Slip(
      minHeight: 560,
      children: [
        SizedBox(height: 34, child: BackLink(() => back(context))),
        const InkText('NEW EVENT', size: 36),
        gap(4),
        const Caption('$club · it goes live when you publish'),
        gap(12),
        field(0),
        gap(8),
        field(1),
        gap(8),
        Row(
          children: [
            Expanded(child: field(2)),
            space(10),
            Expanded(child: field(3)),
          ],
        ),
        gap(8),
        LeaderLine('POINTS PER CHECK-IN', '+10 FIXED', context.n.accent, 12),
        gap(56),
        const PrimaryButton('PUBLISH EVENT', null, height: 48),
        gap(10),
        const SecondaryButton('SAVE DRAFT', null, height: 48),
      ],
    ),
  );
}
