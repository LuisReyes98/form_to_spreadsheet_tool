import 'package:flutter/material.dart';

validateColorFromSurface(Color color) {
  final brightness = ThemeData.estimateBrightnessForColor(color);
  if (brightness == Brightness.dark) {
    return Colors.white;
  } else {
    return Colors.black;
  }
}
