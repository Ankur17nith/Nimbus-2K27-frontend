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
}
