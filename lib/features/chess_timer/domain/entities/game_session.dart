import 'package:equatable/equatable.dart';

import 'package:chess_timer/features/chess_timer/domain/entities/game_status.dart';
import 'package:chess_timer/features/chess_timer/domain/entities/player.dart';

class GameSession extends Equatable {
  const GameSession({
    required this.players,
    required this.activePlayerIndex,
    required this.status,
    this.turnStartedAt,
    this.winnerIndex,
  });

  final List<Player> players;
  final int activePlayerIndex;
  final GameStatus status;
  final DateTime? turnStartedAt;
  final int? winnerIndex;

  GameSession copyWith({
    List<Player>? players,
    int? activePlayerIndex,
    GameStatus? status,
    DateTime? turnStartedAt,
    int? winnerIndex,
    bool clearTurnStartedAt = false,
    bool clearWinnerIndex = false,
  }) {
    return GameSession(
      players: players ?? this.players,
      activePlayerIndex: activePlayerIndex ?? this.activePlayerIndex,
      status: status ?? this.status,
      turnStartedAt:
          clearTurnStartedAt ? null : turnStartedAt ?? this.turnStartedAt,
      winnerIndex: clearWinnerIndex ? null : winnerIndex ?? this.winnerIndex,
    );
  }

  @override
  List<Object?> get props => [
        players,
        activePlayerIndex,
        status,
        turnStartedAt,
        winnerIndex,
      ];
}
