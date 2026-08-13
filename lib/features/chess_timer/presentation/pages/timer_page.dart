import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:chess_timer/app/constants/app_constants.dart';
import 'package:chess_timer/app/constants/app_strings.dart';
import 'package:chess_timer/design_system/colors.dart';
import 'package:chess_timer/features/chess_timer/domain/entities/game_status.dart';
import 'package:chess_timer/features/chess_timer/presentation/bloc/chess_timer_bloc.dart';
import 'package:chess_timer/features/chess_timer/presentation/bloc/chess_timer_event.dart';
import 'package:chess_timer/features/chess_timer/presentation/bloc/chess_timer_state.dart';
import 'package:chess_timer/features/chess_timer/presentation/widgets/control_buttons.dart';
import 'package:chess_timer/features/chess_timer/presentation/widgets/player_timer.dart';

import 'package:chess_timer/app/di/injection.dart';
import 'package:chess_timer/core/services/ad_service.dart';

class TimerPage extends StatefulWidget {
  const TimerPage({super.key});

  @override
  State<TimerPage> createState() => _TimerPageState();
}

class _TimerPageState extends State<TimerPage> {
  @override
  void initState() {
    super.initState();
    getIt<AdService>().loadInterstitialAd();
  }

  void _handleReset() {
    final bloc = context.read<ChessTimerBloc>();
    getIt<AdService>().showInterstitialAd(
      onAdDismissed: () {
        bloc.add(const ChessTimerReset());
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChessTimerBloc, ChessTimerState>(
      builder: (context, state) {
        final session = state.session;
        final topPlayer = session.players[0];
        final bottomPlayer = session.players[1];

        return Scaffold(
          body: Stack(
            children: [
              Column(
                children: [
                  Expanded(
                    child: PlayerTimer(
                      player: topPlayer,
                      isActive: session.activePlayerIndex == 0 &&
                          session.status != GameStatus.idle,
                      isTopPlayer: true,
                      onTap: () => _onPlayerTap(context, 0, session.status),
                    ),
                  ),
                  ControlButtons(
                    status: session.status,
                    soundEnabled: state.settings.soundEnabled,
                    onReset: _handleReset,
                    onPauseResume: () => _onPauseResume(context, session.status),
                    onSettings: () => context.push('/settings'),
                    onSoundToggle: () => context
                        .read<ChessTimerBloc>()
                        .add(const ChessTimerSoundToggled()),
                  ),
                  Expanded(
                    child: PlayerTimer(
                      player: bottomPlayer,
                      isActive: session.activePlayerIndex == 1 &&
                          session.status != GameStatus.idle,
                      isTopPlayer: false,
                      onTap: () => _onPlayerTap(context, 1, session.status),
                    ),
                  ),
                ],
              ),
              Positioned(
                top: MediaQuery.paddingOf(context).top + AppConstants.controlBarHeight / 4,
                left: 8,
                child: IconButton(
                  onPressed: () => context.push('/settings'),
                  icon: const Icon(Icons.arrow_back),
                ),
              ),
              if (session.status == GameStatus.finished)
                _GameOverOverlay(
                  winnerName: session.players[session.winnerIndex ?? 1].name,
                  onReset: _handleReset,
                ),
            ],
          ),
        );
      },
    );
  }

  void _onPlayerTap(BuildContext context, int index, GameStatus status) {
    if (status == GameStatus.paused || status == GameStatus.finished) {
      return;
    }
    context.read<ChessTimerBloc>().add(ChessTimerPlayerTapped(index));
  }

  void _onPauseResume(BuildContext context, GameStatus status) {
    final bloc = context.read<ChessTimerBloc>();
    if (status == GameStatus.running) {
      bloc.add(const ChessTimerPaused());
      return;
    }
    if (status == GameStatus.paused) {
      bloc.add(const ChessTimerResumed());
      return;
    }
    bloc.add(const ChessTimerPaused());
  }
}

class _GameOverOverlay extends StatelessWidget {
  const _GameOverOverlay({
    required this.winnerName,
    required this.onReset,
  });

  final String winnerName;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.gameOverOverlay,
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AppStrings.gameOver,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            '$winnerName ${AppStrings.wins}',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: onReset,
            child: const Text(AppStrings.reset),
          ),
        ],
      ),
    );
  }
}
