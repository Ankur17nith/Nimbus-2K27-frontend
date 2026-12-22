import 'package:nimbus/data/session.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nimbus/core/theme/theme_mode.dart';
import 'package:nimbus/core/motion/motion.dart';
import 'package:nimbus/data/mock/campus.dart';
import 'package:nimbus/data/models/models.dart';
import 'package:nimbus/data/repositories/providers.dart';
import 'package:nimbus/data/mock/fixtures.dart';
import 'package:nimbus/features/auth/sign_in.dart';

class Login extends ConsumerStatefulWidget {
  const Login(this.initial, {super.key});
  final String initial;
  @override
  ConsumerState<Login> createState() => _Login();
}

class _Login extends ConsumerState<Login> {
  late String state = widget.initial;
  Future<void> login({bool admin = false}) async {
    if (state.isEmpty || state == 'offline') {
      ref.read(campusProvider).admin = admin;
    }
    if (state == 'rejected') {
      setState(() => state = '');
      return;
    }
    if (state == 'success') {
      await enter();
      return;
    }
    setState(() => state = 'loading');
    final data = ref.read(campusProvider);
    try {
      final ok = await Future.wait<Object?>([
        ref.read(authRepositoryProvider).login(collegeEmail),
        Future<bool>.delayed(Motion.beat, () {
          if (mounted) setState(() => state = 'loading2');
          return true;
        }),
      ]);
      if (!mounted) return;
      setState(
        () => state = ok.first != null
            ? 'success'
            : data.network.offline
            ? 'offline'
            : 'rejected',
      );
      if (ok.first case final Session session) {
        // The role comes from the sign-in result, not from the screen.
        ref.read(isAdminProvider.notifier).set(session.admin);
        await Future<void>.delayed(Motion.beat);
        if (mounted) await enter();
      }
    } on StateError {
      if (mounted) setState(() => state = 'offline');
    }
  }

  Future<void> enter() async {
    await ref.read(preferences).setBool('signed', true);
    if (mounted) {
      context.go(ref.read(isAdminProvider) ? '/admin/desk' : '/events');
    }
  }

  @override
  Widget build(BuildContext context) => SignIn(
    login: login,
    state: state,
    loginAsAdmin: () => login(admin: true),
  );
}
