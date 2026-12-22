import 'package:flutter/material.dart';
import 'package:nimbus/core/theme/nimbus_theme.dart';
import 'package:nimbus/core/theme/type.dart';
import 'package:nimbus/core/theme/palette.dart';

class Sticker extends StatelessWidget {
  const Sticker(
    this.label, {
    super.key,
    this.angle = 0,
    this.solid = false,
    this.color,
    this.stamp = false,
  });
  final String label;
  final double angle;
  final bool solid, stamp;
  final Color? color;
  @override
  Widget build(BuildContext context) {
    final ink = color ?? context.n.accent;
    final border = Border.all(color: ink, width: stamp ? 3 : 1.5);
    return Transform.rotate(
      angle: angle,
      child: Container(
        padding: EdgeInsets.all(stamp ? 2 : 0),
        decoration: BoxDecoration(
          color: solid ? ink : context.n.paper,
          border: border,
        ),
        child: Container(
          padding: EdgeInsets.symmetric(
            vertical: stamp ? 10 : 3,
            horizontal: 10,
          ),
          decoration: BoxDecoration(
            border: stamp ? Border.all(color: ink) : null,
          ),
          child: InkText(
            label,
            color: solid ? Palette.white : ink,
            size: stamp ? 16 : 12,
          ),
        ),
      ),
    );
  }
}
