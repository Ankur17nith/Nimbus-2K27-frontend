import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:nimbus/core/motion/motion.dart';

CustomTransitionPage<void> page(
  GoRouterState state,
  Widget child, {
  Offset? from,
  Duration duration = Motion.action,
}) => CustomTransitionPage(
  key: state.pageKey,
  child: child,
  transitionDuration: from == null ? duration : Motion.push,
  reverseTransitionDuration: from == null ? duration : Motion.push,
  transitionsBuilder: (context, animation, secondary, child) {
    final curve = animation.drive(CurveTween(curve: Curves.easeOut));
    if (from == null) return FadeTransition(opacity: curve, child: child);
    return SlideTransition(
      position: Tween(begin: from, end: Offset.zero).animate(curve),
      child: child,
    );
  },
);
