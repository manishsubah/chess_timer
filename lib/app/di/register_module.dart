import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:chess_timer/core/cache/local_storage.dart';

@module
abstract class RegisterModule {
  @preResolve
  Future<SharedPreferences> get sharedPreferences =>
      SharedPreferences.getInstance();

  @lazySingleton
  LocalStorage localStorage(SharedPreferences sharedPreferences) {
    return LocalStorage(sharedPreferences);
  }
}
