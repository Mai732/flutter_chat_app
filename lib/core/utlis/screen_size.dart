import 'package:flutter/material.dart';

class ScreenSize {
  static late double height;
  static late double width;
  static initialize(BuildContext context) {
    height = MediaQuery.of(context).size.height;
    width = MediaQuery.of(context).size.width;
  }
}
