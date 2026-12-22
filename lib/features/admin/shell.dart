import 'package:flutter/material.dart';
import 'package:nimbus/core/theme/nimbus_theme.dart';
import 'package:nimbus/core/theme/type.dart';
import 'package:nimbus/core/theme/spacing.dart';
import 'package:nimbus/core/widgets/ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nimbus/data/mock/campus.dart';
import 'package:nimbus/data/mock/fixtures.dart';
import 'package:nimbus/data/models/models.dart';
import 'package:nimbus/core/widgets/tabs.dart';

class AdminShell extends ConsumerWidget {
  const AdminShell(this.index, this.child, {super.key});
  final int index;
  final Widget child;
  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: child,
    bottomNavigationBar: ReceiptTabs(index, (tab) {
      final current =
          ref
              .read(campusProvider)
              .managed
              .where((e) => e.status == Status.live)
              .firstOrNull ??
          live;
      context.go(
        [
          GoRouterState.of(context).uri.path == '/admin/desk'
              ? '/admin/events'
              : '/admin/desk',
          '${manage(current)}/attendees?reports=1',
          '/admin/profile',
        ][tab],
      );
    }, labels: const ['EVENTS', 'REPORTS', 'PROFILE']),
  );
}

class AdminHeader extends StatelessWidget {
  const AdminHeader(this.title, this.subtitle, {super.key, this.badge = false});
  final String title, subtitle;
  final bool badge;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Caption('CLUB DESK · ROBOTICS CLUB'),
      gap(2),
      Row(
        children: [
          Expanded(child: InkText(title, size: 36)),
          if (badge) const Sticker('ADMIN'),
        ],
      ),
      gap(4),
      Caption(subtitle),
      gap(12),
    ],
  );
}

void back(BuildContext context, [String fallback = '/admin/desk']) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(fallback);
  }
}

String manage(Event e) => '/admin/events/${e.id}';

class Meter extends StatelessWidget {
  const Meter(this.progress, {super.key, this.height = 10, this.color});
  final double progress, height;
  final Color? color;
  @override
  Widget build(BuildContext context) => Container(
    height: height,
    decoration: BoxDecoration(
      border: Border.all(color: context.n.ink, width: 1.5),
    ),
    alignment: Alignment.centerLeft,
    child: FractionallySizedBox(
      widthFactor: progress.clamp(0, 1),
      child: ColoredBox(
        color: color ?? context.n.accent,
        child: const SizedBox.expand(),
      ),
    ),
  );
}

class NewButton extends StatelessWidget {
  const NewButton({super.key});
  @override
  Widget build(BuildContext context) => PrimaryButton(
    '+ NEW EVENT',
    () => context.push('/admin/events/new'),
    height: 48,
  );
}
