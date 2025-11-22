import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:flutter/foundation.dart';

class AdsService {
  static final AdsService _instance = AdsService._internal();
  factory AdsService() => _instance;
  AdsService._internal();

  RewardedAd? _rewardedAd;
  bool _isRewardedAdReady = false;

  // Ad Unit IDs
  // Test ID works in development (even without Play Store listing)
  static const String _testRewardedAdUnitId = 'ca-app-pub-3940256099942544/5224354917';
  // Production ID - only works after app is published on Play Store
  static const String _rewardedAdUnitId = 'ca-app-pub-2705714517089007/4151897374';

  Future<InitializationStatus> initialize() async {
    return await MobileAds.instance.initialize();
  }

  void loadRewardedAd() {
    // Use test ads in debug mode, production ads in release mode
    // Note: Production ads only work after app is published on Play Store
    final adUnitId = kDebugMode ? _testRewardedAdUnitId : _rewardedAdUnitId;
    
    RewardedAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (RewardedAd ad) {
          _rewardedAd = ad;
          _isRewardedAdReady = true;
          _setFullScreenContentCallback(ad);
        },
        onAdFailedToLoad: (LoadAdError error) {
          debugPrint('Rewarded ad failed to load: $error');
          debugPrint('Error code: ${error.code}, message: ${error.message}');
          _isRewardedAdReady = false;
          // Retry loading after a delay
          Future.delayed(const Duration(seconds: 5), () {
            if (!_isRewardedAdReady) {
              loadRewardedAd();
            }
          });
        },
      ),
    );
  }

  void _setFullScreenContentCallback(RewardedAd ad) {
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (RewardedAd ad) {
        ad.dispose();
        _rewardedAd = null;
        _isRewardedAdReady = false;
        // Load a new ad after the previous one is dismissed
        loadRewardedAd();
      },
      onAdFailedToShowFullScreenContent: (RewardedAd ad, AdError error) {
        debugPrint('Rewarded ad failed to show: $error');
        ad.dispose();
        _rewardedAd = null;
        _isRewardedAdReady = false;
        loadRewardedAd();
      },
    );
  }

  Future<bool> showRewardedAd({
    required Function() onRewarded,
    Function(String?)? onError,
  }) async {
    if (!_isRewardedAdReady || _rewardedAd == null) {
      // Try to load ad first
      loadRewardedAd();
      // Wait a bit for ad to load
      await Future.delayed(const Duration(seconds: 2));
      
      if (!_isRewardedAdReady || _rewardedAd == null) {
        onError?.call('Ad is not ready. Please try again in a moment.');
        return false;
      }
    }

    try {
      _rewardedAd!.show(
        onUserEarnedReward: (AdWithoutView ad, RewardItem reward) {
          debugPrint('User earned reward: ${reward.amount} ${reward.type}');
          onRewarded();
        },
      );
      return true;
    } catch (e) {
      debugPrint('Error showing ad: $e');
      onError?.call('Failed to show ad: $e');
      return false;
    }
  }

  bool get isRewardedAdReady => _isRewardedAdReady;

  void dispose() {
    _rewardedAd?.dispose();
    _rewardedAd = null;
    _isRewardedAdReady = false;
  }
}

