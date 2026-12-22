import 'package:flutter/widgets.dart';
import 'package:nimbus/core/motion/motion.dart';
import 'package:nimbus/core/theme/nimbus_theme.dart';

class ShimmerController extends StatefulWidget {
  const ShimmerController({
    super.key,
    required this.child,
    this.reverse = false,
  });
  final Widget child;
  final bool reverse;
  @override
  State<ShimmerController> createState() => _Shimmer();
}

class _Shimmer extends State<ShimmerController>
    with SingleTickerProviderStateMixin {
  late final controller = AnimationController(
    vsync: this,
    duration: Motion.beat,
    value: widget.reverse ? 1 : 0,
  )..repeat(reverse: true);
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      RepaintBoundary(child: _Beat(controller, child: widget.child));
}

class _Beat extends InheritedWidget {
  const _Beat(this.animation, {required super.child});
  final Animation<double> animation;

  @override
  bool updateShouldNotify(_Beat old) => animation != old.animation;
}

class Skeleton extends StatelessWidget {
  const Skeleton({
    super.key,
    this.width = double.infinity,
    this.height = 14,
    this.alt = false,
  }) : circular = false;
  const Skeleton.circle(double diameter, {super.key, this.alt = false})
    : width = diameter,
      height = diameter,
      circular = true;
  final double width, height;
  final bool alt, circular;
  @override
  Widget build(BuildContext context) {
    final beat =
        context.dependOnInheritedWidgetOfExactType<_Beat>()?.animation ??
        const AlwaysStoppedAnimation<double>(0);
    final ink = context.n;
    return CustomPaint(
      size: Size(width, height),
      painter: _Pulse(beat, ink.skeleton, ink.alt, alt, circular),
    );
  }
}

// A change in ink only needs paint. Keep the placeholder geometry intact.
class _Pulse extends CustomPainter {
  _Pulse(this.beat, this.start, this.end, this.reverse, this.circular)
    : super(repaint: beat);
  final Animation<double> beat;
  final Color start, end;
  final bool reverse, circular;

  @override
  void paint(Canvas canvas, Size size) {
    final t = reverse ? 1 - beat.value : beat.value;
    final paint = Paint()..color = Color.lerp(start, end, t)!;
    if (circular) {
      canvas.drawCircle(size.center(Offset.zero), size.shortestSide / 2, paint);
    } else {
      canvas.drawRect(Offset.zero & size, paint);
    }
  }

  @override
  bool shouldRepaint(_Pulse old) =>
      beat != old.beat ||
      start != old.start ||
      end != old.end ||
      reverse != old.reverse ||
      circular != old.circular;
}
