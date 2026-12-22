import 'package:flutter/painting.dart';

/// Receipt stocks and shared print colours.
abstract final class Palette {
  static const paper = [
    Color(0xffe9e6df),
    Color(0xffffffff),
    Color(0xff161616),
    Color(0xff4e4e4e),
    Color(0xff2f3ccb),
    Color(0xffbdbdbd),
    Color(0xffdcd8cd),
    Color(0xffe6e2d7),
    Color(0xff1e7a48),
    Color(0xffb26a00),
    Color(0xffc4261a),
    Color(0xfff0eee6),
  ];
  static const carbon = [
    Color(0xff111111),
    Color(0xff1d1d1f),
    Color(0xffededed),
    Color(0xffa7a7a7),
    Color(0xff8c95ff),
    Color(0xff4a4a4c),
    Color(0xff2c2c2e),
    Color(0xff232325),
    Color(0xff4cd08a),
    Color(0xffffb800),
    Color(0xffff6b63),
    Color(0xff2c2c2e),
  ];
  static const outline = Color(0xff6b6b70),
      white = Color(0xffffffff),
      black = Color(0xff161616),
      codeBackdrop = Color(0xff22242a),
      codeMask = Color(0xff2a2c33),
      camera = Color(0xff0e0e10),
      clear = Color(0x00000000);
  static const stops = [
    Color(0xffc91554),
    Color(0xfff32d26),
    Color(0xfff5a900),
    Color(0xff29a05b),
    Color(0xfffa6b14),
  ];
}
