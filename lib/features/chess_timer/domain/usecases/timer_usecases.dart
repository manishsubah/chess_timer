import 'package:injectable/injectable.dart';

import 'package:chess_timer/core/utils/extensions.dart';
import 'package:chess_timer/core/utils/timer_utils.dart';
import 'package:chess_timer/features/chess_timer/domain/entities/game_session.dart';
import 'package:chess_timer/features/chess_timer/domain/entities/game_status.dart';
import 'package:chess_timer/features/chess_timer/domain/entities/player.dart';
import 'package:chess_timer/features/chess_timer/domain/entities/timer_settings.dart';
import 'package:chess_timer/features/chess_timer/domain/repository/timer_repository.dart';

@injectable
class StartGameUseCase {
  StartGameUseCase(this._repository);

  final TimerRepository _repository;

  GameSession call(TimerSettings settings, {int startingPlayerIndex = 1}) {
    final session = _repository.createInitialSession(settings).copyWith(
          activePlayerIndex: startingPlayerIndex,
          status: GameStatus.running,
          turnStartedAt: DateTime.now(),
        );
    _repository.saveSession(session);
    return session;
  }
}

@injectable
class PauseGameUseCase {
  PauseGameUseCase(this._repository);

  final TimerRepository _repository;

  GameSession call({DateTime? now}) {
    final current = _repository.getSession();
    if (current.status != GameStatus.running) {
      return current;
    }

    final snapshot = _snapshotActivePlayer(current, now ?? DateTime.now());
    final paused = snapshot.copyWith(
      status: GameStatus.paused,
      clearTurnStartedAt: true,
    );
    _repository.saveSession(paused);
    return paused;
  }
}

@injectable
class ResumeGameUseCase {
  ResumeGameUseCase(this._repository);

  final TimerRepository _repository;

  GameSession call({DateTime? now}) {
    final current = _repository.getSession();
    if (current.status != GameStatus.paused) {
      return current;
    }

    final resumed = current.copyWith(
      status: GameStatus.running,
      turnStartedAt: now ?? DateTime.now(),
    );
    _repository.saveSession(resumed);
    return resumed;
  }
}

@injectable
class ResetGameUseCase {
  ResetGameUseCase(this._repository);

  final TimerRepository _repository;

  GameSession call(TimerSettings settings) {
    final session = _repository.createInitialSession(settings);
    _repository.saveSession(session);
    return session;
  }
}

@injectable
class SwitchPlayerUseCase {
  SwitchPlayerUseCase(this._repository);

  final TimerRepository _repository;

  GameSession call({
    required int tappedPlayerIndex,
    required int incrementSeconds,
    DateTime? now,
  }) {
    final current = _repository.getSession();
    if (current.status != GameStatus.running) {
      return current;
    }
    if (tappedPlayerIndex != current.activePlayerIndex) {
      return current;
    }

    final timestamp = now ?? DateTime.now();
    final updated = _applySwitch(
      session: current,
      incrementSeconds: incrementSeconds,
      now: timestamp,
    );
    _repository.saveSession(updated);
    return updated;
  }
}

@injectable
class TickTimerUseCase {
  TickTimerUseCase(this._repository);

  final TimerRepository _repository;

  GameSession call({DateTime? now}) {
    final current = _repository.getSession();
    if (current.status != GameStatus.running) {
      return current;
    }

    final timestamp = now ?? DateTime.now();
    final activeRemaining = _activeRemainingMs(current, timestamp);
    if (activeRemaining > 0) {
      return current;
    }

    final timedOut = _handleTimeout(current);
    _repository.saveSession(timedOut);
    return timedOut;
  }
}

@injectable
class GetDisplaySessionUseCase {
  GetDisplaySessionUseCase(this._repository);

  final TimerRepository _repository;

