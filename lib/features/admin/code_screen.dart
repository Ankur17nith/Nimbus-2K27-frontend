import 'package:nimbus/data/mock/network.dart';
import 'package:nimbus/data/repositories/providers.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:nimbus/core/theme/nimbus_theme.dart';
import 'package:nimbus/core/theme/type.dart';
import 'package:nimbus/core/theme/spacing.dart';
import 'package:nimbus/core/widgets/ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nimbus/data/mock/campus.dart';

import 'package:nimbus/data/models/models.dart';
import 'package:nimbus/features/admin/shell.dart';
import 'package:qr_flutter/qr_flutter.dart';

/// Override the display clock in tests to render a fixed 30-second window.
final displayClock = Provider<DateTime Function()>((ref) => DateTime.now);

class CodeScreen extends ConsumerStatefulWidget {
  const CodeScreen(this.event, this.variant, {super.key});
  final Event event;
  final String variant;
  @override
  ConsumerState<CodeScreen> createState() => _CodeScreen();
}

class _CodeScreen extends ConsumerState<CodeScreen> {
  Timer? timer;
  late DateTime now = ref.read(displayClock)();
  bool refreshing = false;
  Timer? reveal;
  String? rendered;
  Widget? qr;
  Widget display(String payload) {
    if (rendered != payload) {
      rendered = payload;
      qr = RepaintBoundary(
        child: QrImageView(
          data: payload,
          backgroundColor: Palette.white,
          padding: const EdgeInsets.all(10),
          eyeStyle: const QrEyeStyle(
            eyeShape: QrEyeShape.square,
            color: Palette.black,
          ),
          dataModuleStyle: const QrDataModuleStyle(
            dataModuleShape: QrDataModuleShape.square,
            color: Palette.black,
          ),
        ),
      );
    }
    return qr!;
  }

  @override
  void initState() {
    super.initState();
    start();
  }

  void start() {
    timer?.cancel();
    reveal?.cancel();
    refreshing = false;
    if (!['', 'projector'].contains(widget.variant)) return;
    timer = Timer.periodic(const Duration(milliseconds: 250), (_) {
      final next = ref.read(displayClock)();
      final change =
          next.millisecondsSinceEpoch ~/ 30000 !=
          now.millisecondsSinceEpoch ~/ 30000;
      if (change) {
        reveal?.cancel();
        refreshing = true;
        reveal = Timer(Motion.codeRefresh, () {
          if (mounted) {
            setState(() => refreshing = false);
          }
        });
      }
      if (change || next.second != now.second) {
        setState(() => now = next);
      }
    });
  }

  @override
  void didUpdateWidget(CodeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.variant != oldWidget.variant) {
      now = ref.read(displayClock)();
      start();
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    reveal?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n = context.n;
    final e = widget.event;
    final codes = ref.read(qrRepositoryProvider);
    final state = widget.variant;
    final path = manage(e);
    final network = ref.read(campusProvider).network;
    final offline = state == 'offline' || network.mode != NetworkMode.online;
    final projector = state == 'projector' && !offline;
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
      backgroundColor: n.dark ? Palette.codeBackdrop : n.bg,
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
                    color: n.ink,
                    size: 12,
                  ),
                ),
              ],
            ),
            gap(projector ? 34 : 24),
            Center(
              child: Semantics(
                label: 'Check in to ${e.title}',
                image: true,
                child: SizedBox.square(
                  dimension: projector ? 324 : 243,
                  child: offline
                      ? Stack(
                          alignment: Alignment.center,
                          children: [
                            Opacity(
                              opacity: .16,
                              child: QrImageView(
                                data: 'CHECK-IN STOPPED',
                                backgroundColor: Palette.white,
                              ),
                            ),
                            Container(
                              width: 74,
                              height: 22,
                              decoration: BoxDecoration(
                                color: Palette.black,
                                border: Border.all(color: n.warning, width: 2),
                              ),
                            ),
                          ],
                        )
                      : AnimatedSwitcher(
                          duration: Motion.toggle,
                          child: wait
                              ? const ColoredBox(
                                  color: Palette.codeMask,
                                  child: Center(
                                    child: Caption(
                                      'NEW CODE IN A MOMENT',
                                      bold: true,
                                    ),
                                  ),
                                )
                              : display(payload),
                        ),
                ),
              ),
            ),
            gap(22),
            if (projector) ...[
              const InkText('SCAN TO CHECK IN', center: true, size: 20),
              gap(10),
              Caption(
                '${e.title} · ${e.venue}'.toUpperCase(),
                center: true,
                color: n.muted,
              ),
              gap(14),
              InkText('NEW CODE IN $clockText', color: n.accent, center: true),
              gap(12),
              Center(
                child: SizedBox(
                  width: 246,
                  child: Meter(seconds / 30, height: 8, color: n.accent),
                ),
              ),
            ] else ...[
              InkText('CODE $code', center: true),
              gap(12),
              if (offline) ...[
                gap(12),
                const InkText('CODE STOPPED', size: 28, center: true),
                gap(14),
                const InkText(
                  'Reconnect to keep check-in running. Students cannot scan until a new code is made.',
                  bold: false,
                  center: true,
                ),
                gap(138),
                PrimaryButton('TRY AGAIN', () {
                  network.mode = NetworkMode.online;
                  context.go('$path/qr');
                }),
              ] else ...[
                const Caption('REFRESHES IN', center: true),
                gap(3),
                InkText(
                  clockText,
                  center: true,
                  size: 28,
                  color: seconds <= 5 && !wait ? color : n.ink,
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
                    children: [
                      InkText('62 CHECKED IN'),
                      Caption('80 EXPECTED'),
                    ],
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
                PrimaryButton(
                  'SHOW ON PROJECTOR',
                  () => context.push('$path/qr?state=projector'),
                ),
              ],
              gap(10),
              SecondaryButton('CLOSE', close),
            ],
          ],
        ),
      ),
    );
  }
}
