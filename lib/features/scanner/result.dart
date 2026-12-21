import 'package:flutter/material.dart';
import 'package:nimbus/core/theme/nimbus_theme.dart';
import 'package:nimbus/core/theme/type.dart';
import 'package:nimbus/core/theme/spacing.dart';
import 'package:nimbus/core/widgets/ui.dart';
import 'package:nimbus/data/models/models.dart';

class ScanResult extends StatelessWidget {
  const ScanResult(this.result, this.retry, this.close, {super.key});
  final Checkin result;
  final VoidCallback retry, close;
  @override
  Widget build(BuildContext context) {
    final n = context.n;
    final (code, title, body) = switch (result) {
      Checkin.invalid => (
        'ERR 0400 · INVALID CODE',
        'NOT A NIMBUS\nCODE.',
        "That QR isn't an event code. Scan the one on the volunteer's screen.",
      ),
      Checkin.wrongEvent => (
        'ERR 0420 · WRONG EVENT',
        'WRONG\nEVENT CODE.',
        'You are scanning for Project Showcase, but this code opens Drone Flight Demo.',
      ),
      Checkin.closed => (
        'ERR 0430 · CLOSED',
        'CHECK-IN\nIS CLOSED.',
        'Check-in for Project Showcase closed at 12:30 PM. Ask the club organiser.',
      ),
      _ => (
        'ERR 0410 · EXPIRED CODE',
        'THIS CODE\nHAS EXPIRED.',
        'The code changes every 30 seconds. Scan the new one on the screen.',
      ),
    };
    return Container(
      color: Palette.black.withValues(alpha: .55),
      alignment: Alignment.bottomCenter,
      child: ReceiptPaper(
        jaggedTop: false,
        jaggedBottom: false,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 54),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 60, height: 4, color: n.hairline)),
              gap(18),
              Caption(code, bold: true, color: n.danger),
              gap(16),
              Sticker('REJECTED.', stamp: true, color: n.danger, angle: -.07),
              gap(10),
              InkText(title, size: 36),
              gap(12),
              InkText(body, bold: false, height: 1.4, color: n.muted),
              gap(26),
              PrimaryButton('SCAN AGAIN', retry),
              gap(10),
              SecondaryButton('CLOSE', close),
            ],
          ),
        ),
      ),
    );
  }
}
