import 'package:flutter/material.dart';
import 'package:nimbus/core/theme/nimbus_theme.dart';
import 'package:nimbus/core/theme/type.dart';

class DashedDivider extends StatelessWidget {
  const DashedDivider({
    super.key,
    this.solid = false,
    this.dots = false,
    this.color,
  });
  final bool solid, dots;
  final Color? color;
  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size(double.infinity, 1),
    painter: _Dashes(
      color ?? (solid ? context.n.ink : context.n.hairline),
      solid,
      dots,
    ),
  );
}

class _Dashes extends CustomPainter {
  _Dashes(this.color, this.solid, this.dots);
  final Color color;
  final bool solid, dots;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final width = solid
        ? size.width
        : dots
        ? 1.0
        : 4.0;
    for (double x = 0; x < size.width; x += width + 3) {
      canvas.drawRect(
        Rect.fromLTWH(x, 0, width.clamp(0, size.width - x), 1),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_Dashes old) =>
      old.color != color || old.solid != solid || old.dots != dots;
}

class LeaderLine extends StatelessWidget {
  // Positional arguments keep receipt item lists compact.
  // ignore: use_key_in_widget_constructors
  const LeaderLine(this.label, [this.value = '', this.color, this.size = 14]);
  final String label, value;
  final Color? color;
  final double size;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      final width =
          MediaQuery.textScalerOf(context).scale(size) *
          .61 *
          (label.length + value.length);
      if (width + 20 > bounds.maxWidth) {
        return Wrap(
          alignment: WrapAlignment.spaceBetween,
          runSpacing: 4,
          children: [
            InkText(label, size: size),
            InkText(value, color: color, size: size),
          ],
        );
      }
      return Row(
        children: [
          InkText(label, size: size),
          const Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 6),
              child: DashedDivider(dots: true),
            ),
          ),
          InkText(value, color: color, size: size),
        ],
      );
    },
  );
}

class StatBlock extends StatelessWidget {
  const StatBlock(
    this.label,
    this.value, {
    super.key,
    this.color,
    this.size = 36,
    this.inverse = false,
  });
  final String value, label;
  final double size;
  final Color? color;
  final bool inverse;
  @override
  Widget build(BuildContext context) {
    final children = [
      InkText(label, size: 12, bold: false, color: context.n.muted),
      const SizedBox(height: 6),
      InkText(value, size: size, color: color),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: inverse ? children.reversed.toList() : children,
    );
  }
}
