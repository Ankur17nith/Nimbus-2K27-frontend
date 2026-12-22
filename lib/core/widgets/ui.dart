import 'package:nimbus/core/theme/spacing.dart';
import 'package:nimbus/core/motion/motion.dart';
import 'package:nimbus/core/widgets/receipt.dart';
import 'package:nimbus/core/paint/icons.dart';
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

class Slip extends StatelessWidget {
  const Slip({
    super.key,
    required this.children,
    this.printed,
    this.backInset = 0,
    this.minHeight = 722,
    this.square = false,
    this.footer = const [],
  });
  final List<Widget> children, footer;
  final bool? printed;
  final double minHeight, backInset;
  final bool square;
  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top.clamp(44, 100).toDouble();
    final paper = AnimatedSlide(
      duration: Motion.print,
      curve: const Cubic(.18, .82, .24, 1),
      offset: printed == false ? const Offset(0, -1.2) : Offset.zero,
      child: ReceiptPaper(
        scrollable: true,
        jaggedTop: !square,
        jaggedBottom: !square,
        child: _Printed(minHeight, backInset, children),
      ),
    );
    if (footer.isNotEmpty) {
      // A receipt with buttons below it keeps its own height and scrolls
      // together with those buttons.
      return SingleChildScrollView(
        child: RepaintBoundary(
          child: Padding(
            padding: EdgeInsets.fromLTRB(11, top, 11, 130),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [paper, ...footer],
            ),
          ),
        ),
      );
    }
    // The receipt stays fixed on screen. Only its printed content scrolls.
    return Padding(
      padding: EdgeInsets.fromLTRB(
        11,
        top,
        11,
        14 + MediaQuery.paddingOf(context).bottom,
      ),
      child: AnimatedSlide(
        duration: Motion.print,
        curve: const Cubic(.18, .82, .24, 1),
        offset: printed == false ? const Offset(0, -1.2) : Offset.zero,
        child: ReceiptPaper(
          scrollable: true,
          jaggedTop: !square,
          jaggedBottom: !square,
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: square ? 0 : 5),
            child: SingleChildScrollView(
              child: RepaintBoundary(
                child: _Printed(0, backInset, children),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Printed extends StatelessWidget {
  const _Printed(this.minHeight, this.backInset, this.children);
  final double minHeight, backInset;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Container(
    constraints: BoxConstraints(minHeight: minHeight),
    padding: EdgeInsets.fromLTRB(
      21,
      18 - backInset,
      21,
      minHeight == 722 || minHeight == 698 ? 8 : 16,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );
}

class BackLink extends StatelessWidget {
  const BackLink(this.tap, {super.key, this.inset = 0});
  final double inset;
  final VoidCallback tap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: tap,
      child: SizedBox(
        height: 44,
        child: Padding(
          padding: EdgeInsets.only(top: inset),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              glyph(Mark.back, context.n.ink, 20),
              const InkText('BACK'),
            ],
          ),
        ),
      ),
    ),
  );
}

class BlankReceipt extends StatelessWidget {
  const BlankReceipt(this.title, this.message, {super.key});
  final String title, message;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Container(
        width: 68,
        height: 68,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(width: 2, color: context.n.ink),
        ),
        child: Container(height: 2, width: 48, color: context.n.ink),
      ),
      gap(32),
      InkText(title, size: 28, center: true),
      gap(24),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: InkText(
          message,
          bold: false,
          center: true,
          color: context.n.muted,
          height: 1.15,
        ),
      ),
    ],
  );
}