  GameSession call({DateTime? now}) {
    final current = _repository.getSession();
    if (current.status != GameStatus.running || current.turnStartedAt == null) {
      return current;
    }

    final timestamp = now ?? DateTime.now();
    final activeIndex = current.activePlayerIndex;
    final activePlayer = current.players[activeIndex];
    final remaining = _activeRemainingMs(current, timestamp);
    final updatedPlayers = List<Player>.from(current.players);
    updatedPlayers[activeIndex] = activePlayer.copyWith(remainingMs: remaining);

    return current.copyWith(players: updatedPlayers);
  }
}

@injectable
class HandleTimeoutUseCase {
  HandleTimeoutUseCase(this._repository);

  final TimerRepository _repository;

  GameSession call() {
    final current = _repository.getSession();
    final timedOut = _handleTimeout(current);
    _repository.saveSession(timedOut);
    return timedOut;
  }
}

@injectable
class RestoreGameSessionUseCase {
  RestoreGameSessionUseCase(this._repository);

  final TimerRepository _repository;

  Future<GameSession> call(TimerSettings settings, {DateTime? now}) async {
    final persisted = await _repository.getPersistedSession();
    if (persisted == null) {
      final initial = _repository.createInitialSession(settings);
      _repository.saveSession(initial);
      return initial;
    }

    if (persisted.status == GameStatus.running && persisted.turnStartedAt != null) {
      final timestamp = now ?? DateTime.now();
      final elapsed = timestamp.difference(persisted.turnStartedAt!).inMilliseconds;
      final activePlayer = persisted.players[persisted.activePlayerIndex];
      final activeRemaining = activePlayer.remainingMs - elapsed;

      if (activeRemaining <= 0) {
        final timedOut = _handleTimeout(persisted);
        _repository.saveSession(timedOut);
        return timedOut;
      }

      final updatedPlayers = List<Player>.from(persisted.players);
      updatedPlayers[persisted.activePlayerIndex] =
          activePlayer.copyWith(remainingMs: activeRemaining);

      final restoredRunning = persisted.copyWith(
        players: updatedPlayers,
        turnStartedAt: timestamp,
      );
      _repository.saveSession(restoredRunning);
      return restoredRunning;
    }

    _repository.saveSession(persisted);
    return persisted;
  }
}

GameSession _snapshotActivePlayer(GameSession session, DateTime now) {
  if (session.turnStartedAt == null) {
    return session;
  }

  final activeIndex = session.activePlayerIndex;
  final remaining = _activeRemainingMs(session, now);
  final updatedPlayers = List<Player>.from(session.players);
  updatedPlayers[activeIndex] =
      updatedPlayers[activeIndex].copyWith(remainingMs: remaining);

  return session.copyWith(players: updatedPlayers);
}

int _activeRemainingMs(GameSession session, DateTime now) {
  final activePlayer = session.players[session.activePlayerIndex];
  final elapsed = now.difference(session.turnStartedAt!).inMilliseconds;
  return clampRemainingMs(activePlayer.remainingMs - elapsed);
}

GameSession _applySwitch({
  required GameSession session,
  required int incrementSeconds,
  required DateTime now,
}) {
  final activeIndex = session.activePlayerIndex;
  final remaining = _activeRemainingMs(session, now);
  final updatedPlayers = List<Player>.from(session.players);

  updatedPlayers[activeIndex] = updatedPlayers[activeIndex].copyWith(
    remainingMs: remaining + incrementSeconds.secondsToMs,
    moveCount: updatedPlayers[activeIndex].moveCount + 1,
  );

  final nextIndex = activeIndex == 0 ? 1 : 0;

  return session.copyWith(
    players: updatedPlayers,
    activePlayerIndex: nextIndex,
    turnStartedAt: now,
  );
}

GameSession _handleTimeout(GameSession session) {
  final winnerIndex = session.activePlayerIndex == 0 ? 1 : 0;
  final activeIndex = session.activePlayerIndex;
  final updatedPlayers = List<Player>.from(session.players);
  updatedPlayers[activeIndex] =
      updatedPlayers[activeIndex].copyWith(remainingMs: 0);

  return session.copyWith(
    players: updatedPlayers,
    status: GameStatus.finished,
    winnerIndex: winnerIndex,
    clearTurnStartedAt: true,
  );
}
