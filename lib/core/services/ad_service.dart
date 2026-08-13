import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:injectable/injectable.dart';

import 'package:chess_timer/core/services/ad_helper.dart';

abstract class AdService {
  void loadInterstitialAd();
  void showInterstitialAd({VoidCallback? onAdDismissed});
}

@LazySingleton(as: AdService)
class AdServiceImpl implements AdService {
  InterstitialAd? _interstitialAd;
  bool _isAdLoading = false;

  @override
  void loadInterstitialAd() {
    if (kIsWeb || _interstitialAd != null || _isAdLoading) return;

    try {
      _isAdLoading = true;
      InterstitialAd.load(
        adUnitId: AdHelper.interstitialAdUnitId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) {
            _interstitialAd = ad;
            _isAdLoading = false;
            _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
              onAdDismissedFullScreenContent: (ad) {
                ad.dispose();
                _interstitialAd = null;
                loadInterstitialAd(); // Preload next ad
              },
              onAdFailedToShowFullScreenContent: (ad, error) {
                ad.dispose();
                _interstitialAd = null;
                loadInterstitialAd();
              },
            );
          },
          onAdFailedToLoad: (error) {
            _isAdLoading = false;
            _interstitialAd = null;
            debugPrint('InterstitialAd failed to load: $error');
          },
        ),
      );
    } catch (e) {
      _isAdLoading = false;
      _interstitialAd = null;
      debugPrint('AdMob not supported or initialized in current environment: $e');
    }
  }

  @override
  void showInterstitialAd({VoidCallback? onAdDismissed}) {
    if (_interstitialAd != null) {
      _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          _interstitialAd = null;
          onAdDismissed?.call();
          loadInterstitialAd(); // Preload next ad
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          ad.dispose();
          _interstitialAd = null;
          onAdDismissed?.call();
          loadInterstitialAd();
        },
      );
      _interstitialAd!.show();
    } else {
      onAdDismissed?.call();
      loadInterstitialAd();
    }
  }
}
