import 'package:flutter_test/flutter_test.dart';

import 'package:chess_timer/features/chess_timer/data/models/game_session_model.dart';
import 'package:chess_timer/features/chess_timer/domain/entities/game_session.dart';
import 'package:chess_timer/features/chess_timer/domain/entities/game_status.dart';
import 'package:chess_timer/features/chess_timer/domain/entities/player.dart';

void main() {
  group('GameSessionModel', () {
    test('converts from/to Entity and JSON correctly', () {
      final now = DateTime(2026, 1, 1, 12, 0, 0);
      final session = GameSession(
        players: const [
          Player(name: 'Player 1', remainingMs: 300000, moveCount: 5, initialMs: 300000),
          Player(name: 'Player 2', remainingMs: 280000, moveCount: 4, initialMs: 300000),
        ],
        activePlayerIndex: 0,
        status: GameStatus.running,
        turnStartedAt: now,
        winnerIndex: null,
      );

      final model = GameSessionModel.fromEntity(session);
      final jsonMap = model.toJson();
      final restoredModel = GameSessionModel.fromJson(jsonMap);
      final restoredSession = restoredModel.toEntity();

      expect(restoredSession.activePlayerIndex, session.activePlayerIndex);
      expect(restoredSession.status, session.status);
      expect(restoredSession.turnStartedAt, session.turnStartedAt);
      expect(restoredSession.players.length, 2);
      expect(restoredSession.players[0].remainingMs, 300000);
      expect(restoredSession.players[1].remainingMs, 280000);
    });
  });
}
