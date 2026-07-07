import 'package:equatable/equatable.dart';

import 'package:chess_timer/features/chess_timer/domain/entities/game_session.dart';
import 'package:chess_timer/features/chess_timer/domain/entities/timer_settings.dart';

class ChessTimerState extends Equatable {
  const ChessTimerState({
    required this.session,
    required this.settings,
  });

  final GameSession session;
  final TimerSettings settings;

  ChessTimerState copyWith({
    GameSession? session,
    TimerSettings? settings,
  }) {
    return ChessTimerState(
      session: session ?? this.session,
      settings: settings ?? this.settings,
    );
  }

  @override
  List<Object?> get props => [session, settings];
}
