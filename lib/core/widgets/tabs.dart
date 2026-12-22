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
  @override
  Widget build(BuildContext context) {
    final n = context.n;
    // Phones with on-screen buttons or a gesture bar draw over the bottom of
    // the app, so the strip grows by that inset and keeps its labels clear.
    final inset = MediaQuery.viewPaddingOf(context).bottom;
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
