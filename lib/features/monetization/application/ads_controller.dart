import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../engagement/application/engagement_controller.dart';
import '../data/ads_gateway.dart';
import '../domain/monetization_config.dart';
import 'premium_controller.dart';

@immutable
class AdsState {
  const AdsState({this.ready = false, this.privacyOptionsRequired = false});

  /// Ads may be shown: consent allows it, the SDK is ready and the learner
  /// has not bought "Remove ads".
  final bool ready;

  /// The learner must be able to change their ad consent (EEA/UK users).
  final bool privacyOptionsRequired;
}

/// How long to wait before retrying a consent check that failed offline.
final adsRetryDelayProvider = Provider<Duration>(
  (ref) => MonetizationConfig.consentRetryDelay,
);

final adsProvider = NotifierProvider<AdsController, AdsState>(
  AdsController.new,
);

class AdsController extends Notifier<AdsState> {
  bool _started = false;
  int _consentRetries = 0;
  Timer? _retry;
  int _quizzesSinceAd = 0;
  DateTime? _lastInterstitial;

  @override
  AdsState build() {
    ref.onDispose(() => _retry?.cancel());
    ref.listen(premiumProvider.select((s) => s.isPremium), (_, isPremium) {
      if (isPremium) {
        ref.read(adsGatewayProvider).disposeInterstitial();
        state = AdsState(privacyOptionsRequired: state.privacyOptionsRequired);
      }
    });
    return const AdsState();
  }

  AdsGateway get _gateway => ref.read(adsGatewayProvider);
  bool get _isPremium => ref.read(premiumProvider).isPremium;

  /// Collects consent and starts the ads SDK. Call once the premium status is
  /// known, so paying learners never load the SDK's ads at all.
  Future<void> start() async {
    if (_started || _isPremium) return;
    _started = true;
    final allowed = await _gateway.gatherConsent();
    final privacy = await _gateway.privacyOptionsRequired();
    if (!allowed || _isPremium) {
      state = AdsState(privacyOptionsRequired: privacy);
      // Offline at launch: try again later instead of giving up for the
      // whole session. A learner's own choice is never asked again.
      if (!allowed &&
          !_isPremium &&
          _gateway.consentRequestFailed &&
          _consentRetries < MonetizationConfig.consentRetries) {
        _consentRetries++;
        _started = false;
        _retry?.cancel();
        _retry = Timer(ref.read(adsRetryDelayProvider), start);
      }
      return;
    }
    await _gateway.initialize();
    state = AdsState(ready: !_isPremium, privacyOptionsRequired: privacy);
    if (state.ready) _gateway.preloadInterstitial();
  }

  /// Lets the learner review or withdraw ad consent.
  Future<void> showPrivacyOptions() async {
    await _gateway.showPrivacyOptions();
    final allowed = await _gateway.canRequestAds();
    if (!allowed) {
      _gateway.disposeInterstitial();
      state = AdsState(privacyOptionsRequired: state.privacyOptionsRequired);
    } else if (!state.ready && !_isPremium) {
      await _gateway.initialize();
      state = AdsState(
        ready: true,
        privacyOptionsRequired: state.privacyOptionsRequired,
      );
    }
  }

  /// A natural break: may show a full-screen ad, frequency-capped.
  void onQuizFinished() {
    if (!state.ready) return;
    _quizzesSinceAd++;
    final now = ref.read(clockProvider)();
    if (!shouldShowInterstitial(
      quizzesSinceLastAd: _quizzesSinceAd,
      lastShown: _lastInterstitial,
      now: now,
    )) {
      return;
    }
    if (_gateway.showInterstitial()) {
      _quizzesSinceAd = 0;
      _lastInterstitial = now;
    }
  }
}
