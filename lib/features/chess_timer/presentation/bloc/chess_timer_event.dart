import 'package:equatable/equatable.dart';

import 'package:chess_timer/features/chess_timer/domain/entities/timer_settings.dart';

abstract class ChessTimerEvent extends Equatable {
  const ChessTimerEvent();

  @override
  List<Object?> get props => [];
}

class ChessTimerStarted extends ChessTimerEvent {
  const ChessTimerStarted({this.startingPlayerIndex = 1});

  final int startingPlayerIndex;

  @override
  List<Object?> get props => [startingPlayerIndex];
}

class ChessTimerPaused extends ChessTimerEvent {
  const ChessTimerPaused();
}

class ChessTimerResumed extends ChessTimerEvent {
  const ChessTimerResumed();
}

class ChessTimerReset extends ChessTimerEvent {
  const ChessTimerReset();
}

class ChessTimerPlayerTapped extends ChessTimerEvent {
  const ChessTimerPlayerTapped(this.playerIndex);

  final int playerIndex;

  @override
  List<Object?> get props => [playerIndex];
}

class ChessTimerTick extends ChessTimerEvent {
  const ChessTimerTick();
}

class ChessTimerInitialized extends ChessTimerEvent {
  const ChessTimerInitialized();
}

class ChessTimerSettingsUpdated extends ChessTimerEvent {
  const ChessTimerSettingsUpdated(this.settings);

  final TimerSettings settings;

  @override
  List<Object?> get props => [settings];
}

class ChessTimerSettingsSaved extends ChessTimerEvent {
  const ChessTimerSettingsSaved(this.settings);

  final TimerSettings settings;

  @override
  List<Object?> get props => [settings];
}

class ChessTimerSoundToggled extends ChessTimerEvent {
  const ChessTimerSoundToggled();
}
