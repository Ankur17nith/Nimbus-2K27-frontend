import 'package:flutter/material.dart';
import 'package:nimbus/core/theme/nimbus_theme.dart';
import 'package:nimbus/core/theme/type.dart';
import 'package:nimbus/core/paint/icons.dart';
import 'package:nimbus/core/theme/spacing.dart';

class ReceiptTabs extends StatelessWidget {
  const ReceiptTabs(
    this.selected,
    this.select, {
    super.key,
    this.labels = const ['EVENTS', 'LEADERBOARD', 'PROFILE'],
  });
  final int selected;
  final ValueChanged<int> select;
  final List<String> labels;

  /// A bottom inset taller than this is a row of navigation buttons.
  static const buttonsMin = 32.0;
  @override
  Widget build(BuildContext context) {
    final n = context.n;
    // Only phones with on-screen back, home and menu buttons need room: the
    // strip grows by that inset. A gesture bar (up to about 24 px) or none at
    // all leaves the strip at its normal size.
    final system = MediaQuery.viewPaddingOf(context).bottom;
    final inset = system > buttonsMin ? system : 0.0;
    return Container(
      height: Spacing.tabs + inset,
      padding: EdgeInsets.only(bottom: inset),
      decoration: BoxDecoration(
        color: n.bg,
        border: Border(top: BorderSide(color: n.ink)),
      ),
      child: Row(
        children: List.generate(3, (i) {
          final color = i == selected ? n.accent : n.ink;
          return Expanded(
            child: Semantics(
              button: true,
              selected: selected == i,
              child: GestureDetector(
                onTap: () => select(i),
                behavior: HitTestBehavior.opaque,
                child: Column(
                  children: [
                    gap(10),
                    glyph(Mark.values[i], color),
                    gap(4),
                    InkText(
                      labels[i],
                      size: 12,
                      bold: i == selected,
                      color: color,
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
