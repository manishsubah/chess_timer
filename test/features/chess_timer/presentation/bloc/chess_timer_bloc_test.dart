import 'package:bloc_test/bloc_test.dart';
import 'package:chess_timer/app/constants/app_strings.dart';
import 'package:chess_timer/core/services/audio_service.dart';
import 'package:chess_timer/core/services/vibration_service.dart';
import 'package:chess_timer/features/chess_timer/domain/repository/timer_repository.dart';
import 'package:chess_timer/features/chess_timer/data/repository/timer_repository_impl.dart';
import 'package:chess_timer/features/chess_timer/domain/entities/game_status.dart';
import 'package:chess_timer/features/chess_timer/domain/entities/timer_settings.dart';
import 'package:chess_timer/features/chess_timer/domain/usecases/settings_usecases.dart';
import 'package:chess_timer/features/chess_timer/domain/usecases/timer_usecases.dart';
import 'package:chess_timer/features/chess_timer/presentation/bloc/chess_timer_bloc.dart';
import 'package:chess_timer/features/chess_timer/presentation/bloc/chess_timer_event.dart';
import 'package:chess_timer/features/chess_timer/presentation/bloc/chess_timer_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSettingsRepository extends Mock implements SettingsRepository {}

class _MockAudioService extends Mock implements AudioService {}

class _MockVibrationService extends Mock implements VibrationService {}

void main() {
  late TimerRepositoryImpl timerRepository;
  late _MockSettingsRepository settingsRepository;
  late _MockAudioService audioService;
  late _MockVibrationService vibrationService;

  const settings = TimerSettings(
    presetMinutes: 5,
    incrementSeconds: 0,
    soundEnabled: true,
    vibrationEnabled: false,
    themeMode: ThemeMode.system,
    playerOneName: AppStrings.playerOneDefault,
    playerTwoName: AppStrings.playerTwoDefault,
  );

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerFallbackValue(settings);
  });

  ChessTimerBloc buildBloc() {
    timerRepository = TimerRepositoryImpl();
    return ChessTimerBloc(
      loadSettingsUseCase: LoadSettingsUseCase(settingsRepository),
      saveSettingsUseCase: SaveSettingsUseCase(settingsRepository),
      startGameUseCase: StartGameUseCase(timerRepository),
      pauseGameUseCase: PauseGameUseCase(timerRepository),
      resumeGameUseCase: ResumeGameUseCase(timerRepository),
      resetGameUseCase: ResetGameUseCase(timerRepository),
      switchPlayerUseCase: SwitchPlayerUseCase(timerRepository),
      tickTimerUseCase: TickTimerUseCase(timerRepository),
      getDisplaySessionUseCase: GetDisplaySessionUseCase(timerRepository),
      restoreGameSessionUseCase: RestoreGameSessionUseCase(timerRepository),
      audioService: audioService,
      vibrationService: vibrationService,
    );
  }

  setUp(() {
    settingsRepository = _MockSettingsRepository();
    audioService = _MockAudioService();
    vibrationService = _MockVibrationService();

    when(() => settingsRepository.loadSettings()).thenAnswer((_) async => settings);
    when(() => settingsRepository.saveSettings(any())).thenAnswer((_) async {});
    when(() => audioService.playSwitchSound()).thenAnswer((_) async {});
    when(() => vibrationService.vibrateOnSwitch()).thenAnswer((_) async {});
    when(() => vibrationService.vibrateOnTimeout()).thenAnswer((_) async {});
  });

  blocTest<ChessTimerBloc, ChessTimerState>(
    'initializes with loaded settings',
    build: buildBloc,
    act: (bloc) => bloc.add(const ChessTimerInitialized()),
    expect: () => [
      isA<ChessTimerState>()
          .having((s) => s.settings.presetMinutes, 'preset', 5)
          .having((s) => s.session.status, 'status', GameStatus.idle),
    ],
  );

  blocTest<ChessTimerBloc, ChessTimerState>(
    'starts game on play',
    build: buildBloc,
    seed: () => ChessTimerState(
      session: ResetGameUseCase(TimerRepositoryImpl())(settings),
      settings: settings,
    ),
    act: (bloc) => bloc.add(const ChessTimerStarted()),
    expect: () => [
      isA<ChessTimerState>().having(
        (s) => s.session.status,
        'status',
        GameStatus.running,
      ),
    ],
  );

  blocTest<ChessTimerBloc, ChessTimerState>(
    'resets game to idle',
    build: buildBloc,
    seed: () {
      final repo = TimerRepositoryImpl();
      final started = StartGameUseCase(repo)(settings);
      return ChessTimerState(session: started, settings: settings);
    },
    act: (bloc) => bloc.add(const ChessTimerReset()),
    expect: () => [
      isA<ChessTimerState>().having(
        (s) => s.session.status,
        'status',
        GameStatus.idle,
      ),
    ],
  );
}
