import 'package:flutter/widgets.dart';

abstract final class Spacing {
  static const margin = 11.0,
      inset = 21.0,
      tabs = 74.0,
      clearance = 130.0,
      row = 38.0;
}

SizedBox gap(double height) => SizedBox(height: height);
SizedBox space(double width) => SizedBox(width: width);
