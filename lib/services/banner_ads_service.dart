import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:flutter/foundation.dart';

class BannerAdsService {
  static final BannerAdsService _instance = BannerAdsService._internal();
  factory BannerAdsService() => _instance;
  BannerAdsService._internal();

  // Ad Unit IDs
  // Test Banner Ad Unit ID (for development - works without Play Store)
  static const String _testBannerAdUnitId = 'ca-app-pub-3940256099942544/6300978111';
  // Production Banner Ad Unit ID (works after app is published on Play Store)
  static const String _bannerAdUnitId = 'ca-app-pub-2705714517089007/1428804767';

  BannerAd? _topBannerAd;
  BannerAd? _bottomBannerAd;
  bool _isTopBannerReady = false;
  bool _isBottomBannerReady = false;

  // Use test ads in debug mode, production ads in release mode
  // Production ads only work after app is published on Play Store
  String get _adUnitId => kDebugMode ? _testBannerAdUnitId : _bannerAdUnitId;

  /// Load top banner ad
  void loadTopBannerAd({
    required Function(BannerAd) onAdLoaded,
    Function(LoadAdError)? onAdFailedToLoad,
  }) {
    if (_topBannerAd != null) {
      _topBannerAd!.dispose();
    }

    _topBannerAd = BannerAd(
      adUnitId: _adUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          _isTopBannerReady = true;
          onAdLoaded(ad as BannerAd);
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('Top banner ad failed to load: $error');
          _isTopBannerReady = false;
          ad.dispose();
          _topBannerAd = null;
          onAdFailedToLoad?.call(error);
          // Retry after delay
          Future.delayed(const Duration(seconds: 5), () {
            if (!_isTopBannerReady) {
              loadTopBannerAd(
                onAdLoaded: onAdLoaded,
                onAdFailedToLoad: onAdFailedToLoad,
              );
            }
          });
        },
        onAdOpened: (ad) {
          debugPrint('Top banner ad opened');
        },
        onAdClosed: (ad) {
          debugPrint('Top banner ad closed');
        },
      ),
    );

    _topBannerAd!.load();
  }

  /// Load bottom banner ad
  void loadBottomBannerAd({
    required Function(BannerAd) onAdLoaded,
    Function(LoadAdError)? onAdFailedToLoad,
  }) {
    if (_bottomBannerAd != null) {
      _bottomBannerAd!.dispose();
    }

    _bottomBannerAd = BannerAd(
      adUnitId: _adUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          _isBottomBannerReady = true;
          onAdLoaded(ad as BannerAd);
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('Bottom banner ad failed to load: $error');
          _isBottomBannerReady = false;
          ad.dispose();
          _bottomBannerAd = null;
          onAdFailedToLoad?.call(error);
          // Retry after delay
          Future.delayed(const Duration(seconds: 5), () {
            if (!_isBottomBannerReady) {
              loadBottomBannerAd(
                onAdLoaded: onAdLoaded,
                onAdFailedToLoad: onAdFailedToLoad,
              );
            }
          });
        },
        onAdOpened: (ad) {
          debugPrint('Bottom banner ad opened');
        },
        onAdClosed: (ad) {
          debugPrint('Bottom banner ad closed');
        },
      ),
    );

    _bottomBannerAd!.load();
  }

  bool get isTopBannerReady => _isTopBannerReady;
  bool get isBottomBannerReady => _isBottomBannerReady;

  void dispose() {
    _topBannerAd?.dispose();
    _bottomBannerAd?.dispose();
    _topBannerAd = null;
    _bottomBannerAd = null;
    _isTopBannerReady = false;
    _isBottomBannerReady = false;
  }
}

