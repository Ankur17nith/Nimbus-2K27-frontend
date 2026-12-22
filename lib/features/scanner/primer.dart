import 'package:flutter/material.dart';
import 'package:nimbus/core/theme/nimbus_theme.dart';
import 'package:nimbus/core/theme/type.dart';
import 'package:nimbus/core/theme/spacing.dart';
import 'package:nimbus/core/widgets/ui.dart';

class Primer extends StatelessWidget {
  const Primer(this.allow, this.cancel, {super.key, this.blocked = false});
  final bool blocked;
  final VoidCallback allow, cancel;
  @override
  Widget build(BuildContext context) {
    final n = context.n;
    return Slip(
      children: [
        gap(50),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 88,
              height: 88,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border.all(color: n.ink, width: 2),
              ),
              child: glyph(Mark.camera, n.ink, 56),
            ),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Sticker(
                  blocked ? 'BLOCKED' : 'ONE-TIME ASK',
                  angle: -.07,
                  stamp: true,
                ),
              ),
            ),
          ],
        ),
        gap(32),
        InkText(blocked ? 'CAMERA IS\nBLOCKED.' : 'ALLOW\nCAMERA.', size: 48),
        gap(12),
        InkText(
          blocked
              ? 'Camera access is off for Nimbus. Turn it on in Settings, then come back to scan.'
              : 'Nimbus scans the event QR to mark you present. Nothing is recorded, nothing is saved.',
          bold: false,
          color: n.muted,
          height: 1.43,
        ),
        gap(20),
        const DashedDivider(),
        gap(16),
        LeaderLine('SCANS QR CODES', 'YES', n.accent),
        gap(12),
        const LeaderLine('RECORDS VIDEO', 'NO'),
        gap(12),
        const LeaderLine('SAVES PHOTOS', 'NO'),
        gap(42),
        PrimaryButton(blocked ? 'OPEN SETTINGS' : 'ALLOW CAMERA', allow),
        gap(12),
        SecondaryButton(blocked ? 'BACK TO EVENTS' : 'NOT NOW', cancel),
        gap(22),
        const Caption(
          "Can't scan? Ask a volunteer at the help desk.",
          center: true,
        ),
      ],
    );
  }
}
