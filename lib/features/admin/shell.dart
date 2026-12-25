import 'package:flutter/material.dart';
import 'package:nimbus/core/theme/nimbus_theme.dart';
import 'package:nimbus/core/theme/type.dart';
import 'package:nimbus/core/theme/spacing.dart';
import 'package:nimbus/core/widgets/ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nimbus/data/api/client.dart';
import 'package:nimbus/data/session.dart';
import 'package:nimbus/data/models/models.dart';
import 'package:nimbus/core/widgets/tabs.dart';

class AdminShell extends StatelessWidget {
  const AdminShell(this.index, this.child, {super.key, this.resize = true});
  final int index;
  final Widget child;
  final bool resize;
  @override
  Widget build(BuildContext context) => Scaffold(
    resizeToAvoidBottomInset: resize,
    body: child,
    bottomNavigationBar: ReceiptTabs(
      index,
      (tab) => context.go(
        const ['/admin/events', '/admin/desk', '/admin/profile'][tab],
      ),
      labels: const ['EVENTS', 'DESK', 'PROFILE'],
    ),
  );
}

class AdminHeader extends ConsumerWidget {
  const AdminHeader(this.title, this.subtitle, {super.key, this.badge = false});
  final String title, subtitle;
  final bool badge;
  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Caption('CLUB DESK · ${ref.watch(clubProvider).toUpperCase()}'),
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

/// Runs [action] and shows why it failed. Returns whether it worked.
Future<bool> attempt(
  BuildContext context,
  Future<void> Function() action,
) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    await action();
    return true;
  } on ApiException catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(failure(e))));
  } on StateError catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(failure(e))));
  }
  return false;
}

/// How full an event is, or null when the club gave no expected number.
double? turnout(Event e) => e.expected == null ? null : e.count / e.expected!;

String manage(Event e) => '/admin/events/${e.id}';
String editor(Event e) => '${manage(e)}/edit';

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
