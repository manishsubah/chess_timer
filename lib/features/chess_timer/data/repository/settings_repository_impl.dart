import 'package:injectable/injectable.dart';

import 'package:chess_timer/features/chess_timer/domain/entities/timer_settings.dart';
import 'package:chess_timer/features/chess_timer/domain/repository/timer_repository.dart';
import 'package:chess_timer/features/chess_timer/data/datasource/settings_local_datasource.dart';
import 'package:chess_timer/features/chess_timer/data/models/timer_settings_model.dart';

@LazySingleton(as: SettingsRepository)
class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._dataSource);

  final SettingsLocalDataSource _dataSource;

  @override
  Future<TimerSettings> loadSettings() async {
    final model = await _dataSource.loadSettings();
    return _toEntity(model);
  }

  @override
  Future<void> saveSettings(TimerSettings settings) async {
    await _dataSource.saveSettings(_toModel(settings));
  }

  TimerSettings _toEntity(TimerSettingsModel model) {
    return TimerSettings(
      presetMinutes: model.presetMinutes,
      incrementSeconds: model.incrementSeconds,
      soundEnabled: model.soundEnabled,
      vibrationEnabled: model.vibrationEnabled,
      themeMode: model.themeMode,
      playerOneName: model.playerOneName,
      playerTwoName: model.playerTwoName,
    );
  }

  TimerSettingsModel _toModel(TimerSettings settings) {
    return TimerSettingsModel(
      presetMinutes: settings.presetMinutes,
      incrementSeconds: settings.incrementSeconds,
      soundEnabled: settings.soundEnabled,
      vibrationEnabled: settings.vibrationEnabled,
      themeMode: settings.themeMode,
      playerOneName: settings.playerOneName,
      playerTwoName: settings.playerTwoName,
    );
  }
}
