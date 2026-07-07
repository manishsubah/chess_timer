import 'package:equatable/equatable.dart';

class Player extends Equatable {
  const Player({
    required this.name,
    required this.remainingMs,
    required this.moveCount,
    required this.initialMs,
  });

  final String name;
  final int remainingMs;
  final int moveCount;
  final int initialMs;

  Player copyWith({
    String? name,
    int? remainingMs,
    int? moveCount,
    int? initialMs,
  }) {
    return Player(
      name: name ?? this.name,
      remainingMs: remainingMs ?? this.remainingMs,
      moveCount: moveCount ?? this.moveCount,
      initialMs: initialMs ?? this.initialMs,
    );
  }

  @override
  List<Object?> get props => [name, remainingMs, moveCount, initialMs];
}
