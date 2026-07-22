import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:chess_timer/app/constants/app_constants.dart';
import 'package:chess_timer/app/constants/app_strings.dart';
import 'package:chess_timer/core/services/audio_service.dart';
import 'package:chess_timer/core/services/vibration_service.dart';
import 'package:chess_timer/features/chess_timer/domain/entities/game_status.dart';
import 'package:chess_timer/features/chess_timer/domain/entities/timer_settings.dart';
import 'package:chess_timer/features/chess_timer/domain/usecases/settings_usecases.dart';
import 'package:chess_timer/features/chess_timer/domain/usecases/timer_usecases.dart';
import 'package:chess_timer/features/chess_timer/presentation/bloc/chess_timer_event.dart';
import 'package:chess_timer/features/chess_timer/presentation/bloc/chess_timer_state.dart';

@injectable
class ChessTimerBloc extends Bloc<ChessTimerEvent, ChessTimerState>
    with WidgetsBindingObserver {
  ChessTimerBloc({
    required LoadSettingsUseCase loadSettingsUseCase,
    required SaveSettingsUseCase saveSettingsUseCase,
    required StartGameUseCase startGameUseCase,
    required PauseGameUseCase pauseGameUseCase,
    required ResumeGameUseCase resumeGameUseCase,
    required ResetGameUseCase resetGameUseCase,
    required SwitchPlayerUseCase switchPlayerUseCase,
    required TickTimerUseCase tickTimerUseCase,
    required GetDisplaySessionUseCase getDisplaySessionUseCase,
    required RestoreGameSessionUseCase restoreGameSessionUseCase,
    required AudioService audioService,
    required VibrationService vibrationService,
  })  : _loadSettingsUseCase = loadSettingsUseCase,
        _saveSettingsUseCase = saveSettingsUseCase,
        _startGameUseCase = startGameUseCase,
        _pauseGameUseCase = pauseGameUseCase,
        _resumeGameUseCase = resumeGameUseCase,
        _resetGameUseCase = resetGameUseCase,
        _switchPlayerUseCase = switchPlayerUseCase,
        _tickTimerUseCase = tickTimerUseCase,
        _getDisplaySessionUseCase = getDisplaySessionUseCase,
        _restoreGameSessionUseCase = restoreGameSessionUseCase,
        _audioService = audioService,
        _vibrationService = vibrationService,
        super(
          ChessTimerState(
            session: resetGameUseCase(_defaultSettings()),
            settings: _defaultSettings(),
          ),
        ) {
    WidgetsBinding.instance.addObserver(this);
    on<ChessTimerInitialized>(_onInitialized);
    on<ChessTimerStarted>(_onStarted);
    on<ChessTimerPaused>(_onPaused);
    on<ChessTimerResumed>(_onResumed);
    on<ChessTimerReset>(_onReset);
    on<ChessTimerPlayerTapped>(_onPlayerTapped);
    on<ChessTimerTick>(_onTick);
    on<ChessTimerSettingsUpdated>(_onSettingsUpdated);
    on<ChessTimerSettingsSaved>(_onSettingsSaved);
    on<ChessTimerSoundToggled>(_onSoundToggled);
  }

  final LoadSettingsUseCase _loadSettingsUseCase;
  final SaveSettingsUseCase _saveSettingsUseCase;
  final StartGameUseCase _startGameUseCase;
  final PauseGameUseCase _pauseGameUseCase;
  final ResumeGameUseCase _resumeGameUseCase;
  final ResetGameUseCase _resetGameUseCase;
  final SwitchPlayerUseCase _switchPlayerUseCase;
  final TickTimerUseCase _tickTimerUseCase;
  final GetDisplaySessionUseCase _getDisplaySessionUseCase;
  final RestoreGameSessionUseCase _restoreGameSessionUseCase;
  final AudioService _audioService;
  final VibrationService _vibrationService;

  Timer? _ticker;

  static TimerSettings _defaultSettings() {
    return const TimerSettings(
      presetMinutes: AppConstants.defaultPresetMinutes,
      incrementSeconds: AppConstants.defaultIncrementSeconds,
      soundEnabled: true,
      vibrationEnabled: true,
      themeMode: ThemeMode.system,
      playerOneName: AppStrings.playerOneDefault,
      playerTwoName: AppStrings.playerTwoDefault,
    );
  }

  Future<void> _onInitialized(
    ChessTimerInitialized event,
    Emitter<ChessTimerState> emit,
  ) async {
    final settings = await _loadSettingsUseCase();
    final session = await _restoreGameSessionUseCase(settings);
    emit(state.copyWith(settings: settings, session: session));
    if (session.status == GameStatus.running) {
      _startTicker(emit);
    }
  }

  void _onStarted(ChessTimerStarted event, Emitter<ChessTimerState> emit) {
    if (state.session.status == GameStatus.running) {
      return;
    }

    final session = state.session.status == GameStatus.paused
        ? _resumeGameUseCase()
        : _startGameUseCase(
            state.settings,
            startingPlayerIndex: event.startingPlayerIndex,
          );

    emit(state.copyWith(session: session));
    _startTicker(emit);
  }

  void _onPaused(ChessTimerPaused event, Emitter<ChessTimerState> emit) {
    if (state.session.status == GameStatus.running) {
      _stopTicker();
      emit(state.copyWith(session: _pauseGameUseCase()));
      return;
    }

    if (state.session.status == GameStatus.idle ||
        state.session.status == GameStatus.paused ||
        state.session.status == GameStatus.finished) {
      add(const ChessTimerStarted());
    }
  }

  void _onResumed(ChessTimerResumed event, Emitter<ChessTimerState> emit) {
    if (state.session.status != GameStatus.paused) {
      return;
    }
    emit(state.copyWith(session: _resumeGameUseCase()));
    _startTicker(emit);
  }

  void _onReset(ChessTimerReset event, Emitter<ChessTimerState> emit) {
    _stopTicker();
    emit(state.copyWith(session: _resetGameUseCase(state.settings)));
  }

  Future<void> _onPlayerTapped(
    ChessTimerPlayerTapped event,
    Emitter<ChessTimerState> emit,
  ) async {
    if (state.session.status == GameStatus.idle) {
      add(ChessTimerStarted(startingPlayerIndex: event.playerIndex));
      return;
    }

    if (state.session.status != GameStatus.running) {
      return;
    }

    final previousStatus = state.session.status;
    final updated = _switchPlayerUseCase(
      tappedPlayerIndex: event.playerIndex,
      incrementSeconds: state.settings.incrementSeconds,
    );

    if (updated.activePlayerIndex != state.session.activePlayerIndex) {
      await _triggerSwitchFeedback();
    }

    emit(state.copyWith(session: updated));

    if (updated.status == GameStatus.finished) {
      _stopTicker();
      if (state.settings.vibrationEnabled) {
        await _vibrationService.vibrateOnTimeout();
      }
      return;
    }

    if (previousStatus == GameStatus.running &&
        updated.status == GameStatus.running) {
      _startTicker(emit);
    }
  }

  void _onTick(ChessTimerTick event, Emitter<ChessTimerState> emit) {
    if (state.session.status != GameStatus.running) {
      return;
    }

    final timedOut = _tickTimerUseCase();
    if (timedOut.status == GameStatus.finished) {
      _stopTicker();
      emit(state.copyWith(session: timedOut));
      if (state.settings.vibrationEnabled) {
        _vibrationService.vibrateOnTimeout();
      }
      return;
    }

    emit(state.copyWith(session: _getDisplaySessionUseCase()));
  }

  void _onSettingsUpdated(
    ChessTimerSettingsUpdated event,
    Emitter<ChessTimerState> emit,
  ) {
    emit(state.copyWith(settings: event.settings));
  }

  Future<void> _onSettingsSaved(
    ChessTimerSettingsSaved event,
    Emitter<ChessTimerState> emit,
  ) async {
    await _saveSettingsUseCase(event.settings);
    _stopTicker();
    final session = _resetGameUseCase(event.settings);
    emit(state.copyWith(settings: event.settings, session: session));
  }

  Future<void> _onSoundToggled(
    ChessTimerSoundToggled event,
    Emitter<ChessTimerState> emit,
  ) async {
    final updatedSettings =
        state.settings.copyWith(soundEnabled: !state.settings.soundEnabled);
    await _saveSettingsUseCase(updatedSettings);
    emit(state.copyWith(settings: updatedSettings));
  }

  void _startTicker(Emitter<ChessTimerState> emit) {
    _stopTicker();
    _ticker = Timer.periodic(
      const Duration(milliseconds: AppConstants.tickIntervalMs),
      (_) => add(const ChessTimerTick()),
    );
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  Future<void> _triggerSwitchFeedback() async {
    if (state.settings.soundEnabled) {
      await _audioService.playSwitchSound();
    }
    if (state.settings.vibrationEnabled) {
      await _vibrationService.vibrateOnSwitch();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        this.state.session.status == GameStatus.running) {
      add(const ChessTimerTick());
    }
  }

  @override
  Future<void> close() {
    WidgetsBinding.instance.removeObserver(this);
    _stopTicker();
    return super.close();
  }
}
