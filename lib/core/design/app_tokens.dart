import 'package:flutter/material.dart';

abstract final class AppColors {
  static const primary = Color(0xFF35675B);
  static const background = Color(0xFFF7F8F4);
  static const surface = Color(0xFFFFFFFF);
  static const ink = Color(0xFF20352F);
  static const muted = Color(0xFF52645D);
  static const outline = Color(0xFFDCE5DD);
  static const accent = Color(0xFFEDF1DF);
}

abstract final class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
  static const xxl = 48.0;
  static const contentWidth = 640.0;
}

abstract final class AppRadii {
  static const card = 24.0;
  static const control = 16.0;
}

abstract final class AppShadows {
  static const subtle = [
    BoxShadow(color: Color(0x0820352F), blurRadius: 20, offset: Offset(0, 4)),
  ];
}
