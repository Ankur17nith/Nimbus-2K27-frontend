import 'package:flutter/material.dart';
import 'package:nimbus/core/theme/nimbus_theme.dart';
import 'package:nimbus/core/theme/palette.dart';
import 'package:nimbus/core/theme/spacing.dart';
import 'package:nimbus/core/theme/type.dart';
import 'package:nimbus/core/widgets/buttons.dart';
import 'package:nimbus/core/widgets/lines.dart';
import 'package:nimbus/core/widgets/receipt.dart';
import 'package:nimbus/core/widgets/sticker.dart';

/// A small receipt that pops up to say something was done.
Future<void> notice(
  BuildContext context,
  String title,
  String message, {
  required String stamp,
}) => showDialog<void>(
  context: context,
  builder: (context) => Dialog(
    backgroundColor: Palette.clear,
    elevation: 0,
    insetPadding: const EdgeInsets.symmetric(horizontal: 32),
    child: ReceiptPaper(
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 26),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: InkText(title, size: 28)),
                Sticker(stamp, color: context.n.success, angle: .06),
              ],
            ),
            gap(14),
            const DashedDivider(),
            gap(14),
            InkText(message, bold: false, color: context.n.muted),
            gap(22),
            PrimaryButton('DONE', () => Navigator.pop(context), height: 48),
          ],
        ),
      ),
    ),
  ),
);
