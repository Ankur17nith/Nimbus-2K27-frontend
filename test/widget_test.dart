import 'package:flutter_test/flutter_test.dart';
import 'package:nimbus/main.dart';

void main() {
  testWidgets('Nimbus mounts', (tester) async {
    await tester.pumpWidget(const Nimbus());
    expect(find.byType(Nimbus), findsOneWidget);
  });
}
