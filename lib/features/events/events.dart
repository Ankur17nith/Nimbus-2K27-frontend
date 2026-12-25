import 'dart:async';

import 'package:nimbus/core/widgets/banner.dart';
import 'package:flutter/material.dart';
import 'package:nimbus/core/theme/nimbus_theme.dart';
import 'package:nimbus/core/theme/type.dart';
import 'package:nimbus/core/theme/spacing.dart';
import 'package:nimbus/core/widgets/ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nimbus/data/mock/campus.dart';
import 'package:nimbus/data/app_data.dart';
import 'package:nimbus/data/models/app_data.dart';
import 'package:nimbus/data/repositories/providers.dart';
import 'package:nimbus/data/mock/fixtures.dart';
import 'package:nimbus/data/models/models.dart';
import 'package:nimbus/core/widgets/avatar.dart';
import 'package:nimbus/features/events/day_strip.dart';
import 'package:nimbus/features/events/event_row.dart';
import 'package:nimbus/features/events/feedback.dart';
import 'package:nimbus/core/theme/theme_mode.dart';
import 'package:nimbus/data/session.dart';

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
  bool feedbackDialogOpen = false;
  @override
  void initState() {
    super.initState();
    variant = widget.variant;
    if (variant == 'many') items = schedule;
    if (variant == 'two') {
      items = items.take(4).toList();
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
      final result = await ref.read(eventsRepositoryProvider).events(value);
      await ref.read(appDataProvider.notifier).refresh();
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

  final liveKey = GlobalKey();
  String? seenLive;

  /// Brings the live event into view whenever a different event goes live.
  void followLive() {
    final id = items.where((e) => e.status == Status.live).firstOrNull?.id;
    if (id == seenLive) return;
    seenLive = id;
    if (id == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = liveKey.currentContext;
      if (!mounted || target == null) return;
      Scrollable.ensureVisible(
        target,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        duration: Motion.push,
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(appDataProvider, (_, next) => queueFeedback(next));
    final data = ref.watch(campusProvider);
    final app = ref.watch(appDataProvider);
    queueFeedback(app);
    final shown = !loading && variant != 'empty' && variant != 'offline';
    if (shown) followLive();
    return Slip(
      header: [
        gap(10),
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
      ],
      tail: [if (shown) ...summary(app)],
      children: [
        AnimatedSwitcher(
          duration: Motion.beat,
          child: loading
              ? ShimmerController(
                  reverse: variant == 'loading2',
                  child: const EventSkeleton(),
                )
              : variant == 'empty'
              ? empty()
              : variant == 'offline'
              ? saved()
              : timeline(data, app),
        ),
      ],
    );
  }

  void queueFeedback(AppData app) {
    if (!mounted || feedbackDialogOpen) return;
    final ids = <String>{
      ...app.events.map((event) => event.id),
      ...app.managed.map((event) => event.id),
    };
    for (final id in ids) {
      final event = app.find(id);
      if (event == null ||
          event.status != Status.ended ||
          !app.confirmed.contains(id) ||
          ref.read(feedbackPromptedProvider).contains(id)) {
        continue;
      }
      feedbackDialogOpen = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          feedbackDialogOpen = false;
          return;
        }
        if (!ref.read(feedbackPromptedProvider.notifier).markPrompted(id)) {
          feedbackDialogOpen = false;
          return;
        }
        unawaited(presentFeedback(event));
      });
      return;
    }
  }

  Future<void> presentFeedback(Event event) async {
    feedbackDialogOpen = true;
    try {
      final prefs = ref.read(preferences);
      final key = 'feedback_submitted_${event.id}';
      if (prefs.getBool(key) != true) {
        final submitted = await showEventFeedback(context, event);
        if (submitted) await prefs.setBool(key, true);
      }
    } finally {
      if (mounted) {
        feedbackDialogOpen = false;
        queueFeedback(ref.read(appDataProvider));
      }
    }
  }

  Widget saved() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      OfflineBanner('Showing saved events.', () => select(day)),
      gap(16),
      const DashedDivider(),
      gap(14),
      const LeaderLine('PENDING SYNC', '', null, 12),
      gap(10),
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(border: Border.all(color: context.n.ink)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkText('$clock  ${live.title}'),
            gap(6),
            const Caption('Scan saved. Retrying when online.'),
            gap(12),
            const Wrap(
              children: [Sticker('PENDING'), Caption(' +10 PTS ON SYNC')],
            ),
          ],
        ),
      ),
      const Caption('SAVED · TODAY', bold: true),
      for (final e in schedule.take(5).where((e) => e != live)) ...[
        gap(14),
        Row(
          children: [
            SizedBox(width: 72, child: Caption(e.time, bold: true)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [InkText(e.title), Caption(e.venue)],
              ),
            ),
            if (e.status != Status.attended)
              InkText('+10', color: context.n.accent),
          ],
        ),
        gap(6),
        const DashedDivider(),
      ],
      gap(36),
      const Caption('Saved 10:31 AM. Live status unavailable offline.'),
    ],
  );
  Widget empty() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      gap(60),
      const DashedDivider(solid: true),
      gap(12),
      Caption(
        '${const ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'][day - 15]} $day DEC',
        bold: true,
      ),
      gap(26),
      Stack(
        children: [
          const InkText('QUIET\nDAY.', size: 64),
          Align(
            alignment: Alignment.topRight,
            child: Sticker(
              'NO ITEMS',
              color: context.n.muted,
              angle: -.07,
              stamp: true,
            ),
          ),
        ],
      ),
      gap(12),
      const InkText(
        'Nothing printed for today. Go touch grass.',
        bold: false,
        height: 1.42,
      ),
      gap(24),
      const DashedDivider(),
      gap(14),
      const Caption('NEXT UP', bold: true),
      gap(6),
      const InkText('Mon 22 Dec, 4:00 PM', size: 16),
      gap(6),
      Caption('${schedule[5].title} · ${schedule[5].venue}'),
      gap(24),
      PrimaryButton('GO THERE', () => select(20)),
      gap(28),
      const DashedDivider(solid: true),
      gap(12),
      const LeaderLine('0 EVENTS', '+0 PTS'),
    ],
  );
  Widget timeline(Campus data, AppData app) => Column(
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
          key: event == items.where((e) => e.status == Status.live).firstOrNull
              ? liveKey
              : null,
          event,
          items.indexOf(event),
          dual: variant == 'two',
          last: event == items.last,
          checked:
              app.confirmed.contains(event.id) ||
              variant == 'after' && event.id == live.id,
          pending:
              app.pending.contains(event.id) ||
              variant == 'pending' && event.id == live.id,
          open: () {
            data.simulation = variant == 'two' ? event : null;
            context.push(
              '/events/${Uri.encodeComponent(event.id)}',
              extra:
                  app.confirmed.contains(event.id) ||
                      variant == 'after' && event.id == live.id
                  ? event.update(Status.attended)
                  : event,
            );
          },
          scan: () {
            data.simulation = variant == 'two' ? event : null;
            context.push('/scan?id=${event.id}');
          },
        ),
      gap(12),
    ],
  );

  List<Widget> summary(AppData data) => [
    gap(8),
    const DashedDivider(solid: true),
    gap(10),
    Wrap(
      alignment: WrapAlignment.spaceBetween,
      runSpacing: 4,
      children: [
        InkText(
          variant == 'after' || data.confirmed.isNotEmpty
              ? '2 OF 5 DONE'
              : variant == 'pending' || data.pending.isNotEmpty
              ? '1 WAITING'
              : variant == 'two'
              ? '5 EVENTS'
              : '${items.length} EVENTS',
          size: 12,
        ),
        InkText(
          variant == 'after' || data.confirmed.isNotEmpty
              ? 'EARNED TODAY ....... +20 PTS'
              : 'SUBTOTAL ....... +${variant == 'pending'
                    ? 10
                    : items.length > 5
                    ? 70
                    : 30} PTS',
          size: 12,
        ),
      ],
    ),
    gap(10),
    const Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [Barcode(height: 24), Caption('TXN 0040')],
    ),
    gap(8),
    const Caption('*** THANKS FOR SHOWING UP ***', center: true, bold: true),
  ];
}

class EventSkeleton extends StatelessWidget {
  const EventSkeleton({super.key});
  @override
  Widget build(BuildContext context) => Stack(
    children: [
      const Positioned(
        left: 70,
        top: 46,
        height: 336,
        child: Skeleton(width: 4, height: 336),
      ),
      Column(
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
                  const Skeleton.circle(16),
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
      ),
    ],
  );
}
