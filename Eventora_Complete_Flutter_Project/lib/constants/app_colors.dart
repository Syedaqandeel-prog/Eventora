import 'package:flutter/material.dart';

/// Eventora colour palette (taken from the reference design).
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF8B45D9);
  static const Color secondary = Color(0xFFC17AFF);
  static const Color background = Color(0xFF100B2B);
  static const Color backgroundTop = Color(0xFF1B1048);
  static const Color card = Color(0xFF211344);
  static const Color cardLight = Color(0xFF2B1A58);
  static const Color accent = Color(0xFFE6B5FF);
  static const Color text = Colors.white;
  static const Color textSecondary = Color(0xFFB9AECF);
  static const Color border = Color(0x33C17AFF);

  static const Color success = Color(0xFF2ECC71);
  static const Color warning = Color(0xFFF5A623);
  static const Color danger = Color(0xFFE5484D);
  static const Color info = Color(0xFF4DA3FF);

  static const LinearGradient buttonGradient = LinearGradient(
    colors: [primary, secondary],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [backgroundTop, background],
  );
}
