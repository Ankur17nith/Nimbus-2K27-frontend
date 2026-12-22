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
  });
  final Widget child;
  final bool jaggedTop, jaggedBottom;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _Paper(jaggedTop, jaggedBottom, context.n.paper, context.n.dark),
    child: Padding(padding: padding, child: child),
  );
}

class _Paper extends CustomPainter {
  _Paper(this.top, this.bottom, this.fill, this.dark);
  final bool top, bottom, dark;
  final Color fill;
  @override
  void paint(Canvas canvas, Size size) {
    final path = receiptEdge(size, top: top, bottom: bottom);
    canvas.drawPath(path, Paint()..color = fill);
    if (dark) {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = Palette.outline
          ..strokeWidth = 1,
      );
    }
  }

  @override
  bool shouldRepaint(_Paper old) =>
      old.fill != fill ||
      old.top != top ||
      old.bottom != bottom ||
      old.dark != dark;
}
