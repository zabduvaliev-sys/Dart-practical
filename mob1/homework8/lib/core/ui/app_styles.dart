import 'package:flutter/material.dart';

abstract final class AppColors {
  static const purple = Color(0xFF6C4DF6);
  static const lavender = Color(0xFFF6F4FF);
  static const halo = Color(0xFFF8F5FF);
  static const orange = Color(0xFFFFB454);
  static const ink = Color(0xFF252039);
  static const muted = Color(0xFF5F5773);
  static const paper = Color(0xFFFFFFFF);
}

abstract final class AppText {
  static const heading = TextStyle(
    fontFamily: 'Manrope',
    color: AppColors.ink,
    fontSize: 32,
    fontWeight: FontWeight.w800,
    height: 1.12,
  );
  static const body = TextStyle(
    color: AppColors.muted,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 1.45,
  );
  static const label = TextStyle(
      fontFamily: 'Manrope', fontSize: 14, fontWeight: FontWeight.w600);
}
