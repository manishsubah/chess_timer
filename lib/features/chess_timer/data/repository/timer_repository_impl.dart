import 'package:injectable/injectable.dart';

import 'package:chess_timer/app/constants/app_constants.dart';
import 'package:chess_timer/app/constants/app_strings.dart';
import 'package:chess_timer/core/utils/extensions.dart';
import 'package:chess_timer/core/utils/timer_utils.dart';
import 'package:chess_timer/features/chess_timer/data/datasource/session_local_datasource.dart';
import 'package:chess_timer/features/chess_timer/data/models/game_session_model.dart';
import 'package:chess_timer/features/chess_timer/domain/entities/game_session.dart';
import 'package:chess_timer/features/chess_timer/domain/entities/game_status.dart';
import 'package:chess_timer/features/chess_timer/domain/entities/player.dart';
import 'package:chess_timer/features/chess_timer/domain/entities/timer_settings.dart';
import 'package:chess_timer/features/chess_timer/domain/repository/timer_repository.dart';

@LazySingleton(as: TimerRepository)
class TimerRepositoryImpl implements TimerRepository {
  TimerRepositoryImpl([this._sessionDataSource]);

  final SessionLocalDataSource? _sessionDataSource;

  GameSession _session = _emptySession();

  static GameSession _emptySession() {
    final initialMs = minutesToMilliseconds(AppConstants.defaultPresetMinutes);
    return GameSession(
      players: [
        Player(
          name: AppStrings.playerOneDefault,
          remainingMs: initialMs,
          moveCount: 0,
          initialMs: initialMs,
        ),
        Player(
          name: AppStrings.playerTwoDefault,
          remainingMs: initialMs,
          moveCount: 0,
          initialMs: initialMs,
        ),
      ],
      activePlayerIndex: 1,
      status: GameStatus.idle,
    );
  }

  @override
  GameSession getSession() => _session;

  @override
  void saveSession(GameSession session) {
    _session = session;
    persistSession(session);
  }

  @override
  Future<void> persistSession(GameSession session) async {
    await _sessionDataSource?.saveSession(GameSessionModel.fromEntity(session));
  }

  @override
  Future<GameSession?> getPersistedSession() async {
    final model = await _sessionDataSource?.loadSession();
    return model?.toEntity();
  }

  @override
  Future<void> clearPersistedSession() async {
    await _sessionDataSource?.clearSession();
  }

  @override
  GameSession createInitialSession(TimerSettings settings) {
    final initialMs = minutesToMilliseconds(settings.presetMinutes);
    return GameSession(
      players: [
        Player(
          name: settings.playerOneName.orDefault(AppStrings.playerOneDefault),
          remainingMs: initialMs,
          moveCount: 0,
          initialMs: initialMs,
        ),
        Player(
          name: settings.playerTwoName.orDefault(AppStrings.playerTwoDefault),
          remainingMs: initialMs,
          moveCount: 0,
          initialMs: initialMs,
        ),
      ],
      activePlayerIndex: 1,
      status: GameStatus.idle,
    );
  }
}
