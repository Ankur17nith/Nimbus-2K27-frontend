import 'package:flutter/widgets.dart';
import 'package:nimbus/core/theme/type.dart';

/// Hard stops preserve the two pixel highlights at every bar height.
class Medal extends StatelessWidget {
  const Medal(this.rank, this.height, {super.key});
  final int rank;
  final double height;
  static const metals = [
    [
      Color(0xffe4700f),
      Color(0xffffd24a),
      Color(0xfffff1a6),
      Color(0xfffff8cf),
      Color(0xfff6ae1a),
      Color(0xfff29a0e),
    ],
    [
      Color(0xffcdd6e2),
      Color(0xff9aa8bc),
      Color(0xffeef3f9),
      Color(0xffdde5ef),
      Color(0xff7f8da4),
      Color(0xff74829a),
    ],
    [
      Color(0xff4e2711),
      Color(0xffb8683a),
      Color(0xffd99a66),
      Color(0xffcf8654),
      Color(0xff8e4a26),
      Color(0xff7f4122),
    ],
  ];
  @override
  Widget build(BuildContext context) {
    final m = metals[rank - 1];
    return Container(
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border.all(width: 3, color: m[0]),
        gradient: LinearGradient(
          begin: const Alignment(-1, -.8),
          end: const Alignment(1, .8),
          colors: [m[1], m[1], m[2], m[2], m[1], m[1], m[3], m[3], m[4], m[5]],
          stops: const [0, .26, .26, .38, .38, .46, .46, .52, .52, 1],
        ),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: InkText('$rank', size: 28, color: const Color(0xff2a1a08)),
      ),
    );
  }
}
