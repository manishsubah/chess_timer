import 'dart:io';
import 'package:flutter/foundation.dart';

class AdHelper {
  /// Production Android App ID: ca-app-pub-3438849975914586~2859247950
  /// Production iOS App ID: ca-app-pub-3438849975914586~2879429252

  static String get interstitialAdUnitId {
    if (kDebugMode) {
      // Use Google Official Test Unit IDs in debug mode to prevent "Publisher data not found" / account flag
      if (Platform.isAndroid) {
        return 'ca-app-pub-3940256099942544/1033173712'; // Android Test Interstitial
      } else if (Platform.isIOS) {
        return 'ca-app-pub-3940256099942544/4411468910'; // iOS Test Interstitial
      }
    }

    // Production Real Ad Unit IDs
    if (Platform.isAndroid) {
      return 'ca-app-pub-3438849975914586/9560387678';
    } else if (Platform.isIOS) {
      return 'ca-app-pub-3438849975914586/6742652648';
    } else {
      throw UnsupportedError('Unsupported platform for AdMob');
    }
  }

  static String get bannerAdUnitId {
    if (Platform.isAndroid) {
      return 'ca-app-pub-3940256099942544/6300978111';
    } else if (Platform.isIOS) {
      return 'ca-app-pub-3940256099942544/2934735716';
    } else {
      throw UnsupportedError('Unsupported platform for AdMob');
    }
  }
}
