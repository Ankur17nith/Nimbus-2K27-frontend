import 'package:flutter/material.dart';

import 'package:nimbus/core/theme/type.dart';
import 'package:nimbus/core/widgets/ui.dart';

class Launch extends StatelessWidget {
  const Launch({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: LayoutBuilder(
      builder: (context, box) {
        final scale = (box.maxWidth / 390).clamp(.7, 1.0);
        return Center(
          child: SizedBox(
            width: 310 * scale,
            height: (box.maxHeight - 104).clamp(0, 740),
            child: ReceiptPaper(
              padding: EdgeInsets.symmetric(horizontal: 32 * scale),
              child: const Column(
                children: [
                  Spacer(),
                  FittedBox(
                    child: Caption('NIT HAMIRPUR · STUDENT ATTENDANCE'),
                  ),
                  SizedBox(height: 16),
                  DashedDivider(),
                  Spacer(flex: 4),
                  NimbusLogo(84),
                  SizedBox(height: 16),
                  InkText('N I M B U S'),
                  SizedBox(height: 8),
                  Caption('BE THERE. GET COUNTED.'),
                  Spacer(flex: 3),
                  DashedDivider(),
                  SizedBox(height: 18),
                  Barcode(width: 120),
                  SizedBox(height: 12),
                  Caption('TXN 0001 · PRINTING...'),
                  Spacer(),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}
