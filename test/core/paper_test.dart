import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nimbus/core/theme/nimbus_theme.dart';
import 'package:nimbus/core/widgets/receipt.dart';

void main() {
  for (final dark in [false, true]) {
    testWidgets('Receipt edges dark=$dark', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: NimbusTheme.build(dark),
          home: const Scaffold(
            body: RepaintBoundary(
              key: ValueKey('sample'),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ReceiptPaper(child: SizedBox(width: 368, height: 120)),
                  SizedBox(height: 12),
                  ReceiptPaper(
                    jaggedTop: false,
                    jaggedBottom: false,
                    child: SizedBox(width: 368, height: 60),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await expectLater(
        find.byKey(const ValueKey('sample')),
        matchesGoldenFile('../goldens/paper_$dark.png'),
      );
    });
  }
}
