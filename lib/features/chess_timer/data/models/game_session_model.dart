import 'package:chess_timer/features/chess_timer/domain/entities/game_session.dart';
import 'package:chess_timer/features/chess_timer/domain/entities/game_status.dart';
import 'package:chess_timer/features/chess_timer/domain/entities/player.dart';

class PlayerModel {
  const PlayerModel({
    required this.name,
    required this.remainingMs,
    required this.moveCount,
    required this.initialMs,
  });

  factory PlayerModel.fromEntity(Player player) {
    return PlayerModel(
      name: player.name,
      remainingMs: player.remainingMs,
      moveCount: player.moveCount,
      initialMs: player.initialMs,
    );
  }

  factory PlayerModel.fromJson(Map<String, dynamic> json) {
    return PlayerModel(
      name: json['name'] as String? ?? '',
      remainingMs: json['remainingMs'] as int? ?? 0,
      moveCount: json['moveCount'] as int? ?? 0,
      initialMs: json['initialMs'] as int? ?? 0,
    );
  }

  final String name;
  final int remainingMs;
  final int moveCount;
  final int initialMs;

  Player toEntity() {
    return Player(
      name: name,
      remainingMs: remainingMs,
      moveCount: moveCount,
      initialMs: initialMs,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'remainingMs': remainingMs,
      'moveCount': moveCount,
      'initialMs': initialMs,
    };
  }
}

class GameSessionModel {
  const GameSessionModel({
    required this.players,
    required this.activePlayerIndex,
    required this.statusName,
    this.turnStartedAtIso,
    this.winnerIndex,
  });

  factory GameSessionModel.fromEntity(GameSession session) {
    return GameSessionModel(
      players: session.players.map(PlayerModel.fromEntity).toList(),
      activePlayerIndex: session.activePlayerIndex,
      statusName: session.status.name,
      turnStartedAtIso: session.turnStartedAt?.toIso8601String(),
      winnerIndex: session.winnerIndex,
    );
  }

  factory GameSessionModel.fromJson(Map<String, dynamic> json) {
    final rawPlayers = json['players'] as List<dynamic>? ?? [];
    return GameSessionModel(
      players: rawPlayers
          .map((e) => PlayerModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      activePlayerIndex: json['activePlayerIndex'] as int? ?? 0,
      statusName: json['statusName'] as String? ?? GameStatus.idle.name,
      turnStartedAtIso: json['turnStartedAtIso'] as String?,
      winnerIndex: json['winnerIndex'] as int?,
    );
  }

  final List<PlayerModel> players;
  final int activePlayerIndex;
  final String statusName;
  final String? turnStartedAtIso;
  final int? winnerIndex;

  GameSession toEntity() {
    final parsedStatus = GameStatus.values.firstWhere(
      (e) => e.name == statusName,
      orElse: () => GameStatus.idle,
    );
    final turnStartedAt =
        turnStartedAtIso != null ? DateTime.tryParse(turnStartedAtIso!) : null;

    return GameSession(
      players: players.map((p) => p.toEntity()).toList(),
      activePlayerIndex: activePlayerIndex,
      status: parsedStatus,
      turnStartedAt: turnStartedAt,
      winnerIndex: winnerIndex,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'players': players.map((p) => p.toJson()).toList(),
      'activePlayerIndex': activePlayerIndex,
      'statusName': statusName,
      'turnStartedAtIso': turnStartedAtIso,
      'winnerIndex': winnerIndex,
    };
  }
}
