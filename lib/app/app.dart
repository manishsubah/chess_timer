import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:chess_timer/design_system/theme.dart';
import 'package:chess_timer/features/chess_timer/presentation/bloc/chess_timer_bloc.dart';
import 'package:chess_timer/features/chess_timer/presentation/bloc/chess_timer_event.dart';
import 'package:chess_timer/features/chess_timer/presentation/bloc/chess_timer_state.dart';
import 'package:chess_timer/features/chess_timer/presentation/pages/settings_page.dart';
import 'package:chess_timer/features/chess_timer/presentation/pages/timer_page.dart';
import 'package:chess_timer/app/constants/app_strings.dart';
import 'package:chess_timer/app/di/injection.dart';

class ChessTimerApp extends StatelessWidget {//testingmaster coding
  const ChessTimerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ChessTimerBloc>()..add(const ChessTimerInitialized()),
      child: BlocBuilder<ChessTimerBloc, ChessTimerState>(
        buildWhen: (previous, current) =>
            previous.settings.themeMode != current.settings.themeMode,
        builder: (context, state) {
          return MaterialApp.router(
            title: AppStrings.appTitle,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: state.settings.themeMode,
            routerConfig: _router,
          );
        },
      ),
    );
  }
}

final GoRouter _router = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const TimerPage(),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsPage(),
    ),
  ],
);
