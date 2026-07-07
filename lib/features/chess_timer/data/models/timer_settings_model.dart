import 'package:flutter/material.dart';

class TimerSettingsModel {
  const TimerSettingsModel({
    required this.presetMinutes,
    required this.incrementSeconds,
    required this.soundEnabled,
    required this.vibrationEnabled,
    required this.themeMode,
    required this.playerOneName,
    required this.playerTwoName,
  });

  final int presetMinutes;
  final int incrementSeconds;
  final bool soundEnabled;
  final bool vibrationEnabled;
  final ThemeMode themeMode;
  final String playerOneName;
  final String playerTwoName;

  Map<String, dynamic> toJson() {
    return {
      'presetMinutes': presetMinutes,
      'incrementSeconds': incrementSeconds,
      'soundEnabled': soundEnabled,
      'vibrationEnabled': vibrationEnabled,
      'themeMode': themeMode.index,
      'playerOneName': playerOneName,
      'playerTwoName': playerTwoName,
    };
  }

  factory TimerSettingsModel.fromJson(Map<String, dynamic> json) {
    return TimerSettingsModel(
      presetMinutes: json['presetMinutes'] as int? ?? 5,
      incrementSeconds: json['incrementSeconds'] as int? ?? 0,
      soundEnabled: json['soundEnabled'] as bool? ?? true,
      vibrationEnabled: json['vibrationEnabled'] as bool? ?? true,
      themeMode: ThemeMode.values[json['themeMode'] as int? ?? 0],
      playerOneName: json['playerOneName'] as String? ?? '',
      playerTwoName: json['playerTwoName'] as String? ?? '',
    );
  }
}
