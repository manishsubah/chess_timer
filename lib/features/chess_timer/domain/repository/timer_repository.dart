import 'package:chess_timer/features/chess_timer/domain/entities/game_session.dart';
import 'package:chess_timer/features/chess_timer/domain/entities/timer_settings.dart';

abstract class TimerRepository {
  GameSession getSession();
  void saveSession(GameSession session);
  GameSession createInitialSession(TimerSettings settings);
}

abstract class SettingsRepository {
  Future<TimerSettings> loadSettings();
  Future<void> saveSettings(TimerSettings settings);
}
