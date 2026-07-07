import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:chess_timer/app/constants/app_strings.dart';
import 'package:chess_timer/design_system/widgets/app_scaffold.dart';
import 'package:chess_timer/design_system/widgets/primary_button.dart';
import 'package:chess_timer/features/chess_timer/domain/entities/game_status.dart';
import 'package:chess_timer/features/chess_timer/domain/entities/timer_settings.dart';
import 'package:chess_timer/features/chess_timer/presentation/bloc/chess_timer_bloc.dart';
import 'package:chess_timer/features/chess_timer/presentation/bloc/chess_timer_event.dart';
import 'package:chess_timer/features/chess_timer/presentation/widgets/time_selector.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late TimerSettings _draft;
  late TextEditingController _playerOneController;
  late TextEditingController _playerTwoController;

  @override
  void initState() {
    super.initState();
    _draft = context.read<ChessTimerBloc>().state.settings;
    _playerOneController = TextEditingController(text: _draft.playerOneName);
    _playerTwoController = TextEditingController(text: _draft.playerTwoName);
  }

  @override
  void dispose() {
    _playerOneController.dispose();
    _playerTwoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(
        title: const Text(AppStrings.settings),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            AppStrings.timePresets,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          TimeSelector(
            selectedMinutes: _draft.presetMinutes,
            onSelected: (minutes) {
              setState(() {
                _draft = _draft.copyWith(presetMinutes: minutes);
              });
            },
          ),
          const SizedBox(height: 24),
          Text(
            AppStrings.increment,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          IncrementSelector(
            selectedSeconds: _draft.incrementSeconds,
            onSelected: (seconds) {
              setState(() {
                _draft = _draft.copyWith(incrementSeconds: seconds);
              });
            },
          ),
          const SizedBox(height: 24),
          Text(
            AppStrings.playerNames,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          TextField(
            decoration: const InputDecoration(
              labelText: AppStrings.playerOne,
              border: OutlineInputBorder(),
            ),
            controller: _playerOneController,
            onChanged: (value) {
              _draft = _draft.copyWith(playerOneName: value);
            },
          ),
          const SizedBox(height: 12),
          TextField(
            decoration: const InputDecoration(
              labelText: AppStrings.playerTwo,
              border: OutlineInputBorder(),
            ),
            controller: _playerTwoController,
            onChanged: (value) {
              _draft = _draft.copyWith(playerTwoName: value);
            },
          ),
          const SizedBox(height: 24),
          SwitchListTile(
            title: const Text(AppStrings.sound),
            value: _draft.soundEnabled,
            onChanged: (value) {
              setState(() {
                _draft = _draft.copyWith(soundEnabled: value);
              });
            },
          ),
          SwitchListTile(
            title: const Text(AppStrings.vibration),
            value: _draft.vibrationEnabled,
            onChanged: (value) {
              setState(() {
                _draft = _draft.copyWith(vibrationEnabled: value);
              });
            },
          ),
          ListTile(
            title: const Text(AppStrings.theme),
            subtitle: Text(_themeLabel(_draft.themeMode)),
            trailing: DropdownButton<ThemeMode>(
              value: _draft.themeMode,
              onChanged: (value) {
                if (value == null) {
                  return;
                }
                setState(() {
                  _draft = _draft.copyWith(themeMode: value);
                });
              },
              items: const [
                DropdownMenuItem(
                  value: ThemeMode.system,
                  child: Text(AppStrings.systemTheme),
                ),
                DropdownMenuItem(
                  value: ThemeMode.light,
                  child: Text(AppStrings.lightTheme),
                ),
                DropdownMenuItem(
                  value: ThemeMode.dark,
                  child: Text(AppStrings.darkTheme),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: AppStrings.save,
            onPressed: () => _saveSettings(context),
          ),
        ],
      ),
    );
  }

  String _themeLabel(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.light => AppStrings.lightTheme,
      ThemeMode.dark => AppStrings.darkTheme,
      ThemeMode.system => AppStrings.systemTheme,
    };
  }

  void _saveSettings(BuildContext context) {
    final bloc = context.read<ChessTimerBloc>();
    final status = bloc.state.session.status;

    if (status == GameStatus.running || status == GameStatus.paused) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.gameInProgress)),
      );
      return;
    }

    bloc.add(ChessTimerSettingsSaved(_draft));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(AppStrings.settingsSaved)),
    );
    context.pop();
  }
}
