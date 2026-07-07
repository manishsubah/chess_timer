import 'package:chess_timer/app/constants/app_strings.dart';
import 'package:chess_timer/features/chess_timer/data/repository/timer_repository_impl.dart';
import 'package:chess_timer/features/chess_timer/domain/entities/game_status.dart';
import 'package:chess_timer/features/chess_timer/domain/entities/timer_settings.dart';
import 'package:chess_timer/features/chess_timer/domain/usecases/timer_usecases.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late TimerRepositoryImpl repository;
  late ResetGameUseCase resetGameUseCase;
  late StartGameUseCase startGameUseCase;
  late SwitchPlayerUseCase switchPlayerUseCase;
  late PauseGameUseCase pauseGameUseCase;
  late ResumeGameUseCase resumeGameUseCase;
  late TickTimerUseCase tickTimerUseCase;

  const settings = TimerSettings(
    presetMinutes: 5,
    incrementSeconds: 2,
    soundEnabled: true,
    vibrationEnabled: true,
    themeMode: ThemeMode.system,
    playerOneName: AppStrings.playerOneDefault,
    playerTwoName: AppStrings.playerTwoDefault,
  );

  setUp(() {
    repository = TimerRepositoryImpl();
    resetGameUseCase = ResetGameUseCase(repository);
    startGameUseCase = StartGameUseCase(repository);
    switchPlayerUseCase = SwitchPlayerUseCase(repository);
    pauseGameUseCase = PauseGameUseCase(repository);
    resumeGameUseCase = ResumeGameUseCase(repository);
    tickTimerUseCase = TickTimerUseCase(repository);
    resetGameUseCase(settings);
  });

  test('start game sets running status and active player', () {
    final session = startGameUseCase(settings, startingPlayerIndex: 1);

    expect(session.status, GameStatus.running);
    expect(session.activePlayerIndex, 1);
    expect(session.turnStartedAt, isNotNull);
  });

  test('switch player applies fischer increment and move count', () {
    final startTime = DateTime(2026, 1, 1, 12);
    startGameUseCase(settings, startingPlayerIndex: 1);
    repository.saveSession(
      repository.getSession().copyWith(turnStartedAt: startTime),
    );

    final switched = switchPlayerUseCase(
      tappedPlayerIndex: 1,
      incrementSeconds: 2,
      now: startTime.add(const Duration(seconds: 10)),
    );

    expect(switched.activePlayerIndex, 0);
    expect(switched.players[1].moveCount, 1);
    expect(switched.players[1].remainingMs, greaterThan(0));
  });

  test('pause snapshots active remaining time', () {
    final startTime = DateTime(2026, 1, 1, 12);
    startGameUseCase(settings);
    repository.saveSession(
      repository.getSession().copyWith(turnStartedAt: startTime),
    );

    final paused = pauseGameUseCase(now: startTime.add(const Duration(seconds: 5)));

    expect(paused.status, GameStatus.paused);
    expect(paused.players[paused.activePlayerIndex].remainingMs, lessThan(300000));
  });

  test('resume restarts turn clock', () {
    startGameUseCase(settings);
    pauseGameUseCase();
    final resumed = resumeGameUseCase();

    expect(resumed.status, GameStatus.running);
    expect(resumed.turnStartedAt, isNotNull);
  });

  test('tick handles timeout', () {
    final startTime = DateTime(2026, 1, 1, 12);
    startGameUseCase(settings, startingPlayerIndex: 1);
    repository.saveSession(
      repository.getSession().copyWith(turnStartedAt: startTime),
    );

    final timedOut = tickTimerUseCase(
      now: startTime.add(const Duration(minutes: 6)),
    );

    expect(timedOut.status, GameStatus.finished);
    expect(timedOut.winnerIndex, 0);
  });
}
