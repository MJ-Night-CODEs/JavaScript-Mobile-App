import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../../core/platform_env.dart';
import '../domain/monetization_config.dart';

/// AdMob and Google's consent (UMP) SDK, behind an interface for tests.
abstract interface class AdsGateway {
  /// Asks for consent where the law requires it (EEA, UK, Switzerland) and
  /// returns whether ads may be requested.
  Future<bool> gatherConsent();

  /// Whether the last [gatherConsent] could not reach Google (offline), as
  /// opposed to the learner's own choice. Only then is it worth retrying.
  bool get consentRequestFailed;
  Future<bool> canRequestAds();
  Future<bool> privacyOptionsRequired();
  Future<void> showPrivacyOptions();
  Future<void> initialize();
  void preloadInterstitial();

  /// Shows a preloaded full-screen ad; false if none is ready.
  bool showInterstitial();
  void disposeInterstitial();
}

final adsGatewayProvider = Provider<AdsGateway>(
  (ref) => isFlutterTest ? const NoAdsGateway() : AdMobGateway(),
);

class AdMobGateway implements AdsGateway {
  InterstitialAd? _interstitial;
  bool _loadingInterstitial = false;

  @override
  bool consentRequestFailed = false;

  @override
  Future<bool> gatherConsent() async {
    final done = Completer<void>();
    var failed = true;
    void finish([Object? _]) {
      if (!done.isCompleted) done.complete();
    }

    try {
      ConsentInformation.instance.requestConsentInfoUpdate(
        ConsentRequestParameters(),
        () {
          failed = false;
          ConsentForm.loadAndShowConsentFormIfRequired(finish);
        },
        finish,
      );
      await done.future.timeout(const Duration(seconds: 30), onTimeout: () {});
    } catch (_) {
      // Fall through: use whatever consent was stored earlier.
    }
    consentRequestFailed = failed;
    return canRequestAds();
  }

  @override
  Future<bool> canRequestAds() async {
    try {
      return await ConsentInformation.instance.canRequestAds();
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> privacyOptionsRequired() async {
    try {
      return await ConsentInformation.instance
              .getPrivacyOptionsRequirementStatus() ==
          PrivacyOptionsRequirementStatus.required;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> showPrivacyOptions() async {
    try {
      final done = Completer<void>();
      await ConsentForm.showPrivacyOptionsForm((_) {
        if (!done.isCompleted) done.complete();
      });
      await done.future;
    } catch (_) {}
  }

  @override
  Future<void> initialize() async {
    try {
      // Learners are students: keep ad content suitable for teenagers.
      await MobileAds.instance.updateRequestConfiguration(
        RequestConfiguration(maxAdContentRating: MaxAdContentRating.t),
      );
      await MobileAds.instance.initialize();
    } catch (_) {}
  }

  @override
  void preloadInterstitial() {
    if (_interstitial != null || _loadingInterstitial) return;
    _loadingInterstitial = true;
    InterstitialAd.load(
      adUnitId: MonetizationConfig.interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _loadingInterstitial = false;
          _interstitial = ad;
        },
        onAdFailedToLoad: (_) => _loadingInterstitial = false,
      ),
    );
  }

  @override
  bool showInterstitial() {
    final ad = _interstitial;
    if (ad == null) {
      preloadInterstitial();
      return false;
    }
    _interstitial = null;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        preloadInterstitial();
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        preloadInterstitial();
      },
    );
    ad.show();
    return true;
  }

  @override
  void disposeInterstitial() {
    _interstitial?.dispose();
    _interstitial = null;
  }
}

/// No ads at all (tests).
class NoAdsGateway implements AdsGateway {
  const NoAdsGateway();

  @override
  bool get consentRequestFailed => false;
  @override
  Future<bool> gatherConsent() async => false;
  @override
  Future<bool> canRequestAds() async => false;
  @override
  Future<bool> privacyOptionsRequired() async => false;
  @override
  Future<void> showPrivacyOptions() async {}
  @override
  Future<void> initialize() async {}
  @override
  void preloadInterstitial() {}
  @override
  bool showInterstitial() => false;
  @override
  void disposeInterstitial() {}
}
