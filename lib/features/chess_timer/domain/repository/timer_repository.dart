import 'package:chess_timer/features/chess_timer/domain/entities/game_session.dart';
import 'package:chess_timer/features/chess_timer/domain/entities/timer_settings.dart';

abstract class TimerRepository {
  GameSession getSession();
  void saveSession(GameSession session);
  GameSession createInitialSession(TimerSettings settings);
  Future<void> persistSession(GameSession session);
  Future<GameSession?> getPersistedSession();
  Future<void> clearPersistedSession();
}

abstract class SettingsRepository {
  Future<TimerSettings> loadSettings();
  Future<void> saveSettings(TimerSettings settings);
}
