import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdService {
  static String get bannerAdUnitId {
    // Use test ad IDs in debug mode, real ad IDs in release mode
    if (kDebugMode) {
      return 'ca-app-pub-3940256099942544/6300978111'; // Test ad unit ID
    } else {
      return 'ca-app-pub-8877057556298305/1669541985'; // Your production ad unit ID
    }
  }

  static String get interstitialAdUnitId {
    // Use test ad IDs in debug mode, real ad IDs in release mode
    if (kDebugMode) {
      return 'ca-app-pub-3940256099942544/1033173712'; // Test ad unit ID
    } else {
      return 'ca-app-pub-8877057556298305/9282811267'; // Your production ad unit ID
    }
  }

  // Singleton instance for interstitial ad management
  static final AdService _instance = AdService._internal();
  factory AdService() => _instance;
  AdService._internal();

  InterstitialAd? _interstitialAd;
  bool _isInterstitialAdLoading = false;

  // Initialize AdMob
  static Future<void> initialize() async {
    try {
      final status = await MobileAds.instance.initialize();
      debugPrint('AdMob initialization status: $status');
      
      // Do a short test load to ensure SDK is working
      try {
        final testConfig = RequestConfiguration(
          testDeviceIds: ['kGADSimulatorID']
        );
        await MobileAds.instance.updateRequestConfiguration(testConfig);
      } catch (e) {
        // This is non-critical, just for testing
        debugPrint('Failed to set test configuration: $e');
      }
    } catch (e) {
      debugPrint('Error initializing AdMob: $e');
      // Re-throw to let parent handle it
      rethrow;
    }
  }

  // Create a banner ad
  static BannerAd createBannerAd({
    required Function(Ad) onAdLoaded,
    required Function(Ad, LoadAdError) onAdFailedToLoad,
    AdSize size = AdSize.banner,
  }) {
    return BannerAd(
      adUnitId: bannerAdUnitId,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: onAdLoaded,
        onAdFailedToLoad: onAdFailedToLoad,
      ),
    );
  }

  // Create a widget for displaying banner ad
  static Widget getBannerAdWidget(BannerAd? ad) {
    return ad == null
        ? SizedBox(height: 0) 
        : Container(
            alignment: Alignment.center,
            width: ad.size.width.toDouble(),
            height: ad.size.height.toDouble(),
            child: AdWidget(ad: ad),
          );
  }

  // Load interstitial ad
  Future<void> loadInterstitialAd() async {
    if (_interstitialAd != null || _isInterstitialAdLoading) {
      return;
    }

    _isInterstitialAdLoading = true;

    try {
      await InterstitialAd.load(
        adUnitId: interstitialAdUnitId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (InterstitialAd ad) {
            debugPrint('Interstitial ad loaded successfully');
            _interstitialAd = ad;
            _isInterstitialAdLoading = false;

            // Set listener for ad events
            _setInterstitialAdEventListener(ad);
          },
          onAdFailedToLoad: (LoadAdError error) {
            debugPrint('Interstitial ad failed to load: $error');
            _interstitialAd = null;
            _isInterstitialAdLoading = false;
          },
        ),
      ).timeout(const Duration(seconds: 10), onTimeout: () {
        debugPrint('Interstitial ad load timeout');
        _isInterstitialAdLoading = false;
        throw TimeoutException('Ad load timed out');
      });
    } catch (e) {
      debugPrint('Error loading interstitial ad: $e');
      _interstitialAd = null;
      _isInterstitialAdLoading = false;
    }
  }

  // Show interstitial ad if loaded
  Future<bool> showInterstitialAd() async {
    if (_interstitialAd == null) {
      debugPrint('Interstitial ad not loaded yet');
      loadInterstitialAd(); // Try to load for next time
      return false;
    }

    bool adShown = false;
    try {
      await _interstitialAd!.show();
      adShown = true;
      _interstitialAd = null; // Ad can only be shown once
    } catch (e) {
      debugPrint('Error showing interstitial ad: $e');
      _interstitialAd = null;
    }

    // Preload the next ad
    loadInterstitialAd();
    return adShown;
  }

  // Set event listeners for interstitial ad
  void _setInterstitialAdEventListener(InterstitialAd ad) {
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (InterstitialAd ad) {
        debugPrint('Interstitial ad showed full screen content');
      },
      onAdDismissedFullScreenContent: (InterstitialAd ad) {
        debugPrint('Interstitial ad dismissed');
        ad.dispose();
      },
      onAdFailedToShowFullScreenContent: (InterstitialAd ad, AdError error) {
        debugPrint('Interstitial ad failed to show: $error');
        ad.dispose();
        loadInterstitialAd(); // Try to load again
      },
      onAdImpression: (InterstitialAd ad) {
        debugPrint('Interstitial ad impression recorded');
      },
    );
  }

  // Dispose interstitial ad
  void disposeInterstitialAd() {
    _interstitialAd?.dispose();
    _interstitialAd = null;
  }
} 