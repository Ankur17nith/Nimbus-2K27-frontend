import 'package:flutter/material.dart';
import 'package:nimbus/core/theme/nimbus_theme.dart';
import 'package:nimbus/core/theme/type.dart';
import 'package:nimbus/core/theme/spacing.dart';
import 'package:nimbus/core/widgets/ui.dart';
import 'package:nimbus/data/mock/fixtures.dart';

class SignIn extends StatelessWidget {
  const SignIn({
    super.key,
    required this.login,
    this.state = '',
    this.loginAsAdmin,
  });
  final VoidCallback login;

  /// Demo only. A long press on the logo signs in as a club admin until the
  /// backend returns the role at sign-in.
  final VoidCallback? loginAsAdmin;
  final String state;
  @override
  Widget build(BuildContext context) {
    final n = context.n;
    final busy = state.startsWith('loading'),
        success = state == 'success',
        offline = state == 'offline';
    if (state == 'rejected') return Rejected(login);
    return Scaffold(
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          MediaQuery.paddingOf(context).top.clamp(60, 100),
          20,
          40,
        ),
        child: ReceiptPaper(
          padding: const EdgeInsets.fromLTRB(24, 36, 24, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SignHeader(onLongPress: loginAsAdmin),
              gap(21),
              const DashedDivider(),
              gap(20),
              InkText(
                success
                    ? 'SIGNED IN,\n${user.name.split(' ').first.toUpperCase()}.'
                    : 'BE THERE.\nGET COUNTED.',
                size: 32,
                height: 1.19,
              ),
              gap(8),
              SizedBox(
                height: 56,
                child: InkText(
                  success
                      ? '${user.roll} · CSE · SEM 5'
                      : 'Use your @nith.ac.in Google account.',
                  color: n.muted,
                  bold: false,
                  height: 1.43,
                ),
              ),
              const DashedDivider(),
              gap(16),
              for (final row in [
                ('1x SIGN-IN', 'FREE'),
                ('EVERY EVENT', '+10 PTS'),
                ('EXCUSES', '0'),
              ])
                SizedBox(
                  height: 24,
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: LeaderLine(
                      row.$1,
                      row.$2,
                      row.$2 == '+10 PTS' ? n.accent : null,
                      13,
                    ),
                  ),
                ),
              gap(7),
              const DashedDivider(),
              gap(24),
              AnimatedSwitcher(
                duration: Motion.toggle,
                child: busy
                    ? Container(
                        height: 52,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: n.skeleton,
                          border: Border.all(color: n.muted, width: 2),
                        ),
                        child: const InkText('SIGNING IN …'),
                      )
                    : offline
                    ? SecondaryButton('TRY AGAIN', login)
                    : success
                    ? PrimaryButton('CONTINUE', login)
                    : GoogleButton(login),
              ),
              gap(16),
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 34),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Caption(
                    busy
                        ? '${state == 'loading' ? '[#####-----]' : '[########--]'}  CHECKING @NITH.AC.IN'
                        : offline
                        ? 'NO CONNECTION. Check your network, then try again.'
                        : success
                        ? 'Verified with your @nith.ac.in account.'
                        : 'Only NIT Hamirpur student accounts can sign in.',
                    color: offline ? n.warning : null,
                    center: true,
                  ),
                ),
              ),
              gap(30),
              const DashedDivider(),
              gap(20),
              const Center(child: Barcode(width: 160, height: 34)),
              gap(8),
              const Center(child: Caption('TXN 0000 · NO SHOW, NO POINTS.')),
              gap(18),
              const Center(child: InkText('*** KEEP THIS SLIP ***', size: 12)),
            ],
          ),
        ),
      ),
    );
  }
}

class SignHeader extends StatelessWidget {
  const SignHeader({super.key, this.onLongPress});
  final VoidCallback? onLongPress;
  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      GestureDetector(onLongPress: onLongPress, child: const NimbusLogo(96)),
      Text(
        'NO. 0000\n${today.toUpperCase()}\n$clock',
        textAlign: TextAlign.right,
        style: printStyle(12, bold: false, height: 1.5, color: context.n.muted),
      ),
    ],
  );
}

class Rejected extends StatelessWidget {
  const Rejected(this.retry, {super.key});
  final VoidCallback retry;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(11, 44, 11, 44),
      child: ReceiptPaper(
        padding: const EdgeInsets.all(21),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SignHeader(),
            gap(18),
            const DashedDivider(),
            gap(34),
            Stack(
              children: [
                const InkText("THAT\nACCOUNT\nISN'T\nSUPPORTED.", size: 32),
                Align(
                  alignment: Alignment.topRight,
                  child: Sticker(
                    'NOT ELIGIBLE',
                    angle: -.07,
                    stamp: true,
                    color: context.n.danger,
                  ),
                ),
              ],
            ),
            gap(24),
            const InkText(
              "Personal accounts can't sign in. Use your college email, or ask at the help desk.",
              bold: false,
              height: 1.4,
            ),
            gap(16),
            const DashedDivider(),
            gap(12),
            const Caption('ACCOUNT', bold: true),
            const InkText(personalEmail),
            gap(30),
            PrimaryButton('TRY ANOTHER ACCOUNT', retry),
            gap(18),
            const Center(child: Caption('Help desk, Main Auditorium lobby')),
            gap(24),
            const DashedDivider(),
            gap(54),
            const Center(child: Caption('TXN 0000 · REJECTED')),
          ],
        ),
      ),
    ),
  );
}
