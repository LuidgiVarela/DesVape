import 'package:flutter/material.dart';

abstract final class AppColors {
  static const primary = Color(0xFF214C48);
  static const background = Color(0xFFF5F3EE);
  static const surface = Color(0xFFFFFFFF);
  static const ink = Color(0xFF182E2A);
  static const muted = Color(0xFF596760);
  static const outline = Color(0xFFE1E5DF);
  static const accent = Color(0xFFE4E9DD);
  static const lime = Color(0xFFE5D6A2);
  static const hero = Color(0xFF163633);
  static const onHero = Color(0xFFF4F7EC);
  static const onHeroMuted = Color(0xFFBDCEC3);
  static const amber = Color(0xFF89602C);
  // Restricted to the Home support CTA and small achievement accents.
  static const supportWarm = Color(0xFFE8B889);
  static const onSupportWarm = Color(0xFF30291F);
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
  static const card = 28.0;
  static const control = 18.0;
}

abstract final class AppShadows {
  static const subtle = [
    BoxShadow(color: Color(0x07182E2A), blurRadius: 24, offset: Offset(0, 8)),
  ];
}
