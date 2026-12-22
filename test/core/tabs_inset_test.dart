import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nimbus/core/theme/nimbus_theme.dart';
import 'package:nimbus/core/theme/palette.dart';
import 'package:nimbus/core/theme/spacing.dart';
import 'package:nimbus/core/widgets/tabs.dart';

Future<Size> sizeWith(WidgetTester tester, EdgeInsets inset) async {
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(padding: inset, viewPadding: inset),
      child: MaterialApp(
        theme: ThemeData(extensions: [NimbusTheme(Palette.paper)]),
        home: Scaffold(bottomNavigationBar: ReceiptTabs(0, (_) {})),
      ),
    ),
  );
  return tester.getSize(find.byType(ReceiptTabs));
}

void main() {
  testWidgets('Navigation buttons make the tab strip taller', (tester) async {
    expect(
      (await sizeWith(tester, const EdgeInsets.only(bottom: 48))).height,
      Spacing.tabs + 48,
    );
  });

  testWidgets('A gesture bar or no inset leaves the strip unchanged', (
    tester,
  ) async {
    expect((await sizeWith(tester, EdgeInsets.zero)).height, Spacing.tabs);
    expect(
      (await sizeWith(tester, const EdgeInsets.only(bottom: 24))).height,
      Spacing.tabs,
    );
  });
}
