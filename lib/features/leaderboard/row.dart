import 'package:flutter/material.dart';
import 'package:nimbus/core/theme/nimbus_theme.dart';
import 'package:nimbus/core/theme/type.dart';
import 'package:nimbus/core/theme/spacing.dart';
import 'package:nimbus/core/widgets/ui.dart';
import 'package:nimbus/core/widgets/avatar.dart';
import 'package:nimbus/data/models/models.dart';

class RankRow extends StatelessWidget {
  const RankRow(
    this.entry,
    this.rank,
    this.progress, {
    super.key,
    this.club = false,
  });
  final LeaderEntry entry;
  final int rank;
  final Animation<double> progress;
  final bool club;
  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: 'Rank $rank, ${entry.name}',
    child: Column(
      children: [
        SizedBox(
          height: 37,
          child: Row(
            children: [
              SizedBox(width: 26, child: Caption('$rank', bold: true)),
              Avatar(entry.name.characters.firstOrNull ?? '?', square: club),
              space(12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: FittedBox(
                            alignment: Alignment.centerLeft,
                            fit: BoxFit.scaleDown,
                            child: InkText(entry.name),
                          ),
                        ),
                        if (!club) InkText('${entry.points}'),
                      ],
                    ),
                    gap(4),
                    if (!club)
                      Align(
                        alignment: Alignment.centerLeft,
                        // Scaling one solid bar only moves a cached layer,
                        // so the rise needs no repaint of the rows.
                        child: SizedBox(
                          width: 220 * entry.points / 560,
                          height: 4,
                          child: AnimatedBuilder(
                            animation: progress,
                            child: ColoredBox(color: context.n.ink),
                            builder: (_, bar) => Transform(
                              alignment: Alignment.centerLeft,
                              transform: Matrix4.diagonal3Values(
                                progress.value,
                                1,
                                1,
                              ),
                              child: bar,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const DashedDivider(),
      ],
    ),
  );
}
