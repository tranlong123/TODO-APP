import 'package:flutter/material.dart';

/// Bảng màu tập trung — không hardcode hex ngoài file này.
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF6750A4);
  static const Color primaryDark = Color(0xFF4F378B);
  static const Color background = Color(0xFFF7F6FB);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF1C1B1F);

  static const Color textPrimary = Color(0xFF1C1B1F);
  static const Color textSecondary = Color(0xFF6B6B70);
  static const Color border = Color(0xFFE2E1E8);
  static const Color error = Color(0xFFB3261E);

  // Trạng thái task
  static const Color statusTodo = Color(0xFF9E9E9E);
  static const Color statusInProgress = Color(0xFF1976D2);
  static const Color statusDone = Color(0xFF2E7D32);
}
