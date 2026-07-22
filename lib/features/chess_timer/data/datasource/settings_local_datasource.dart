import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';

import 'package:chess_timer/app/constants/app_strings.dart';
import 'package:chess_timer/core/cache/local_storage.dart';
import 'package:chess_timer/features/chess_timer/data/models/timer_settings_model.dart';

@lazySingleton
class SettingsLocalDataSource {
  SettingsLocalDataSource(this._localStorage);

  final LocalStorage _localStorage;

  static const _presetKey = 'last_preset';
  static const _incrementKey = 'increment';
  static const _soundKey = 'sound';
  static const _vibrationKey = 'vibration';
  static const _themeKey = 'theme';
  static const _playerOneNameKey = 'player1_name';
  static const _playerTwoNameKey = 'player2_name';

  Future<TimerSettingsModel> loadSettings() async {
    final player1 = _localStorage.getString(_playerOneNameKey);
    final player2 = _localStorage.getString(_playerTwoNameKey);

    return TimerSettingsModel(
      presetMinutes: _localStorage.getInt(_presetKey) ?? 5,
      incrementSeconds: _localStorage.getInt(_incrementKey) ?? 0,
      soundEnabled: _localStorage.getBool(_soundKey) ?? true,
      vibrationEnabled: _localStorage.getBool(_vibrationKey) ?? true,
      themeMode: ThemeMode.values[_localStorage.getInt(_themeKey) ?? 0],
      playerOneName: (player1 != null && player1.isNotEmpty)
          ? player1
          : AppStrings.playerOneDefault,
      playerTwoName: (player2 != null && player2.isNotEmpty)
          ? player2
          : AppStrings.playerTwoDefault,
    );
  }

  Future<void> saveSettings(TimerSettingsModel settings) async {
    await _localStorage.setInt(_presetKey, settings.presetMinutes);
    await _localStorage.setInt(_incrementKey, settings.incrementSeconds);
    await _localStorage.setBool(_soundKey, settings.soundEnabled);
    await _localStorage.setBool(_vibrationKey, settings.vibrationEnabled);
    await _localStorage.setInt(_themeKey, settings.themeMode.index);
    await _localStorage.setString(_playerOneNameKey, settings.playerOneName);
    await _localStorage.setString(_playerTwoNameKey, settings.playerTwoName);
  }
}
