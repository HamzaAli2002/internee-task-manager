import 'package:flutter/material.dart';

class AppColors {
  // B&W Primary
  static const Color primary = Colors.black;
  static const Color primaryLight = Color(0xFF333333);
  static const Color primaryDark = Colors.black;
  static const Color accent = Color(0xFF444444);

  // Status (subtle tones)
  static const Color success = Color(0xFF1B5E20);
  static const Color successLight = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFE65100);
  static const Color warningLight = Color(0xFFF57C00);
  static const Color error = Color(0xFFB71C1C);
  static const Color errorLight = Color(0xFFC62828);
  static const Color info = Colors.black;

  // Backgrounds
  static const Color background = Color(0xFFF8F8F8);
  static const Color cardBackground = Colors.white;
  static const Color surfaceColor = Color(0xFFF0F0F0);

  // Text
  static const Color textPrimary = Colors.black;
  static const Color textSecondary = Color(0xFF666666);
  static const Color textLight = Color(0xFFAAAAAA);
  static const Color textWhite = Colors.white;

  // Priority
  static const Color priorityLow = Color(0xFF2E7D32);
  static const Color priorityMedium = Color(0xFFE65100);
  static const Color priorityHigh = Color(0xFFB71C1C);

  // Status chips
  static const Color statusPending = Color(0xFF757575);
  static const Color statusInProgress = Color(0xFF1565C0);
  static const Color statusSubmitted = Color(0xFF6A1B9A);
  static const Color statusApproved = Color(0xFF1B5E20);
  static const Color statusRejected = Color(0xFFB71C1C);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Colors.black, Color(0xFF333333)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );
}
