import 'dart:math';

import 'package:flutter/material.dart';

import 'package:chess_timer/core/utils/timer_utils.dart';
import 'package:chess_timer/design_system/colors.dart';
import 'package:chess_timer/design_system/spacing.dart';
import 'package:chess_timer/design_system/typography.dart';
import 'package:chess_timer/design_system/widgets/arc_timer_progress.dart';
import 'package:chess_timer/features/chess_timer/domain/entities/player.dart';

class PlayerTimer extends StatelessWidget {
  const PlayerTimer({
    super.key,
    required this.player,
    required this.isActive,
    required this.isTopPlayer,
    required this.onTap,
  });

  final Player player;
  final bool isActive;
  final bool isTopPlayer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final panel = AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      color: isActive ? AppColors.playerActive : AppColors.playerInactive,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final arcSize =
              min(constraints.maxWidth * 0.55, constraints.maxHeight * 0.75);
          final timerStyle = AppTypography.timerDisplay(
            context,
            isActive: isActive,
          ).copyWith(fontSize: arcSize * 0.22);

          return Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              child: Stack(
                children: [
                  Center(
                    child: ArcTimerProgress(
                      progress: calculateProgress(
                        player.remainingMs,
                        player.initialMs,
                      ),
                      isActive: isActive,
                      size: arcSize,
                      child: Text(
                        formatDurationMs(player.remainingMs),
                        style: timerStyle,
                      ),
                    ),
                  ),
                  Positioned(
                    top: AppSpacing.md,
                    right: AppSpacing.md,
                    child: Text(
                      'Moves: ${player.moveCount}',
                      style: AppTypography.moveCount(
                        context,
                        isActive: isActive,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: AppSpacing.md,
                    left: AppSpacing.md,
                    right: AppSpacing.md,
                    child: Text(
                      player.name,
                      textAlign: TextAlign.center,
                      style: AppTypography.playerName(
                        context,
                        isActive: isActive,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );

    if (isTopPlayer) {
      return Transform.rotate(
        angle: pi,
        child: panel,
      );
    }

    return panel;
  }
}
