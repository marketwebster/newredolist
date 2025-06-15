import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'consent_service.dart';

class AdService {
  static final AdService _instance = AdService._internal();
  factory AdService() => _instance;
  AdService._internal();

  InterstitialAd? _interstitialAd;
  DateTime? _lastInterstitialShown;
  static const String _lastInterstitialKey = 'last_interstitial_shown';
  static const String _appOpenCountKey = 'app_open_count';
  bool _isInitialized = false;
  bool _isInterstitialLoading = false;

  // Production ad unit IDs
  static const String _bannerAdUnitId = 'ca-app-pub-6416287934136863/2091431935';
  static const String _interstitialAdUnitId = 'ca-app-pub-6416287934136863/4194016945';
  
  // Getter for banner ad unit ID
  String get bannerAdUnitId => _bannerAdUnitId;

  final ConsentService _consentService = ConsentService();

  // Initialize ads in the background
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      // Initialize consent service first
      await _consentService.initialize();
      
      // Only initialize ads if we have consent
      if (await _consentService.canShowAds()) {
        await MobileAds.instance.initialize();
        await _loadLastInterstitialShown();
        await _incrementAppOpenCount();
        _loadInterstitialAd().catchError((_) {
          // Error loading interstitial ad during initialization
        });
        _isInitialized = true;
      }
    } catch (e) {
      print('Error initializing ads: $e');
      // Continue without ads if initialization fails
    }
  }

  Future<void> _loadLastInterstitialShown() async {
    final prefs = await SharedPreferences.getInstance();
    final timestamp = prefs.getInt(_lastInterstitialKey);
    if (timestamp != null) {
      _lastInterstitialShown = DateTime.fromMillisecondsSinceEpoch(timestamp);
    }
  }

  Future<void> _saveLastInterstitialShown() async {
    final prefs = await SharedPreferences.getInstance();
    _lastInterstitialShown = DateTime.now();
    await prefs.setInt(_lastInterstitialKey, _lastInterstitialShown!.millisecondsSinceEpoch);
  }

  Future<int> _getAppOpenCount() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_appOpenCountKey) ?? 0;
  }

  Future<void> _incrementAppOpenCount() async {
    final prefs = await SharedPreferences.getInstance();
    final currentCount = await _getAppOpenCount();
    await prefs.setInt(_appOpenCountKey, currentCount + 1);
  }

  Future<void> _loadInterstitialAd() async {
    if (_isInterstitialLoading) return;
    
    _isInterstitialLoading = true;
    
    try {
      await InterstitialAd.load(
        adUnitId: _interstitialAdUnitId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) {
            _interstitialAd = ad;
            _isInterstitialLoading = false;
            
            // Set up full screen content callbacks
            _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
              onAdDismissedFullScreenContent: (ad) {
                _interstitialAd?.dispose();
                _interstitialAd = null;
                // Pre-load the next ad
                _loadInterstitialAd().catchError((error) {
                });
              },
              onAdFailedToShowFullScreenContent: (ad, error) {
                ad.dispose();
                _interstitialAd = null;
                _loadInterstitialAd().catchError((error) {
                });
              },
            );
          },
          onAdFailedToLoad: (error) {
            _interstitialAd = null;
            _isInterstitialLoading = false;
            // Retry after a delay
            Future.delayed(const Duration(seconds: 30), () {
              _loadInterstitialAd().catchError((error) {
                // Error in delayed retry of _loadInterstitialAd
              });
            });
          },
        ),
      );
    } catch (e) {
      // Error loading interstitial ad
      _interstitialAd = null;
      _isInterstitialLoading = false;
      // Retry after a delay
      Future.delayed(const Duration(seconds: 30), () {
        _loadInterstitialAd().catchError((error) {
        });
      });
    }
  }

  Future<void> showInterstitialAd() async {
    if (!_isInitialized) {
      await initialize();
    }
    
    // Check if we can show ads based on consent
    if (!(await _consentService.canShowAds())) {
      return;
    }

    final appOpenCount = await _getAppOpenCount();
    
    if (appOpenCount <= 3) {
      return; // Don't show ads for first three opens
    }

    final now = DateTime.now();
    if (_lastInterstitialShown != null) {
      final difference = now.difference(_lastInterstitialShown!);
      
      if (difference.inHours < 24) {
        return; // Only show once per day
      }
    }

    if (_interstitialAd == null) {
      await _loadInterstitialAd();
      return;
    }

    try {
      _interstitialAd!.show();
      _lastInterstitialShown = now;
      await _saveLastInterstitialShown();
    } catch (e) {
      print('Error showing ad: $e');
    }
  }
  
  // Call this method when the app is opened
  void onAppOpened() {
    // Show ad after 6 seconds
    Future.delayed(const Duration(seconds: 6), () { // Changed from 5 to 6 seconds
      showInterstitialAd().catchError((error) {
        // Error showing interstitial ad
        print('Error showing interstitial ad on app open: $error');
      });
    });
  }

  Future<BannerAd?> createBannerAd(BannerAdListener? listener) async {
    if (!_isInitialized) {
      await initialize();
    }
    
    // Check if we can show ads based on consent
    if (!(await _consentService.canShowAds())) {
      return null;
    }
    
    try {
      // Creating banner ad
      final bannerAd = BannerAd(
        adUnitId: _bannerAdUnitId,
        size: AdSize.banner,
        request: const AdRequest(),
        listener: listener ?? BannerAdListener(
          onAdLoaded: (ad) {
            // Banner ad loaded
          },
          onAdFailedToLoad: (ad, error) {
            // Banner ad failed to load
            ad.dispose();
          },
          onAdOpened: (ad) {},
          onAdClosed: (ad) {},
        ),
      );
      
      bannerAd.load();
      return bannerAd;
    } catch (e) {
      // Error creating banner ad
      return null;
    }
  }
}