import 'package:flutter/material.dart';

class AppTypography {
  AppTypography._();

  static TextStyle timerDisplay(BuildContext context, {required bool isActive}) {
    return Theme.of(context).textTheme.displayLarge?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -1,
          color: isActive ? Colors.white : Colors.black,
        ) ??
        TextStyle(
          fontSize: 72,
          fontWeight: FontWeight.w700,
          color: isActive ? Colors.white : Colors.black,
        );
  }

  static TextStyle playerName(BuildContext context, {required bool isActive}) {
    return Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: isActive ? Colors.white70 : Colors.black54,
        ) ??
        TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: isActive ? Colors.white70 : Colors.black54,
        );
  }

  static TextStyle moveCount(BuildContext context, {required bool isActive}) {
    return Theme.of(context).textTheme.bodySmall?.copyWith(
          color: isActive ? Colors.white70 : Colors.black54,
        ) ??
        TextStyle(
          fontSize: 12,
          color: isActive ? Colors.white70 : Colors.black54,
        );
  }
}
