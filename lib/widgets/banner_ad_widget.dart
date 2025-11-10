import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:calorieslens/services/ad_service.dart';

class BannerAdWidget extends StatefulWidget {
  final AdSize size;
  final double padding;
  
  const BannerAdWidget({
    super.key,
    this.size = AdSize.banner,
    this.padding = 8.0,
  });

  @override
  State<BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends State<BannerAdWidget> {
  BannerAd? _bannerAd;
  bool _isAdLoaded = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _loadBannerAd();
  }

  void _loadBannerAd() {
    try {
      _bannerAd = AdService.createBannerAd(
        onAdLoaded: (Ad ad) {
          if (mounted) {
            setState(() {
              _isAdLoaded = true;
            });
          }
        },
        onAdFailedToLoad: (Ad ad, LoadAdError error) {
          ad.dispose();
          debugPrint('Ad failed to load: $error');
          if (mounted) {
            setState(() {
              _hasError = true;
            });
          }
        },
        size: widget.size,
      );
      _bannerAd?.load();
    } catch (e) {
      debugPrint('Error creating banner ad: $e');
      if (mounted) {
        setState(() {
          _hasError = true;
        });
      }
    }
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // If there was an error or ad failed to load, return an empty container
    if (_hasError || !_isAdLoaded) {
      return SizedBox(
        height: 0,
      );
    }
    
    return Padding(
      padding: EdgeInsets.symmetric(vertical: widget.padding),
      child: Center(
        child: AdService.getBannerAdWidget(_bannerAd),
      ),
    );
  }
} 