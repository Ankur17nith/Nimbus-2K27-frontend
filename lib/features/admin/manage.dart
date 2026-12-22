import 'package:nimbus/core/widgets/confirm.dart';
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
import 'package:nimbus/core/widgets/avatar.dart';

class Manage extends ConsumerStatefulWidget {
  const Manage(this.event, this.variant, {super.key});
  final Event event;
  final String variant;
  @override
  ConsumerState<Manage> createState() => _Manage();
}

class _Manage extends ConsumerState<Manage> {
  @override
  void initState() {
    super.initState();
    if (['end', 'cancel'].contains(widget.variant)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          finish();
        }
      });
    }
  }

  Future<void> finish() async {
    final e = widget.event;
    final cancel = widget.variant == 'cancel';
    final ok = await confirm(
      context,
      cancel ? 'CANCEL THIS\nEVENT?' : 'END THIS\nEVENT?',
      cancel
          ? 'It has not started. Students who saved it will see it as cancelled. This cannot be undone.'
          : 'Check-in closes now and the QR stops working. The 62 students who already checked in keep their points.',
      cancel ? 'CANCEL EVENT' : 'END EVENT',
      cancel ? 'KEEP EVENT' : 'KEEP IT OPEN',
      caption: 'CONFIRM · ${e.title.toUpperCase()}',
    );
    if (!mounted) return;
    if (ok) {
      final events = ref.read(campusProvider).managed;
      final index = events.indexWhere((item) => item.id == e.id);
      if (index >= 0) {
        events[index] = e.update(cancel ? Status.cancelled : Status.ended);
      }
      context.go(cancel ? '/admin/events?state=past' : '${manage(e)}/ended');
    } else if (cancel) {
      context.go('/admin/desk');
    }
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.event;
    final n = context.n;
    final path = manage(e);
    return Scaffold(
      body: Slip(
        backInset: 14,
        minHeight: 756,
        children: [
          BackLink(() => back(context), inset: 14),
          const Caption('ROBOTICS CLUB · LIVE'),
          gap(4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: InkText(e.title.toUpperCase(), size: 32)),
              Sticker('LIVE', solid: true, color: n.danger),
            ],
          ),
          gap(10),
          const DashedDivider(solid: true),
          gap(10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              const InkText('62', size: 64),
              space(20),
              const InkText('CHECKED IN'),
            ],
          ),
          gap(14),
          const Meter(62 / 80, height: 12),
          gap(6),
          Row(
            children: [
              const Flexible(
                flex: 8,
                fit: FlexFit.tight,
                child: Caption('62 OF 80 EXPECTED'),
              ),
              Flexible(
                flex: 9,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Caption(
                    'CLOSES ${e.end} · 1H 12M',
                    bold: true,
                    color: n.ink,
                  ),
                ),
              ),
            ],
          ),
          gap(14),
          const DashedDivider(solid: true),
          gap(16),
          PrimaryButton(
            'SHOW DYNAMIC QR',
            () => context.push('$path/qr'),
            height: 48,
          ),
          gap(10),
          Row(
            children: [
              Expanded(
                child: SecondaryButton(
                  'EXTEND WINDOW',
                  () => context.go('/admin/events?state=live'),
                  height: 48,
                ),
              ),
              space(10),
              Expanded(
                child: SecondaryButton(
                  'END EVENT',
                  finish,
                  height: 48,
                  color: n.danger,
                ),
              ),
            ],
          ),
          gap(18),
          const DashedDivider(solid: true),
          gap(12),
          const Caption('LATEST CHECK-INS', bold: true),
          gap(4),
          for (final person in checkedIn.take(4)) ...[
            SizedBox(
              height: 43,
              child: Row(
                children: [
                  Avatar(person.name[0]),
                  space(10),
                  Expanded(child: InkText(person.name)),
                  Caption(person.time),
                ],
              ),
            ),
            const DashedDivider(),
          ],
          gap(4),
          TextLinkButton(
            'VIEW ALL 62 ATTENDEES  ›',
            () => context.push('$path/attendees'),
            color: n.accent,
          ),
        ],
      ),
    );
  }
}
