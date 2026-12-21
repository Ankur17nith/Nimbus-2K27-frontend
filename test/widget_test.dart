import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nimbus/app.dart';

void main() {
  testWidgets('Nimbus mounts', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: Nimbus()));
    expect(find.byType(Nimbus), findsOneWidget);
  });
}
