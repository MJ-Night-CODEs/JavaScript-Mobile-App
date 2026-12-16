import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart'
    show PurchaseVerificationData;
import 'package:js_first_principles_dom_lab/features/engagement/application/engagement_controller.dart';
import 'package:js_first_principles_dom_lab/features/monetization/application/ads_controller.dart';
import 'package:js_first_principles_dom_lab/features/monetization/application/premium_controller.dart';
import 'package:js_first_principles_dom_lab/features/monetization/data/ads_gateway.dart';
import 'package:js_first_principles_dom_lab/features/monetization/data/billing_gateway.dart';
import 'package:js_first_principles_dom_lab/features/monetization/domain/monetization_config.dart';

class _FakeBilling implements BillingGateway {
  final controller = StreamController<List<PurchaseDetails>>.broadcast();
  final completed = <String>[];
  int restores = 0;
  int buys = 0;
  bool available = true;
  bool? owns;
  int ownershipChecks = 0;

  @override
  Stream<List<PurchaseDetails>> get purchases => controller.stream;
  @override
  Future<bool> isAvailable() async => available;
  @override
  Future<ProductDetails?> queryProduct(String id) async => ProductDetails(
    id: id,
    title: 'Remove ads',
    description: 'No more ads',
    price: r'$2.99',
    rawPrice: 2.99,
    currencyCode: 'USD',
  );
  @override
  Future<bool> buy(ProductDetails product) async {
    buys++;
    return true;
  }

  @override
  Future<void> restore() async => restores++;
  @override
  Future<bool?> ownsProduct(String productId) async {
    ownershipChecks++;
    return owns;
  }

  @override
  Future<void> complete(PurchaseDetails purchase) async =>
      completed.add(purchase.productID);

  void emit(String productId, PurchaseStatus status) {
    controller.add([
      PurchaseDetails(
        productID: productId,
        verificationData: PurchaseVerificationData(
          localVerificationData: '',
          serverVerificationData: '',
          source: 'test',
        ),
        transactionDate: null,
        status: status,
      )..pendingCompletePurchase = true,
    ]);
  }
}

class _FakeAds implements AdsGateway {
  _FakeAds({this.consent = true, this.offlineChecks = 0});

  bool consent;

  /// The first [offlineChecks] consent checks fail as if offline.
  int offlineChecks;
  int consentChecks = 0;
  @override
  bool consentRequestFailed = false;
  int initialized = 0;
  int shown = 0;
  int disposed = 0;

  @override
  Future<bool> gatherConsent() async {
    consentChecks++;
    consentRequestFailed = consentChecks <= offlineChecks;
    return consent && !consentRequestFailed;
  }

  @override
  Future<bool> canRequestAds() async => consent;
  @override
  Future<bool> privacyOptionsRequired() async => true;
  @override
  Future<void> showPrivacyOptions() async {}
  @override
  Future<void> initialize() async => initialized++;
  @override
  void preloadInterstitial() {}
  @override
  bool showInterstitial() {
    shown++;
    return true;
  }

