import 'package:nimbus/features/auth/login.dart';
import 'package:nimbus/features/launch/launch.dart';
import 'package:nimbus/dev/state_gallery.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nimbus/core/theme/theme_mode.dart';
import 'package:nimbus/core/motion/motion.dart';
import 'package:nimbus/core/motion/transitions.dart';
import 'package:nimbus/core/widgets/tabs.dart';
import 'package:nimbus/data/mock/campus.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final prefs = ref.watch(preferences);
  final campus = ref.watch(campusProvider);
  final router = GoRouter(
    initialLocation: '/launch',
    redirect: (context, state) {
      final path = state.uri.path;
      if (path == '/launch' ||
          path == '/sign-in' ||
          kDebugMode && path == '/dev/states') {
        return null;
      }
      if (!(prefs.getBool('signed') ?? false)) return '/sign-in';
      if (path.startsWith('/admin') && !campus.admin) return '/events';
      return null;
    },
    routes: [
      screen('/launch', (_) => const Launch()),
      screen(
        '/sign-in',
        (s) => Login(s.uri.queryParameters['state'] ?? ''),
        duration: const Duration(milliseconds: 400),
      ),
      // Features
      if (kDebugMode) screen('/dev/states', (_) => const StateGallery()),
      for (final route in ['/events'])
        GoRoute(path: route, builder: (_, _) => const Scaffold()),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
GoRoute screen(
  String path,
  Widget Function(GoRouterState) build, {
  Offset? from,
  Duration duration = Motion.tab,
}) => GoRoute(
  path: path,
  pageBuilder: (_, state) =>
      page(state, build(state), from: from, duration: duration),
);

class TabShell extends StatelessWidget {
  const TabShell(this.index, this.child, {super.key});
  final int index;
  final Widget child;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: child,
    bottomNavigationBar: ReceiptTabs(
      index,
      (i) => context.go(['/events', '/leaderboard', '/profile'][i]),
    ),
  );
}
