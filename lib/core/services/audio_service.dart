import 'package:injectable/injectable.dart';

import 'package:flutter/services.dart';

abstract class AudioService {
  Future<void> playSwitchSound();
}

@LazySingleton(as: AudioService)
class SystemAudioService implements AudioService {
  @override
  Future<void> playSwitchSound() async {
    await SystemSound.play(SystemSoundType.click);
  }
}