  @override
  void disposeInterstitial() => disposed++;
}

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  test('interstitials need two quizzes and four minutes between them', () {
    final now = DateTime(2026, 1, 1, 12);
    expect(
      shouldShowInterstitial(quizzesSinceLastAd: 1, lastShown: null, now: now),
      isFalse,
    );
    expect(
      shouldShowInterstitial(quizzesSinceLastAd: 2, lastShown: null, now: now),
      isTrue,
    );
    expect(
      shouldShowInterstitial(
        quizzesSinceLastAd: 5,
        lastShown: now.subtract(const Duration(minutes: 3)),
        now: now,
      ),
      isFalse,
    );
    expect(
      shouldShowInterstitial(
        quizzesSinceLastAd: 2,
        lastShown: now.subtract(MonetizationConfig.interstitialMinGap),
        now: now,
      ),
      isTrue,
    );
  });

  group('Premium', () {
    late _FakeBilling billing;
    late MemoryPremiumFlagStore flag;
    late _FakeAds ads;
    late ProviderContainer container;

    setUp(() {
      billing = _FakeBilling();
      flag = MemoryPremiumFlagStore();
      ads = _FakeAds();
      container = ProviderContainer(
        overrides: [
          billingGatewayProvider.overrideWithValue(billing),
          premiumFlagStoreProvider.overrideWithValue(flag),
          adsGatewayProvider.overrideWithValue(ads),
        ],
      );
    });
    tearDown(() => container.dispose());

    test('loads the price and restores a previous purchase', () async {
      final premium = container.read(premiumProvider.notifier);
      await premium.initialize();
      final state = container.read(premiumProvider);
      expect(state.loaded, isTrue);
      expect(state.storeAvailable, isTrue);
      expect(state.price, r'$2.99');
      expect(state.isPremium, isFalse);
      expect(billing.restores, 1);

      billing.emit(
        MonetizationConfig.removeAdsProductId,
        PurchaseStatus.restored,
      );
      await _settle();
      expect(container.read(premiumProvider).isPremium, isTrue);
      expect(flag.unlocked, isTrue);
      expect(billing.completed, [MonetizationConfig.removeAdsProductId]);
    });

    test('a purchase removes ads that were already running', () async {
      await container.read(premiumProvider.notifier).initialize();
      await container.read(adsProvider.notifier).start();
      expect(container.read(adsProvider).ready, isTrue);
      expect(container.read(adsProvider).privacyOptionsRequired, isTrue);

      await container.read(premiumProvider.notifier).buy();
      expect(billing.buys, 1);
      expect(container.read(premiumProvider).busy, isTrue);
      billing.emit(
        MonetizationConfig.removeAdsProductId,
        PurchaseStatus.purchased,
      );
      await _settle();

      expect(container.read(premiumProvider).isPremium, isTrue);
      expect(container.read(premiumProvider).busy, isFalse);
      expect(container.read(adsProvider).ready, isFalse);
      expect(ads.disposed, greaterThan(0));
    });

    test('errors and other products do not unlock Pro', () async {
      await container.read(premiumProvider.notifier).initialize();
      billing.emit('some_other_product', PurchaseStatus.purchased);
      billing.emit(MonetizationConfig.removeAdsProductId, PurchaseStatus.error);
      await _settle();
      final state = container.read(premiumProvider);
      expect(state.isPremium, isFalse);
      expect(state.message, contains('did not go through'));
      expect(flag.unlocked, isFalse);
    });

    test('a refunded purchase is revoked when Google Play says so', () async {
      flag.unlocked = true;
      billing.owns = false;
      await container.read(premiumProvider.notifier).initialize();
      final state = container.read(premiumProvider);
      expect(billing.ownershipChecks, 1);
      expect(state.isPremium, isFalse);
      expect(state.message, contains('no longer lists'));
      expect(flag.unlocked, isFalse);
    });

    test('Pro is kept when Play confirms it or cannot be asked', () async {
      for (final answer in [true, null]) {
        flag.unlocked = true;
        billing.owns = answer;
        final fresh = ProviderContainer(
          overrides: [
            billingGatewayProvider.overrideWithValue(billing),
            premiumFlagStoreProvider.overrideWithValue(flag),
            adsGatewayProvider.overrideWithValue(ads),
          ],
        );
        addTearDown(fresh.dispose);
        await fresh.read(premiumProvider.notifier).initialize();
        expect(
          fresh.read(premiumProvider).isPremium,
          isTrue,
          reason: '$answer',
        );
        expect(flag.unlocked, isTrue, reason: '$answer');
      }
      expect(billing.restores, 0);
    });

    test(
      'Pro learners never start ads, even before the store answers',
      () async {
        flag.unlocked = true;
        billing.available = false;
        await container.read(premiumProvider.notifier).initialize();
        await container.read(adsProvider.notifier).start();
        expect(container.read(premiumProvider).isPremium, isTrue);
        expect(ads.initialized, 0);
        expect(container.read(adsProvider).ready, isFalse);
      },
    );
  });

  test('ads stay off without consent, and quiz ads are capped', () async {
    final noConsent = ProviderContainer(
      overrides: [
        billingGatewayProvider.overrideWithValue(UnavailableBillingGateway()),
        premiumFlagStoreProvider.overrideWithValue(MemoryPremiumFlagStore()),
        adsGatewayProvider.overrideWithValue(_FakeAds(consent: false)),
      ],
    );
    addTearDown(noConsent.dispose);
    await noConsent.read(adsProvider.notifier).start();
    expect(noConsent.read(adsProvider).ready, isFalse);

    var now = DateTime(2026, 1, 1, 12);
    final ads = _FakeAds();
    final container = ProviderContainer(
      overrides: [
        billingGatewayProvider.overrideWithValue(UnavailableBillingGateway()),
        premiumFlagStoreProvider.overrideWithValue(MemoryPremiumFlagStore()),
        adsGatewayProvider.overrideWithValue(ads),
        clockProvider.overrideWithValue(() => now),
      ],
    );
    addTearDown(container.dispose);
    await container.read(adsProvider.notifier).start();
    final controller = container.read(adsProvider.notifier);
    controller.onQuizFinished(); // 1st quiz: no ad
    expect(ads.shown, 0);
    controller.onQuizFinished(); // 2nd quiz: ad
    expect(ads.shown, 1);
    now = now.add(const Duration(minutes: 1));
    controller.onQuizFinished();
    controller.onQuizFinished(); // 2 more quizzes, but only a minute later
    expect(ads.shown, 1);
    now = now.add(const Duration(minutes: 5));
    controller.onQuizFinished();
    expect(ads.shown, 2);
  });

  test('ads retry the consent check when offline, but not a refusal', () async {
    final offline = _FakeAds(offlineChecks: 1);
    final container = ProviderContainer(
      overrides: [
        billingGatewayProvider.overrideWithValue(UnavailableBillingGateway()),
        premiumFlagStoreProvider.overrideWithValue(MemoryPremiumFlagStore()),
        adsGatewayProvider.overrideWithValue(offline),
        adsRetryDelayProvider.overrideWithValue(
          const Duration(milliseconds: 10),
        ),
      ],
    );
    addTearDown(container.dispose);
    await container.read(adsProvider.notifier).start();
    expect(container.read(adsProvider).ready, isFalse);
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(offline.consentChecks, 2);
    expect(container.read(adsProvider).ready, isTrue);

    final refused = _FakeAds(consent: false);
    final other = ProviderContainer(
      overrides: [
        billingGatewayProvider.overrideWithValue(UnavailableBillingGateway()),
        premiumFlagStoreProvider.overrideWithValue(MemoryPremiumFlagStore()),
        adsGatewayProvider.overrideWithValue(refused),
        adsRetryDelayProvider.overrideWithValue(
          const Duration(milliseconds: 10),
        ),
      ],
    );
    addTearDown(other.dispose);
    await other.read(adsProvider.notifier).start();
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(refused.consentChecks, 1);
    expect(other.read(adsProvider).ready, isFalse);
  });

  test('banner retries back off from 30 seconds to 5 minutes', () {
    expect(MonetizationConfig.bannerRetryDelay(1), const Duration(seconds: 30));
    expect(MonetizationConfig.bannerRetryDelay(2), const Duration(minutes: 1));
    expect(MonetizationConfig.bannerRetryDelay(3), const Duration(minutes: 2));
    expect(MonetizationConfig.bannerRetryDelay(9), const Duration(minutes: 5));
  });
}
