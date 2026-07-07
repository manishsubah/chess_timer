import 'package:flutter/material.dart';

import 'package:chess_timer/app/constants/app_constants.dart';
import 'package:chess_timer/design_system/colors.dart';
import 'package:chess_timer/features/chess_timer/domain/entities/game_status.dart';

class ControlButtons extends StatelessWidget {
  const ControlButtons({
    super.key,
    required this.status,
    required this.soundEnabled,
    required this.onReset,
    required this.onPauseResume,
    required this.onSettings,
    required this.onSoundToggle,
  });

  final GameStatus status;
  final bool soundEnabled;
  final VoidCallback onReset;
  final VoidCallback onPauseResume;
  final VoidCallback onSettings;
  final VoidCallback onSoundToggle;

  @override
  Widget build(BuildContext context) {
    final isRunning = status == GameStatus.running;
    final isPaused = status == GameStatus.paused;
    final showPause = isRunning || isPaused;

    return Container(
      height: AppConstants.controlBarHeight,
      color: AppColors.controlBar,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _ControlIconButton(
            icon: Icons.refresh,
            onPressed: onReset,
          ),
          _ControlIconButton(
            icon: showPause
                ? (isRunning ? Icons.pause : Icons.play_arrow)
                : Icons.play_arrow,
            onPressed: onPauseResume,
          ),
          _ControlIconButton(
            icon: Icons.timer_outlined,
            onPressed: onSettings,
          ),
          _ControlIconButton(
            icon: soundEnabled ? Icons.volume_up : Icons.volume_off,
            onPressed: onSoundToggle,
          ),
        ],
      ),
    );
  }
}

class _ControlIconButton extends StatelessWidget {
  const _ControlIconButton({
    required this.icon,
    required this.onPressed,
  });

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(icon, color: AppColors.controlBarIcon),
    );
  }
}
