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

class _Beat extends InheritedNotifier<AnimationController> {
  const _Beat(AnimationController animation, {required super.child})
    : super(notifier: animation);
}

class Skeleton extends StatelessWidget {
  const Skeleton({
    super.key,
    this.width = double.infinity,
    this.height = 14,
    this.alt = false,
  });
  final double width, height;
  final bool alt;
  @override
  Widget build(BuildContext context) {
    final beat =
        context.dependOnInheritedWidgetOfExactType<_Beat>()?.notifier?.value ??
        0;
    return Container(
      width: width,
      height: height,
      color: Color.lerp(
        context.n.skeleton,
        context.n.alt,
        alt ? 1 - beat : beat,
      ),
    );
  }
}
