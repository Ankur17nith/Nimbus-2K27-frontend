import 'package:nimbus/core/widgets/sticker.dart';
import 'package:flutter/material.dart';
import 'package:nimbus/core/theme/nimbus_theme.dart';
import 'package:nimbus/core/theme/type.dart';
import 'package:nimbus/core/widgets/buttons.dart';
import 'package:nimbus/core/widgets/receipt.dart';
import 'package:nimbus/core/theme/spacing.dart';
import 'package:nimbus/core/theme/palette.dart';

Future<bool> confirm(
  BuildContext context,
  String title,
  String message,
  String yes,
  String no, {
  String? caption,
}) async {
  return await showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Palette.clear,
        sheetAnimationStyle: const AnimationStyle(
          duration: Duration(milliseconds: 280),
        ),
        builder: (context) => ReceiptPaper(
          jaggedTop: false,
          jaggedBottom: false,
          padding: EdgeInsets.fromLTRB(20, 12, 20, caption == null ? 70 : 26),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 60,
                    height: 4,
                    color: context.n.hairline,
                  ),
                ),
                gap(caption == null ? 20 : 10),
                if (caption != null) ...[
                  Row(
                    children: [
                      Expanded(
                        child: InkText(
                          caption,
                          size: 12,
                          bold: false,
                          color: context.n.muted,
                        ),
                      ),
                      Sticker('FINAL', color: context.n.danger),
                    ],
                  ),
                  gap(16),
                ],
                InkText(title, size: caption == null ? 32 : 28),
                gap(caption == null ? 12 : 20),
                InkText(
                  message,
                  bold: false,
                  height: caption == null ? 1.4 : 1.15,
                  color: context.n.muted,
                ),
                gap(caption == null ? 26 : 10),
                PrimaryButton(
                  yes,
                  () => Navigator.pop(context, true),
                  color: context.n.danger,
                ),
                gap(10),
                SecondaryButton(no, () => Navigator.pop(context, false)),
              ],
            ),
          ),
        ),
      ) ??
      false;
}
