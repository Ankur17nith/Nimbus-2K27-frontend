import 'package:flutter/material.dart';
import 'package:nimbus/core/theme/nimbus_theme.dart';
import 'package:nimbus/core/theme/type.dart';
import 'package:nimbus/core/theme/spacing.dart';
import 'package:nimbus/core/widgets/ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
  Widget build(BuildContext context) {
    final e = widget.event;
    final n = context.n;
    final path = manage(e);
    return Scaffold(
      body: Slip(
        minHeight: 756,
        children: [
          SizedBox(height: 30, child: BackLink(() => back(context))),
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
              const Expanded(child: Caption('62 OF 80 EXPECTED')),
              Flexible(
                child: Caption(
                  'CLOSES ${e.end} · 1H 12M',
                  bold: true,
                  color: n.ink,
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
                  null,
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
