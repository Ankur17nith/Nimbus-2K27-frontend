import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nimbus/core/theme/nimbus_theme.dart';
import 'package:nimbus/core/widgets/ui.dart';

Widget slip(List<Widget> children, {VoidCallback? onEnd}) => MaterialApp(
  theme: NimbusTheme.build(false),
  home: Scaffold(
    body: Slip(
      header: const [Text('HEAD')],
      tail: const [Text('TAIL')],
      onEnd: onEnd,
      children: children,
    ),
  ),
);

void main() {
  testWidgets('A short receipt keeps its ending at the foot of the paper', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(slip(const [Text('ONE ROW')]));
    final row = tester.getBottomLeft(find.text('ONE ROW')).dy;
    final tail = tester.getBottomLeft(find.text('TAIL')).dy;
    expect(tail - row, greaterThan(400));
    expect(tail, greaterThan(700));
  });

  testWidgets('A long receipt scrolls its ending in after the last row', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(slip([const SizedBox(height: 2000)]));
    expect(find.text('TAIL'), findsNothing);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -3000));
    await tester.pumpAndSettle();
    expect(tester.getBottomLeft(find.text('TAIL')).dy, lessThan(844));
  });

  testWidgets('The end callback fires when the scroll nears its end', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    var calls = 0;
    await tester.pumpWidget(
      slip([const SizedBox(height: 2000)], onEnd: () => calls++),
    );
    await tester.pump();
    expect(calls, 0);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -3000));
    await tester.pumpAndSettle();
    expect(calls, greaterThan(0));
  });
}
