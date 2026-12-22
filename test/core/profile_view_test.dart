import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../profile_view.dart';

void main() {
  testWidgets('the benchmark isolates routes and ends on a readable report', (
    tester,
  ) async {
    var opened = false;
    await tester.pumpWidget(
      ProfileRun(
        child: MaterialApp(
          home: Scaffold(
            body: TextButton(
              onPressed: () => opened = true,
              child: const Text('Scan'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Scan'), warnIfMissed: false);
    await tester.pump();
    expect(opened, isFalse);
    await tester.pumpWidget(
      const ProfileResults(['paper/students', 'carbon/scroll']),
    );
    expect(find.text('Scan'), findsNothing);
    expect(find.text('carbon/scroll'), findsOneWidget);
  });
}
