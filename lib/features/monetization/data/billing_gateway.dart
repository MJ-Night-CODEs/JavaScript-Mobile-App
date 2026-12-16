import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'dart:io' show Platform;

import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/platform_env.dart';

export 'package:in_app_purchase/in_app_purchase.dart'
    show ProductDetails, PurchaseDetails, PurchaseStatus, IAPError;

/// Google Play Billing, behind an interface so tests can use a fake.
abstract interface class BillingGateway {
  Stream<List<PurchaseDetails>> get purchases;
  Future<bool> isAvailable();
  Future<ProductDetails?> queryProduct(String id);
  Future<bool> buy(ProductDetails product);
  Future<void> restore();
  Future<void> complete(PurchaseDetails purchase);

  /// Asks Google Play whether this account owns [productId] right now.
  /// True or false only when Play answered; null when it could not be asked
  /// (offline, Play missing, not Android), so callers keep what they had.
  Future<bool?> ownsProduct(String productId);
}

final billingGatewayProvider = Provider<BillingGateway>(
  (ref) =>
      isFlutterTest ? const UnavailableBillingGateway() : PlayBillingGateway(),
);

class PlayBillingGateway implements BillingGateway {
  InAppPurchase get _iap => InAppPurchase.instance;

  @override
  Stream<List<PurchaseDetails>> get purchases => _iap.purchaseStream;

  @override
  Future<bool> isAvailable() async {
    try {
      return await _iap.isAvailable();
    } catch (_) {
      return false;
    }
  }

  @override
  Future<ProductDetails?> queryProduct(String id) async {
    try {
      final response = await _iap.queryProductDetails({id});
      for (final product in response.productDetails) {
        if (product.id == id) return product;
      }
    } catch (_) {
      // Offline or the product is not set up in the Play Console yet.
    }
    return null;
  }

  @override
  Future<bool> buy(ProductDetails product) => _iap.buyNonConsumable(
    purchaseParam: PurchaseParam(productDetails: product),
  );

  @override
  Future<void> restore() async {
    try {
      await _iap.restorePurchases();
    } catch (_) {}
  }

  @override
  Future<void> complete(PurchaseDetails purchase) =>
      _iap.completePurchase(purchase);

  @override
  Future<bool?> ownsProduct(String productId) async {
    if (!Platform.isAndroid) return null;
    try {
      final android = _iap
          .getPlatformAddition<InAppPurchaseAndroidPlatformAddition>();
      final response = await android.queryPastPurchases();
      if (response.error != null) return null;
      // Refunded or revoked purchases are no longer listed by Play.
      return response.pastPurchases.any(
        (p) => p.productID == productId && p.status == PurchaseStatus.purchased,
      );
    } catch (_) {
      return null;
    }
  }
}

/// Used in tests and wherever Google Play is missing.
class UnavailableBillingGateway implements BillingGateway {
  const UnavailableBillingGateway();

  @override
  Stream<List<PurchaseDetails>> get purchases => const Stream.empty();

  @override
  Future<bool> isAvailable() async => false;

  @override
  Future<ProductDetails?> queryProduct(String id) async => null;

  @override
  Future<bool> buy(ProductDetails product) async => false;

  @override
  Future<void> restore() async {}

  @override
  Future<void> complete(PurchaseDetails purchase) async {}

  @override
  Future<bool?> ownsProduct(String productId) async => null;
}

/// Remembers that "Remove ads" was bought, so the app starts ad-free even
/// offline. Google Play stays the source of truth through restore.
abstract interface class PremiumFlagStore {
  Future<bool> load();
  Future<void> save(bool unlocked);
}

final premiumFlagStoreProvider = Provider<PremiumFlagStore>(
  (ref) => SharedPreferencesPremiumFlagStore(),
);

class SharedPreferencesPremiumFlagStore implements PremiumFlagStore {
  static const _key = 'pro.removeAds';

  @override
  Future<bool> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_key) ?? false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> save(bool unlocked) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_key, unlocked);
    } catch (_) {}
  }
}

class MemoryPremiumFlagStore implements PremiumFlagStore {
  MemoryPremiumFlagStore([this.unlocked = false]);

  bool unlocked;

  @override
  Future<bool> load() async => unlocked;

  @override
  Future<void> save(bool unlocked) async => this.unlocked = unlocked;
}
