import 'package:flutter/material.dart';
import 'package:nimbus/core/theme/nimbus_theme.dart';
import 'package:nimbus/core/theme/type.dart';
import 'package:nimbus/core/theme/spacing.dart';
import 'package:nimbus/core/widgets/ui.dart';
import 'package:nimbus/data/models/models.dart';

class Details extends StatelessWidget {
  const Details(
    this.event,
    this.back,
    this.scan, {
    super.key,
    this.variant = '',
  });
  final Event event;
  final VoidCallback back, scan;
  final String variant;
  @override
  Widget build(BuildContext context) {
    final n = context.n;
    final attended = variant == 'attended' || event.status == Status.attended;
    if (variant.startsWith('loading')) {
      return Scaffold(
        body: Slip(
          children: [
            BackLink(back),
            ShimmerController(
              reverse: variant == 'loading2',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Skeleton(width: 100),
                  gap(10),
                  const Skeleton(height: 68, width: 238, alt: true),
                  for (int i = 0; i < 10; i++) ...[
                    gap(28),
                    Skeleton(alt: i.isOdd, width: i < 3 ? 200 : 310),
                    gap(10),
                    const DashedDivider(),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
    }
    final live = event.status == Status.live || variant == 'live';
    return Scaffold(
      body: Slip(
        minHeight: 756,
        children: [
          BackLink(back),
          gap(4),
          Caption(
            event.club.toUpperCase(),
            bold: true,
            color: n.accent,
            tracking: 1,
          ),
          gap(6),
          InkText(event.title.toUpperCase(), size: 32),
          gap(7),
          const DashedDivider(),
          gap(12),
          const Caption('WHEN', bold: true),
          gap(4),
          InkText(
            '${event.day.toUpperCase()} · ${event.sessions.isEmpty ? event.time : event.time.split(' ').first}${event.sessions.isEmpty ? '' : '–${event.end}'}',
          ),
          gap(10),
          const Caption('WHERE', bold: true),
          gap(4),
          InkText(event.venue.toUpperCase()),
          gap(13),
          if (event.description.isNotEmpty) ...[
            Caption(event.description),
            gap(14),
          ],
          LeaderLine(
            'ATTENDANCE',
            attended ? '+10 EARNED' : '+10 PTS',
            n.accent,
          ),
          gap(14),
          if (attended)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                glyph(Mark.tick, n.success, 18),
                InkText(' ATTENDED 2:04 PM', color: n.success),
              ],
            )
          else if (live)
            PrimaryButton('MARK ATTENDANCE', scan, height: 48)
          else
            Container(
              height: 48,
              alignment: Alignment.center,
              color: n.skeleton,
              child: const InkText('OPENS IN 2H 15M'),
            ),
          gap(18),
          const DashedDivider(solid: true),
          if (event.sessions.isNotEmpty) ...[
            gap(10),
            const LeaderLine('SERIES SCHEDULE', '6 SESSIONS', null, 12),
            gap(4),
            for (int i = 0; i < event.sessions.length; i++) ...[
              SizedBox(
                height: 37,
                child: Row(
                  children: [
                    Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i < (attended ? 5 : 4) ? n.ink : n.paper,
                        border: Border.all(
                          width: 1.5,
                          color: i == 4
                              ? n.accent
                              : i == 5
                              ? n.hairline
                              : n.ink,
                        ),
                      ),
                    ),
                    space(10),
                    InkText('SESSION ${i + 1}', bold: i == 4),
                    space(14),
                    Caption(event.sessions[i]),
                    const Spacer(),
                    if (i == 4 && !attended)
                      const Sticker('TODAY', angle: .05)
                    else if (i < (attended ? 5 : 4)) ...[
                      glyph(Mark.tick, n.success, 15),
                      Caption(' ATTENDED', bold: true, color: n.success),
                    ] else
                      const Caption('UPCOMING', bold: true),
                  ],
                ),
              ),
              if (i < 5) const DashedDivider(),
            ],
            gap(12),
            const DashedDivider(solid: true),
            gap(10),
            InkText(
              attended ? 'ATTENDED 5 OF 5 · +50 PTS' : 'ATTENDED 4 OF 4 SO FAR',
            ),
            gap(10),
          ],
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [Barcode(width: 120, height: 22), Caption('TXN 0038')],
          ),
        ],
      ),
    );
  }
}
