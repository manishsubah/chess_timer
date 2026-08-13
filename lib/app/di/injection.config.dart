// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:chess_timer/app/di/register_module.dart' as _i658;
import 'package:chess_timer/core/cache/local_storage.dart' as _i276;
import 'package:chess_timer/core/services/ad_service.dart' as _i783;
import 'package:chess_timer/core/services/audio_service.dart' as _i941;
import 'package:chess_timer/core/services/vibration_service.dart' as _i708;
import 'package:chess_timer/features/chess_timer/data/datasource/session_local_datasource.dart'
    as _i566;
import 'package:chess_timer/features/chess_timer/data/datasource/settings_local_datasource.dart'
    as _i536;
import 'package:chess_timer/features/chess_timer/data/repository/settings_repository_impl.dart'
    as _i574;
import 'package:chess_timer/features/chess_timer/data/repository/timer_repository_impl.dart'
    as _i406;
import 'package:chess_timer/features/chess_timer/domain/repository/timer_repository.dart'
    as _i356;
import 'package:chess_timer/features/chess_timer/domain/usecases/settings_usecases.dart'
    as _i437;
import 'package:chess_timer/features/chess_timer/domain/usecases/timer_usecases.dart'
    as _i92;
import 'package:chess_timer/features/chess_timer/presentation/bloc/chess_timer_bloc.dart'
    as _i266;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared_preferences/shared_preferences.dart' as _i460;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final registerModule = _$RegisterModule();
    await gh.factoryAsync<_i460.SharedPreferences>(
      () => registerModule.sharedPreferences,
      preResolve: true,
    );
    gh.lazySingleton<_i708.VibrationService>(
      () => _i708.HapticVibrationService(),
    );
    gh.lazySingleton<_i276.LocalStorage>(
      () => registerModule.localStorage(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i783.AdService>(() => _i783.AdServiceImpl());
    gh.lazySingleton<_i941.AudioService>(() => _i941.SystemAudioService());
    gh.lazySingleton<_i566.SessionLocalDataSource>(
      () => _i566.SessionLocalDataSource(gh<_i276.LocalStorage>()),
    );
    gh.lazySingleton<_i536.SettingsLocalDataSource>(
      () => _i536.SettingsLocalDataSource(gh<_i276.LocalStorage>()),
    );
    gh.lazySingleton<_i356.TimerRepository>(
      () => _i406.TimerRepositoryImpl(gh<_i566.SessionLocalDataSource>()),
    );
    gh.lazySingleton<_i356.SettingsRepository>(
      () => _i574.SettingsRepositoryImpl(gh<_i536.SettingsLocalDataSource>()),
    );
    gh.factory<_i92.StartGameUseCase>(
      () => _i92.StartGameUseCase(gh<_i356.TimerRepository>()),
    );
    gh.factory<_i92.PauseGameUseCase>(
      () => _i92.PauseGameUseCase(gh<_i356.TimerRepository>()),
    );
    gh.factory<_i92.ResumeGameUseCase>(
      () => _i92.ResumeGameUseCase(gh<_i356.TimerRepository>()),
    );
    gh.factory<_i92.ResetGameUseCase>(
      () => _i92.ResetGameUseCase(gh<_i356.TimerRepository>()),
    );
    gh.factory<_i92.SwitchPlayerUseCase>(
      () => _i92.SwitchPlayerUseCase(gh<_i356.TimerRepository>()),
    );
    gh.factory<_i92.TickTimerUseCase>(
      () => _i92.TickTimerUseCase(gh<_i356.TimerRepository>()),
    );
    gh.factory<_i92.GetDisplaySessionUseCase>(
      () => _i92.GetDisplaySessionUseCase(gh<_i356.TimerRepository>()),
    );
    gh.factory<_i92.HandleTimeoutUseCase>(
      () => _i92.HandleTimeoutUseCase(gh<_i356.TimerRepository>()),
    );
    gh.factory<_i92.RestoreGameSessionUseCase>(
      () => _i92.RestoreGameSessionUseCase(gh<_i356.TimerRepository>()),
    );
    gh.factory<_i437.LoadSettingsUseCase>(
      () => _i437.LoadSettingsUseCase(gh<_i356.SettingsRepository>()),
    );
    gh.factory<_i437.SaveSettingsUseCase>(
      () => _i437.SaveSettingsUseCase(gh<_i356.SettingsRepository>()),
    );
    gh.factory<_i266.ChessTimerBloc>(
      () => _i266.ChessTimerBloc(
        loadSettingsUseCase: gh<_i437.LoadSettingsUseCase>(),
        saveSettingsUseCase: gh<_i437.SaveSettingsUseCase>(),
        startGameUseCase: gh<_i92.StartGameUseCase>(),
        pauseGameUseCase: gh<_i92.PauseGameUseCase>(),
        resumeGameUseCase: gh<_i92.ResumeGameUseCase>(),
        resetGameUseCase: gh<_i92.ResetGameUseCase>(),
        switchPlayerUseCase: gh<_i92.SwitchPlayerUseCase>(),
        tickTimerUseCase: gh<_i92.TickTimerUseCase>(),
        getDisplaySessionUseCase: gh<_i92.GetDisplaySessionUseCase>(),
        restoreGameSessionUseCase: gh<_i92.RestoreGameSessionUseCase>(),
        audioService: gh<_i941.AudioService>(),
        vibrationService: gh<_i708.VibrationService>(),
      ),
    );
    return this;
  }
}

class _$RegisterModule extends _i658.RegisterModule {}
