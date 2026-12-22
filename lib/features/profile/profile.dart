import 'package:nimbus/core/widgets/confirm.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nimbus/core/theme/theme_mode.dart';
import 'package:nimbus/data/mock/campus.dart';
import 'package:nimbus/features/profile/theme_selector.dart';
import 'package:flutter/material.dart';
import 'package:nimbus/core/theme/nimbus_theme.dart';
import 'package:nimbus/core/theme/type.dart';
import 'package:nimbus/core/theme/spacing.dart';
import 'package:nimbus/core/widgets/ui.dart';
import 'package:nimbus/data/mock/fixtures.dart';
import 'package:nimbus/features/profile/student_pass.dart';
import 'package:go_router/go_router.dart';

class Profile extends ConsumerWidget {
  const Profile({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = context.n;
    return Slip(
      square: true,
      minHeight: 910,
      children: [
        const Caption('PROFILE', bold: true, tracking: 1),
        gap(10),
        const StudentPass(),
        gap(26),
        const DashedDivider(solid: true),
        gap(8),
        const Caption('NEXT RANK', bold: true, tracking: 1),
        gap(8),
        const InkText('5 points to reach #11'),
        gap(14),
        const DashedDivider(solid: true),
        gap(8),
        const Caption('CLUBS', bold: true, tracking: 1),
        for (final c in user.clubs) ...[
          gap(12),
          LeaderLine(c.name, '#${c.rank}', n.accent),
        ],
        gap(18),
        const DashedDivider(solid: true),
        gap(8),
        const Caption('RECENT ATTENDANCE', bold: true, tracking: 1),
        for (final a in historyItems.take(3)) ...[
          gap(9),
          LeaderLine(a.name.replaceAll('Session 3/8', 'S3'), '+10', n.accent),
          gap(6),
          const DashedDivider(),
        ],
        Row(
          children: [
            const Spacer(),
            TextLinkButton(
              'See all ${user.attended} >',
              () => context.push('/history'),
            ),
          ],
        ),
        gap(12),
        const DashedDivider(solid: true),
        gap(12),
        const ThemeSelector(),
        gap(20),
        SecondaryButton('LOG OUT', () async {
          if (!await confirm(
                context,
                'LOG OUT OF\nNIMBUS?',
                "You'll need your @nith.ac.in account to sign back in.",
                'LOG OUT',
                'CANCEL',
              ) ||
              !context.mounted) {
            return;
          }
          ref.read(campusProvider).admin = false;
          await ref.read(preferences).setBool('signed', false);
          if (context.mounted) {
            context.go('/sign-in');
          }
        }, color: n.danger),
      ],
    );
  }
}
