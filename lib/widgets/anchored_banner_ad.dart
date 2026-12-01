import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../services/ad_service.dart';

/// Collapsible Anchored Adaptive Banner Ad Widget.
///
/// Pacing & Safety Rules:
/// - Renders only at the bottom of GameScreen inside a SafeArea.
/// - Sits with defensive padding below the WordGrid so players do not accidentally
///   tap the banner while selecting words on the grid.
/// - Gracefully collapses into `SizedBox.shrink()` when offline, no-fill, or failing to load.
/// - Never renders on SplashScreen, HomeScreen, or inside Dialogs.
class AnchoredBannerAdWidget extends StatefulWidget {
  const AnchoredBannerAdWidget({super.key});

  @override
  State<AnchoredBannerAdWidget> createState() => _AnchoredBannerAdWidgetState();
}

class _AnchoredBannerAdWidgetState extends State<AnchoredBannerAdWidget> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;
  bool _isAdLoading = false;
  Orientation? _currentOrientation;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final orientation = MediaQuery.of(context).orientation;
    if (_currentOrientation != orientation) {
      _currentOrientation = orientation;
      _loadAnchoredAdaptiveBanner();
    }
  }

  Future<void> _loadAnchoredAdaptiveBanner() async {
    if (!mounted || _isAdLoading) return;
    _isAdLoading = true;

    final width = MediaQuery.of(context).size.width.truncate();

    // Dispose any existing banner before loading a new one
    await _bannerAd?.dispose();
    _bannerAd = null;
    if (mounted) {
      setState(() => _isLoaded = false);
    }

    try {
      final AdSize? adaptiveSize =
          await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(width);

      if (adaptiveSize == null) {
        debugPrint('[AnchoredBannerAd] Unable to resolve anchored banner size.');
        _isAdLoading = false;
        return;
      }

      final ad = BannerAd(
        adUnitId: AdService.testBannerId,
        size: adaptiveSize,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (loadedAd) {
            debugPrint('[AnchoredBannerAd] Anchored banner loaded: ${loadedAd.responseInfo}');
            if (mounted) {
              setState(() {
                _bannerAd = loadedAd as BannerAd;
                _isLoaded = true;
                _isAdLoading = false;
              });
            }
          },
          onAdFailedToLoad: (failedAd, error) {
            debugPrint('[AnchoredBannerAd] Banner failed to load: ${error.message}');
            failedAd.dispose();
            if (mounted) {
              setState(() {
                _bannerAd = null;
                _isLoaded = false;
                _isAdLoading = false;
              });
            }
          },
        ),
      );

      await ad.load();
    } catch (e) {
      debugPrint('[AnchoredBannerAd] Error loading banner ad: $e');
      _isAdLoading = false;
      if (mounted) {
        setState(() {
          _bannerAd = null;
          _isLoaded = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    _bannerAd = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Gracefully collapse when offline or the ad has definitively failed to
    // load. While it's still loading, reserve the standard banner height so
    // the word bank/grid above doesn't jump once the ad pops in.
    if (!_isLoaded || _bannerAd == null) {
      return _isAdLoading
          ? const SafeArea(top: false, left: false, right: false, child: SizedBox(height: 50))
          : const SizedBox.shrink();
    }

    return SafeArea(
      top: false,
      left: false,
      right: false,
      child: Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 4),
        child: Container(
          alignment: Alignment.center,
          width: _bannerAd!.size.width.toDouble(),
          height: _bannerAd!.size.height.toDouble(),
          decoration: BoxDecoration(
            color: Colors.transparent,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 4,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: AdWidget(ad: _bannerAd!),
        ),
      ),
    );
  }
}
