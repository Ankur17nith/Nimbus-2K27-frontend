import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nimbus/core/theme/nimbus_theme.dart';
import 'package:nimbus/core/paint/medal.dart';
import 'components_test.dart' show loadFonts;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadFonts);
  testWidgets('three medal finishes', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: NimbusTheme.build(false),
        home: const Scaffold(
          body: RepaintBoundary(
            key: ValueKey('podium'),
            child: SizedBox(
              width: 326,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(child: Medal(2, 80)),
                  Expanded(child: Medal(1, 104)),
                  Expanded(child: Medal(3, 58)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await expectLater(
      find.byKey(const ValueKey('podium')),
      matchesGoldenFile('../goldens/medals.png'),
    );
  });
}
