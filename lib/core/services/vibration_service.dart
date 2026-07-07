import 'package:injectable/injectable.dart';

import 'package:flutter/services.dart';

abstract class VibrationService {
  Future<void> vibrateOnSwitch();
  Future<void> vibrateOnTimeout();
}

@LazySingleton(as: VibrationService)
class HapticVibrationService implements VibrationService {
  @override
  Future<void> vibrateOnSwitch() async {
    await HapticFeedback.mediumImpact();
  }

  @override
  Future<void> vibrateOnTimeout() async {
    await HapticFeedback.heavyImpact();
  }
}
