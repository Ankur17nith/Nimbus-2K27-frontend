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
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 70),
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
                gap(20),
                if (caption != null) ...[
                  InkText(caption, size: 12, color: context.n.muted),
                  gap(12),
                ],
                InkText(title, size: 32),
                gap(12),
                InkText(
                  message,
                  bold: false,
                  height: 1.4,
                  color: context.n.muted,
                ),
                gap(26),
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
