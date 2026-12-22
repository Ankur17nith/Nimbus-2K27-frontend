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
import 'package:nimbus/features/admin/desk.dart';
import 'package:nimbus/features/admin/event_time.dart';
import 'package:nimbus/features/admin/shell.dart';
import 'package:nimbus/core/paint/icons.dart';
import 'package:nimbus/core/widgets/confirm.dart';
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

  /// The event being edited, or null for a new one.
  Event? get edit => widget.edit;

  Future<void> save(Status status) async {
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
      snack('Enter a start and end time.');
      return;
    }
    String label(String time, String period) =>
        RegExp(r'[aApP][mM]$').hasMatch(time) ? time : '$time $period';
    final start = label(times.first, 'AM'), end = label(times.last, 'PM');
    final problem = timeError(start, end);
    if (problem != null) {
      snack(problem);
      return;
    }
    final event = Event(
      widget.edit?.id ?? 'club-${DateTime.now().microsecondsSinceEpoch}',
      strings.first,
      start,
      strings[1],
      day: strings[2],
      club: club,
      end: end,
      description: edit?.description ?? '',
      sessions: edit?.sessions ?? const [],
      status: status,
    );
    await ref.read(adminRepositoryProvider).saveEvent(event);
    await ref.read(appDataProvider.notifier).refresh();
    if (!mounted) return;
    if (status == Status.live) {
      context.go('${manage(event)}/published');
      return;
    }
    if (edit != null) snack('Changes saved.');
    context.go('/admin/events');
  }

  Future<void> cancel(Event e) async {
    final ok = await confirm(
      context,
      'CANCEL THIS\nEVENT?',
      'It has not started. Students who saved it will see it as cancelled. This cannot be undone.',
      'CANCEL EVENT',
      'KEEP EVENT',
      caption: 'CONFIRM · ${e.title.toUpperCase()}',
    );
    if (!ok || !mounted) return;
    await ref.read(adminRepositoryProvider).closeEvent(e.id, cancel: true);
    await ref.read(appDataProvider.notifier).refresh();
    if (mounted) context.go('/admin/events?state=past');
  }

  List<Widget> actions() {
    final e = edit;
    if (e == null) {
      return [
        PrimaryButton('PUBLISH EVENT', () => save(Status.live), height: 48),
        gap(10),
        SecondaryButton('SAVE DRAFT', () => save(Status.draft), height: 48),
      ];
    }
    if (e.status == Status.draft) {
      return [
        PrimaryButton('PUBLISH EVENT', () => save(Status.live), height: 48),
        gap(10),
        SecondaryButton('SAVE CHANGES', () => save(Status.draft), height: 48),
      ];
    }
    return [
      PrimaryButton('SAVE CHANGES', () => save(e.status), height: 48),
      gap(10),
      SecondaryButton(
        'CANCEL EVENT',
        () => cancel(e),
        height: 48,
        color: context.n.danger,
      ),
    ];
  }

  void snack(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<String?> pickDate() async {
    final now = DateTime.now();
    final first = DateTime(now.year, now.month, now.day);
    final current = parseDay(values[2].text, now.year) ?? first;
    final picked = await showDatePicker(
      context: context,
      initialDate: current.isBefore(first) ? first : current,
      firstDate: first,
      lastDate: first.add(const Duration(days: 365)),
      helpText: 'EVENT DATE',
      builder: pickerTheme,
    );
    return picked == null ? null : dayLabel(picked);
  }

  Future<String?> pickTimes() async {
    final parts = values[3].text.split(RegExp('[–-]')).map((t) => t.trim());
    final start = await showTimePicker(
      context: context,
      initialTime:
          parseTime(parts.first) ?? const TimeOfDay(hour: 10, minute: 30),
      helpText: 'START TIME',
      builder: pickerTheme,
    );
    if (start == null || !mounted) return null;
    final startText = timeLabel(context, start);
    final later = start.replacing(hour: (start.hour + 1) % 24);
    final end = await showTimePicker(
      context: context,
      initialTime: later,
      helpText: 'END TIME · AFTER $startText',
      builder: pickerTheme,
    );
    if (end == null || !mounted) return null;
    final endText = timeLabel(context, end);
    final problem = timeError(startText, endText);
    if (problem != null) {
      snack(problem);
      return null;
    }
    return '$startText – $endText';
  }

  Widget field(int i) => InputField(
    const ['EVENT TITLE', 'VENUE', 'DATE', 'TIME'][i],
    values[i],
    focus: widget.variant == const ['title', 'venue', 'date', 'time'][i],
    dropdown: i == 1,
    picker: i == 2
        ? pickDate
        : i == 3
        ? pickTimes
        : null,
    pickerIcon: i == 2
        ? glyph(Mark.calendar, context.n.ink, 17)
        : i == 3
        ? glyph(Mark.clock, context.n.ink, 17)
        : null,
    options: {for (final e in schedule) e.venue}.toList(),
  );
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Slip(
      backInset: 10,
      minHeight: 560,
      children: [
        BackLink(() => back(context), inset: 10),
        InkText(edit == null ? 'NEW EVENT' : 'EDIT EVENT', size: 36),
        gap(4),
        Row(
          children: [
            Expanded(
              child: Caption(
                edit == null
                    ? '$club · it goes live when you publish'
                    : edit!.status == Status.draft
                    ? '$club · not published yet'
                    : '$club · students can see it',
              ),
            ),
            if (edit != null) EventStatus(edit!),
          ],
        ),
        gap(12),
        field(0),
        gap(8),
        field(1),
        gap(8),
        field(2),
        gap(8),
        field(3),
        gap(8),
        LeaderLine('POINTS PER CHECK-IN', '+10 FIXED', context.n.accent, 12),
        gap(36),
        ...actions(),
      ],
    ),
  );
}
