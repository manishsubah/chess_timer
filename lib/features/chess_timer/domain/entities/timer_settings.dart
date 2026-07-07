import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class TimerSettings extends Equatable {
  const TimerSettings({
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

  TimerSettings copyWith({
    int? presetMinutes,
    int? incrementSeconds,
    bool? soundEnabled,
    bool? vibrationEnabled,
    ThemeMode? themeMode,
    String? playerOneName,
    String? playerTwoName,
  }) {
    return TimerSettings(
      presetMinutes: presetMinutes ?? this.presetMinutes,
      incrementSeconds: incrementSeconds ?? this.incrementSeconds,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      themeMode: themeMode ?? this.themeMode,
      playerOneName: playerOneName ?? this.playerOneName,
      playerTwoName: playerTwoName ?? this.playerTwoName,
    );
  }

  @override
  List<Object?> get props => [
        presetMinutes,
        incrementSeconds,
        soundEnabled,
        vibrationEnabled,
        themeMode,
        playerOneName,
        playerTwoName,
      ];
}
