import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/painting.dart';
import 'package:nimbus/core/paint/edge.dart';

void main() {
  test('teeth stay in bounds and sheets are straight', () {
    const size = Size(368, 722);
    expect(receiptEdge(size).getBounds(), Offset.zero & size);
    expect(receiptEdge(size).contains(const Offset(1, 1)), isFalse);
    expect(
      receiptEdge(size, top: false, bottom: false).contains(const Offset(1, 1)),
      isTrue,
    );
  });
  test('scrolling receipts keep both serrated ends outside the solid body', () {
    for (final height in [722.0, 1990.25]) {
      final size = Size(368, height);
      final edges = receiptBands(size);
      final full = receiptEdge(size);
      expect(edges.contains(Offset(80, height / 2)), isFalse);
      for (final x in [1.0, 5.5, 95.75, 180.0, 330.5, 367.0]) {
        for (final y in [1.0, 3.5, 4.75, 5.25, 5.75]) {
          for (final point in [Offset(x, y), Offset(x, height - y)]) {
            expect(edges.contains(point), full.contains(point));
          }
        }
      }
    }
  });
}
