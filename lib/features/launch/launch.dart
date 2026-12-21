import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nimbus/core/theme/theme_mode.dart';
import 'package:flutter/material.dart';

import 'package:nimbus/core/theme/type.dart';
import 'package:nimbus/core/widgets/ui.dart';

class Launch extends ConsumerStatefulWidget {
  const Launch(this.stage, {super.key});
  final String stage;
  @override
  ConsumerState<Launch> createState() => _Launch();
}

class _Launch extends ConsumerState<Launch> {
  bool enlarge = false;
  @override
  void initState() {
    super.initState();
    enlarge = widget.stage == 'enlarge';
    if (widget.stage.isEmpty) animate();
  }

  Future<void> animate() async {
    await Future<void>.delayed(const Duration(milliseconds: 1300));
    if (!mounted) return;
    setState(() => enlarge = true);
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    if (mounted) {
      context.go(
        (ref.read(preferences).getBool('signed') ?? false)
            ? '/events'
            : '/sign-in',
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: LayoutBuilder(
      builder: (context, box) {
        final scale = (box.maxWidth / 390).clamp(.7, 1.0);
        return Align(
          alignment: const Alignment(0, .23),
          child: SizedBox(
            width: 310 * scale,
            height: (box.maxHeight - 104).clamp(0, 740),
            child: ReceiptPaper(
              padding: EdgeInsets.symmetric(horizontal: 32 * scale),
              child: Column(
                children: [
                  const Spacer(),
                  const FittedBox(
                    child: Caption('NIT HAMIRPUR · STUDENT ATTENDANCE'),
                  ),
                  const SizedBox(height: 16),
                  const DashedDivider(),
                  const Spacer(flex: 4),
                  AnimatedScale(
                    scale: enlarge ? 1100 / 84 : 1,
                    duration: const Duration(seconds: 1),
                    curve: Curves.easeOut,
                    child: const NimbusLogo(84),
                  ),
                  const SizedBox(height: 16),
                  const InkText('N I M B U S'),
                  const SizedBox(height: 8),
                  const Caption('BE THERE. GET COUNTED.'),
                  const Spacer(flex: 3),
                  const DashedDivider(),
                  const SizedBox(height: 18),
                  const Barcode(width: 120),
                  const SizedBox(height: 12),
                  const Caption('TXN 0001 · PRINTING...'),
                  const Spacer(),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}
