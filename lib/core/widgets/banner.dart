import 'package:flutter/material.dart';
import 'package:nimbus/core/theme/nimbus_theme.dart';
import 'package:nimbus/core/theme/type.dart';
import 'package:nimbus/core/widgets/buttons.dart';

class OfflineBanner extends StatelessWidget {
  const OfflineBanner(this.message, this.retry, {super.key});
  final String message;
  final VoidCallback retry;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: context.n.card,
      border: Border.all(width: 2, color: context.n.ink),
    ),
    child: Row(
      children: [
        Icon(Icons.wifi_off, size: 22, color: context.n.ink),
        const SizedBox(width: 8),
        Expanded(
          child: InkText("You're offline.\n$message", size: 12, height: 1.3),
        ),
        SizedBox(
          width: 86,
          child: PrimaryButton(
            'RETRY',
            retry,
            height: 44,
            color: context.n.ink,
          ),
        ),
      ],
    ),
  );
}
