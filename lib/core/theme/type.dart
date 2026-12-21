import 'package:flutter/widgets.dart';
import 'package:nimbus/core/theme/nimbus_theme.dart';

TextStyle printStyle(
  double size, {
  bool bold = true,
  Color? color,
  double height = 1.12,
  double tracking = 0,
}) => TextStyle(
  fontFamily: 'Courier Prime',
  fontSize: size,
  fontWeight: bold ? FontWeight.bold : FontWeight.normal,
  color: color,
  height: height,
  letterSpacing: tracking,
);

/// Text printed on a receipt, with optional tracking and line height.
class InkText extends StatelessWidget {
  const InkText(
    this.text, {
    super.key,
    this.size = 14,
    this.bold = true,
    this.color,
    this.center = false,
    this.height = 1.12,
    this.tracking = 0,
    this.underline = false,
  });
  final String text;
  final double size, height, tracking;
  final bool bold, center, underline;
  final Color? color;
  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: center ? TextAlign.center : null,
    style: printStyle(
      size,
      bold: bold,
      color: color ?? context.n.ink,
      height: height,
      tracking: tracking,
    ).copyWith(decoration: underline ? TextDecoration.underline : null),
  );
}
