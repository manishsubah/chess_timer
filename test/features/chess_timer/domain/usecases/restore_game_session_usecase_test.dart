import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chess_timer/app/constants/app_strings.dart';
import 'package:chess_timer/features/chess_timer/domain/entities/game_session.dart';
import 'package:chess_timer/features/chess_timer/domain/entities/game_status.dart';
import 'package:chess_timer/features/chess_timer/domain/entities/player.dart';
import 'package:chess_timer/features/chess_timer/domain/entities/timer_settings.dart';
import 'package:chess_timer/features/chess_timer/domain/repository/timer_repository.dart';
import 'package:chess_timer/features/chess_timer/domain/usecases/timer_usecases.dart';

class _FakeTimerRepository implements TimerRepository {
  GameSession? persistedSession;
  GameSession? currentSession;

  @override
  GameSession createInitialSession(TimerSettings settings) {
    return const GameSession(
      players: [
        Player(name: 'P1', remainingMs: 300000, moveCount: 0, initialMs: 300000),
        Player(name: 'P2', remainingMs: 300000, moveCount: 0, initialMs: 300000),
      ],
      activePlayerIndex: 1,
      status: GameStatus.idle,
    );
  }

  @override
  GameSession getSession() => currentSession ?? createInitialSession(const TimerSettings(
    presetMinutes: 5,
    incrementSeconds: 0,
    soundEnabled: true,
    vibrationEnabled: true,
    themeMode: ThemeMode.system,
    playerOneName: AppStrings.playerOneDefault,
    playerTwoName: AppStrings.playerTwoDefault,
  ));

  @override
  void saveSession(GameSession session) {
    currentSession = session;
    persistedSession = session;
  }

  @override
  Future<void> clearPersistedSession() async {
    persistedSession = null;
  }

  @override
  Future<GameSession?> getPersistedSession() async {
    return persistedSession;
  }

  @override
  Future<void> persistSession(GameSession session) async {
    persistedSession = session;
  }
}

void main() {
  late _FakeTimerRepository repository;
  late RestoreGameSessionUseCase useCase;

  const settings = TimerSettings(
    presetMinutes: 5,
    incrementSeconds: 0,
    soundEnabled: true,
    vibrationEnabled: true,
    themeMode: ThemeMode.system,
    playerOneName: AppStrings.playerOneDefault,
    playerTwoName: AppStrings.playerTwoDefault,
  );

  setUp(() {
    repository = _FakeTimerRepository();
    useCase = RestoreGameSessionUseCase(repository);
  });

  test('returns initial session when no saved session exists', () async {
    final session = await useCase(settings);
    expect(session.status, GameStatus.idle);
    expect(session.players.length, 2);
  });

  test('restores running session deducting background elapsed time', () async {
    final startTime = DateTime(2026, 1, 1, 12, 0, 0);
    repository.persistedSession = GameSession(
      players: const [
        Player(name: 'P1', remainingMs: 300000, moveCount: 0, initialMs: 300000),
        Player(name: 'P2', remainingMs: 300000, moveCount: 0, initialMs: 300000),
      ],
      activePlayerIndex: 0,
      status: GameStatus.running,
      turnStartedAt: startTime,
    );

    final resumeTime = startTime.add(const Duration(seconds: 15));
    final restored = await useCase(settings, now: resumeTime);

    expect(restored.status, GameStatus.running);
    expect(restored.players[0].remainingMs, 285000);
    expect(restored.turnStartedAt, resumeTime);
  });

  test('finishes game if active player timed out while app was closed', () async {
    final startTime = DateTime(2026, 1, 1, 12, 0, 0);
    repository.persistedSession = GameSession(
      players: const [
        Player(name: 'P1', remainingMs: 60000, moveCount: 0, initialMs: 300000),
        Player(name: 'P2', remainingMs: 300000, moveCount: 0, initialMs: 300000),
      ],
      activePlayerIndex: 0,
      status: GameStatus.running,
      turnStartedAt: startTime,
    );

    final resumeTime = startTime.add(const Duration(minutes: 2));
    final restored = await useCase(settings, now: resumeTime);

    expect(restored.status, GameStatus.finished);
    expect(restored.winnerIndex, 1);
    expect(restored.players[0].remainingMs, 0);
  });
}
