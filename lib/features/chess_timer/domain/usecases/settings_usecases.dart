import 'package:injectable/injectable.dart';

import 'package:chess_timer/features/chess_timer/domain/entities/timer_settings.dart';
import 'package:chess_timer/features/chess_timer/domain/repository/timer_repository.dart';

@injectable
class LoadSettingsUseCase {
  LoadSettingsUseCase(this._repository);

  final SettingsRepository _repository;

  Future<TimerSettings> call() {
    return _repository.loadSettings();
  }
}

@injectable
class SaveSettingsUseCase {
  SaveSettingsUseCase(this._repository);

  final SettingsRepository _repository;

  Future<void> call(TimerSettings settings) {
    return _repository.saveSettings(settings);
  }
}
