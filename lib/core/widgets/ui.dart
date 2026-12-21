import 'package:flutter/material.dart';
import 'package:nimbus/core/theme/nimbus_theme.dart';
import 'package:nimbus/core/theme/type.dart';
import 'package:flutter_svg/flutter_svg.dart';
export 'package:nimbus/core/widgets/receipt.dart';
export 'package:nimbus/core/widgets/lines.dart';
export 'package:nimbus/core/widgets/buttons.dart';
export 'package:nimbus/core/widgets/sticker.dart';
export 'package:nimbus/core/theme/palette.dart';
export 'package:nimbus/core/paint/icons.dart';
export 'package:nimbus/core/motion/motion.dart';
export 'package:nimbus/core/motion/shimmer.dart';

class NimbusLogo extends StatelessWidget {
  const NimbusLogo(this.width, {super.key, this.color});
  final double width;
  final Color? color;
  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/images/nimbus_logo.svg',
    width: width,
    height: width * 94.173 / 84,
    colorFilter: ColorFilter.mode(color ?? context.n.ink, BlendMode.srcIn),
    semanticsLabel: 'Nimbus',
  );
}

class Caption extends StatelessWidget {
  const Caption(
    this.text, {
    super.key,
    this.color,
    this.bold = false,
    this.center = false,
    this.tracking = 0,
  });
  final String text;
  final Color? color;
  final bool bold, center;
  final double tracking;
  @override
  Widget build(BuildContext context) => InkText(
    text,
    size: 12,
    bold: bold,
    center: center,
    tracking: tracking,
    height: 1.32,
    color: color ?? context.n.muted,
  );
}

class Barcode extends StatelessWidget {
  const Barcode({super.key, this.width = 150, this.height = 30, this.color});
  final double width, height;
  final Color? color;
  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(width, height),
    painter: _Barcode(color ?? context.n.ink),
  );
}

class _Barcode extends CustomPainter {
  _Barcode(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (double x = 0; x < size.width; x += 10) {
      for (final offset in [0, 3, 5, 8]) {
        canvas.drawRect(
          Rect.fromLTWH(x + offset, 0, offset == 0 ? 2 : 1, size.height),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_Barcode old) => old.color != color;
}
