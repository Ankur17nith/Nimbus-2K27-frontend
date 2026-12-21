import 'package:flutter/material.dart';
import 'package:nimbus/core/theme/nimbus_theme.dart';
import 'package:nimbus/core/theme/type.dart';
import 'package:nimbus/core/theme/spacing.dart';
import 'package:nimbus/core/widgets/ui.dart';

class DayStrip extends StatelessWidget {
  const DayStrip(this.day, this.select, {super.key});
  final int day;
  final ValueChanged<int> select;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final strip = Row(
        children: List.generate(7, (i) {
          final selected = i + 15 == day;
          final color = selected ? context.n.paper : context.n.ink;
          return Expanded(
            child: Semantics(
              button: true,
              selected: selected,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => select(i + 15),
                child: AnimatedContainer(
                  duration: Motion.toggle,
                  height: MediaQuery.textScalerOf(context).scale(12) > 14
                      ? 60
                      : 54,
                  margin: const EdgeInsets.symmetric(horizontal: 1),
                  color: selected ? context.n.accent : Palette.clear,
                  child: Column(
                    children: [
                      gap(3),
                      Caption(
                        const [
                          'MON',
                          'TUE',
                          'WED',
                          'THU',
                          'FRI',
                          'SAT',
                          'SUN',
                        ][i],
                        color: selected ? color : context.n.muted,
                      ),
                      InkText('${15 + i}', size: 16, color: color),
                      gap(4),
                      if (i != 2 && i != 6)
                        Container(width: 4, height: 4, color: color),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      );
      if (box.maxWidth >= 308) return strip;
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        reverse: day >= 20,
        child: SizedBox(width: 308, child: strip),
      );
    },
  );
}
