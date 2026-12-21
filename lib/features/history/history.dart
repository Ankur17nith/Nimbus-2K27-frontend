import 'package:flutter/material.dart';
import 'package:nimbus/core/theme/nimbus_theme.dart';
import 'package:nimbus/core/theme/type.dart';
import 'package:nimbus/core/theme/spacing.dart';
import 'package:nimbus/core/widgets/ui.dart';
import 'package:nimbus/data/mock/fixtures.dart';
import 'package:go_router/go_router.dart';

class History extends StatefulWidget {
  const History(this.variant, {super.key});
  final String variant;
  @override
  State<History> createState() => _History();
}

class _History extends State<History> {
  int month = 0;
  @override
  Widget build(BuildContext context) {
    final n = context.n;
    final name = const ['DECEMBER', 'NOVEMBER', 'OCTOBER', 'SEPTEMBER'][month];
    final rows = historyItems;
    return Scaffold(
      body: Slip(
        minHeight: 756,
        children: [
          BackLink(
            () => context.canPop() ? context.pop() : context.go('/profile'),
          ),
          const InkText('ATTENDANCE', size: 36),
          gap(6),
          Caption('${user.attended} out of 52 events · ${user.points} points'),
          gap(12),
          Container(
            height: 44,
            decoration: BoxDecoration(
              border: Border.all(color: n.ink, width: 2),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final step in [1, 0, -1])
                  if (step == 0)
                    InkText(name)
                  else
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () =>
                          setState(() => month = (month + step).clamp(0, 3)),
                      child: SizedBox(
                        width: 44,
                        child: Center(
                          child: glyph(step > 0 ? Mark.back : Mark.next, n.ink),
                        ),
                      ),
                    ),
              ],
            ),
          ),
          gap(12),
          Container(
            color: n.ink,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Caption(name, color: n.paper, bold: true, tracking: 1),
                Caption('5 EVENTS · +50 PTS', color: n.paper),
              ],
            ),
          ),
          for (final a in rows) ...[
            if (rows.indexOf(a) == 0 ||
                rows[rows.indexOf(a) - 1].day != a.day) ...[
              gap(14),
              LeaderLine(a.day, '', n.muted, 12),
            ] else
              const DashedDivider(),
            gap(12),
            Row(
              children: [
                Container(
                  width: 16,
                  height: 16,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: n.bg,
                    border: Border.all(width: 1.5, color: n.ink),
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: n.ink,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                space(12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: InkText(a.name)),
                          InkText('+10', color: n.accent),
                        ],
                      ),
                      gap(5),
                      Caption('${a.time} · ${a.venue}'),
                    ],
                  ),
                ),
              ],
            ),
            gap(8),
          ],
          gap(16),
          const Caption("Missed it? There's always the next one."),
        ],
      ),
    );
  }
}
