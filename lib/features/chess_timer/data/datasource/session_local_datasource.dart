import 'dart:convert';

import 'package:injectable/injectable.dart';

import 'package:chess_timer/core/cache/local_storage.dart';
import 'package:chess_timer/features/chess_timer/data/models/game_session_model.dart';

@lazySingleton
class SessionLocalDataSource {
  SessionLocalDataSource(this._localStorage);

  final LocalStorage _localStorage;

  static const _sessionKey = 'active_game_session';

  Future<void> saveSession(GameSessionModel session) async {
    final jsonString = jsonEncode(session.toJson());
    await _localStorage.setString(_sessionKey, jsonString);
  }

  Future<GameSessionModel?> loadSession() async {
    final jsonString = _localStorage.getString(_sessionKey);
    if (jsonString == null || jsonString.isEmpty) {
      return null;
    }
    try {
      final Map<String, dynamic> jsonMap =
          jsonDecode(jsonString) as Map<String, dynamic>;
      return GameSessionModel.fromJson(jsonMap);
    } catch (_) {
      return null;
    }
  }

  Future<void> clearSession() async {
    await _localStorage.setString(_sessionKey, '');
  }
}
