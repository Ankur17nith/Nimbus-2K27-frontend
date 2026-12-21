import 'package:nimbus/data/mock/display_codes.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:nimbus/core/theme/nimbus_theme.dart';
import 'package:nimbus/core/theme/type.dart';
import 'package:nimbus/core/theme/spacing.dart';
import 'package:nimbus/core/widgets/ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:nimbus/data/models/models.dart';
import 'package:nimbus/features/admin/shell.dart';
import 'package:qr_flutter/qr_flutter.dart';

class CodeScreen extends ConsumerStatefulWidget {
  const CodeScreen(this.event, this.variant, {super.key});
  final Event event;
  final String variant;
  @override
  ConsumerState<CodeScreen> createState() => _CodeScreen();
}

class _CodeScreen extends ConsumerState<CodeScreen> {
  Timer? timer;
  DateTime now = DateTime.now();
  bool refreshing = false;
  @override
  void initState() {
    super.initState();
    start();
  }

  void start() {
    timer?.cancel();
    if (widget.variant.isNotEmpty) return;
    timer = Timer.periodic(const Duration(milliseconds: 250), (_) {
      final next = DateTime.now();
      final change =
          next.millisecondsSinceEpoch ~/ 30000 !=
          now.millisecondsSinceEpoch ~/ 30000;
      if (change || next.second != now.second || refreshing) {
        setState(() {
          now = next;
          refreshing = change;
        });
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n = context.n;
    final e = widget.event;
    const codes = DisplayCodes();
    final state = widget.variant;
    final path = manage(e);
    final wait = state == 'refreshing' || refreshing;
    final seconds = wait
        ? 0
        : state == 'expiring'
        ? 4
        : state == 'fresh'
        ? 24
        : 30 - now.second % 30;
    final clockText = "0:${seconds.toString().padLeft(2, '0')}";
    final color = seconds <= 5 ? n.danger : n.accent;
    final code = wait
        ? '········'
        : state == 'expiring'
        ? '7F3A-29'
        : state == 'fresh'
        ? '7F3A-17'
        : codes.currentCode(e.id, now);
    final payload = codes.payload(e.id, now);
    void close() => context.go(path);
    return Scaffold(
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          MediaQuery.paddingOf(context).top.clamp(42, 100),
          20,
          60,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Semantics(
                  button: true,
                  label: 'Close',
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: close,
                    child: SizedBox.square(
                      dimension: 44,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: glyph(Mark.close, n.ink, 20),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: InkText(
                    '${e.title.toUpperCase()} · DYNAMIC QR',
                    size: 12,
                  ),
                ),
              ],
            ),
            gap(24),
            Center(
              child: Semantics(
                label: 'Check in to ${e.title}',
                image: true,
                child: SizedBox.square(
                  dimension: 243,
                  child: wait
                      ? ColoredBox(
                          color: n.skeleton,
                          child: const Center(
                            child: Caption('NEW CODE IN A MOMENT', bold: true),
                          ),
                        )
                      : QrImageView(
                          data: payload,
                          backgroundColor: Palette.white,
                          padding: const EdgeInsets.all(10),
                        ),
                ),
              ),
            ),
            gap(22),
            InkText('CODE $code', center: true),
            gap(12),
            const Caption('REFRESHES IN', center: true),
            gap(3),
            InkText(
              clockText,
              center: true,
              size: 28,
              color: seconds <= 5 ? color : n.ink,
            ),
            gap(12),
            Center(
              child: SizedBox(
                width: 243,
                child: Meter(seconds / 30, height: 8, color: color),
              ),
            ),
            gap(24),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [InkText('62 CHECKED IN'), Caption('80 EXPECTED')],
              ),
            ),
            gap(12),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Caption(
                'Code changes every 30 seconds. Screenshots stop working.',
              ),
            ),
            gap(78),
            const PrimaryButton('SHOW ON PROJECTOR', null),
            gap(10),
            SecondaryButton('CLOSE', close),
          ],
        ),
      ),
    );
  }
}
