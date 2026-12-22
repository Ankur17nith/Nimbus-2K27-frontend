import 'package:flutter/material.dart';
import 'package:nimbus/core/theme/nimbus_theme.dart';
import 'package:nimbus/core/theme/type.dart';
import 'package:nimbus/core/theme/spacing.dart';
import 'package:nimbus/core/widgets/ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nimbus/data/app_data.dart';
import 'package:nimbus/data/repositories/providers.dart';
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
    widget.edit != null
        ? "${source.time} – ${source.end}"
        : "${source.time.split(' ').first} – ${source.end.split(' ').first}",
  ].map((s) => TextEditingController(text: s)).toList();
  @override
  void dispose() {
    for (final c in values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> save(bool draft) async {
    final strings = values.map((v) => v.text.trim()).toList();
    for (int i = 0; i < strings.length; i++) {
      if (strings[i].isEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Fill all four fields.')));
        return;
      }
    }
    final times = strings.last
        .split(RegExp('[–-]'))
        .map((t) => t.trim())
        .toList();
    if (times.length != 2 || times.any((part) => part.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a start and end time.')),
      );
      return;
    }
    String label(String time, String period) =>
        RegExp(r'[aApP][mM]$').hasMatch(time) ? time : '$time $period';
    final event = Event(
      widget.edit?.id ?? 'club-${DateTime.now().microsecondsSinceEpoch}',
      strings.first,
      label(times.first, 'AM'),
      strings[1],
      day: strings[2],
      club: club,
      end: label(times.last, 'PM'),
      status: draft ? Status.draft : Status.live,
    );
    await ref.read(adminRepositoryProvider).saveEvent(event);
    await ref.read(appDataProvider.notifier).refresh();
    if (!mounted) return;
    context.go(draft ? '/admin/events' : '${manage(event)}/published');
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
      backInset: 10,
      minHeight: 560,
      children: [
        BackLink(() => back(context), inset: 10),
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
        PrimaryButton('PUBLISH EVENT', () => save(false), height: 48),
        gap(10),
        SecondaryButton('SAVE DRAFT', () => save(true), height: 48),
      ],
    ),
  );
}
