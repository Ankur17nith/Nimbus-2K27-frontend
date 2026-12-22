import 'package:flutter/widgets.dart';
import 'package:nimbus/core/theme/nimbus_theme.dart';
import 'package:nimbus/core/theme/palette.dart';
import 'package:nimbus/core/paint/edge.dart';

class ReceiptPaper extends StatelessWidget {
  const ReceiptPaper({
    super.key,
    required this.child,
    this.jaggedTop = true,
    this.jaggedBottom = true,
    this.padding = EdgeInsets.zero,
    this.scrollable = false,
  });
  final Widget child;
  final bool jaggedTop, jaggedBottom, scrollable;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _Paper(
      jaggedTop,
      jaggedBottom,
      context.n.paper,
      context.n.dark,
      scrollable,
    ),
    child: Padding(padding: padding, child: child),
  );
}

class _Paper extends CustomPainter {
  _Paper(this.top, this.bottom, this.fill, this.dark, this.scrollable);
  final bool top, bottom, dark, scrollable;
  final Color fill;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = fill;
    final split = scrollable && top && bottom && size.height >= 12;
    if (split) {
      // Use a rectangle for the long body. Only the two ends need the
      // concave sawtooth fill as the receipt scrolls through the viewport.
      canvas.drawRect(Rect.fromLTRB(0, 5, size.width, size.height - 5), paint);
      canvas.drawPath(receiptBands(size), paint);
    }
    if (!split || dark) {
      final outline = receiptEdge(size, top: top, bottom: bottom);
      if (!split) canvas.drawPath(outline, paint);
      if (dark) {
        canvas.drawPath(
          outline,
          Paint()
            ..style = PaintingStyle.stroke
            ..color = Palette.outline
            ..strokeWidth = 1,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_Paper old) =>
      old.fill != fill ||
      old.scrollable != scrollable ||
      old.top != top ||
      old.bottom != bottom ||
      old.dark != dark;
}
