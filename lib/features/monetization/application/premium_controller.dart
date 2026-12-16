import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/billing_gateway.dart';
import '../domain/monetization_config.dart';

@immutable
class PremiumState {
  const PremiumState({
    this.loaded = false,
    this.isPremium = false,
    this.storeAvailable = false,
    this.price,
    this.busy = false,
    this.message,
  });

  final bool loaded;

  /// True once "Remove ads" is bought (or restored).
  final bool isPremium;

  /// Google Play is reachable and the product exists.
  final bool storeAvailable;

  /// Localized price from Google Play, such as "RF 2,500" or "$1.99".
  final String? price;
  final bool busy;

  /// A one-off status line for the Go Pro screen.
  final String? message;

  PremiumState copyWith({
    bool? loaded,
    bool? isPremium,
    bool? storeAvailable,
    String? price,
    bool? busy,
    String? message,
    bool clearMessage = false,
  }) {
    return PremiumState(
      loaded: loaded ?? this.loaded,
      isPremium: isPremium ?? this.isPremium,
      storeAvailable: storeAvailable ?? this.storeAvailable,
      price: price ?? this.price,
      busy: busy ?? this.busy,
      message: clearMessage ? null : message ?? this.message,
    );
  }
}

final premiumProvider = NotifierProvider<PremiumController, PremiumState>(
  PremiumController.new,
);

/// The one-time "Remove ads" purchase through Google Play Billing.
class PremiumController extends Notifier<PremiumState> {
  StreamSubscription<List<PurchaseDetails>>? _subscription;
  ProductDetails? _product;
  bool _started = false;

  @override
  PremiumState build() {
    ref.onDispose(() => _subscription?.cancel());
    return const PremiumState();
  }

  BillingGateway get _gateway => ref.read(billingGatewayProvider);

  final Completer<void> _statusKnown = Completer<void>();

  /// Completes once the cached Pro flag has been read, before the slower
  /// store checks. Ads wait for this so Pro learners never see one.
  Future<void> get statusKnown => _statusKnown.future;

  Future<void> initialize() async {
    if (_started) return;
    _started = true;
    final cached = await ref.read(premiumFlagStoreProvider).load();
    state = state.copyWith(loaded: true, isPremium: cached || state.isPremium);
    _statusKnown.complete();

    if (!await _gateway.isAvailable()) return;
    _subscription = _gateway.purchases.listen(_onPurchases, onError: (_) {});
    _product = await _gateway.queryProduct(
      MonetizationConfig.removeAdsProductId,
    );
    state = state.copyWith(
      storeAvailable: _product != null,
      price: _product?.price,
    );
    if (state.isPremium) {
      // The unlock is cached on the phone so Pro works offline. Check it
      // with Google Play, so a refunded or revoked purchase stops removing
      // ads. Only a clear "not owned" answer revokes; offline keeps it.
      final owned = await _gateway.ownsProduct(
        MonetizationConfig.removeAdsProductId,
      );
      if (owned == false) await _revoke();
    } else {
      // Re-grant the purchase after a reinstall or on a new phone.
      await _gateway.restore();
    }
  }

  Future<void> buy() async {
    final product = _product;
    if (product == null) {
      state = state.copyWith(
        message:
            'Google Play purchases are not available right now. Check your '
            'connection, or install the app from Google Play.',
      );
      return;
    }
    state = state.copyWith(busy: true, clearMessage: true);
    try {
      final started = await _gateway.buy(product);
      if (!started) state = state.copyWith(busy: false);
    } catch (_) {
      state = state.copyWith(
        busy: false,
        message: 'The purchase could not be started. Please try again.',
      );
    }
  }

  Future<void> restore() async {
    if (!await _gateway.isAvailable()) {
      state = state.copyWith(
        message:
            'Google Play is not available, so purchases cannot be checked.',
      );
      return;
    }
    state = state.copyWith(
      message: state.isPremium
          ? 'Your purchase is active.'
          : 'Checking Google Play for your purchase…',
    );
    await _gateway.restore();
  }

  Future<void> _onPurchases(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      if (purchase.productID != MonetizationConfig.removeAdsProductId) continue;
      switch (purchase.status) {
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          await _grant(
            purchase.status == PurchaseStatus.purchased
                ? 'Thank you! Ads are now removed.'
                : 'Purchase restored. Ads are removed.',
          );
        case PurchaseStatus.pending:
          state = state.copyWith(
            busy: true,
            message:
                'Payment pending. Ads will be removed as soon as Google Play '
                'confirms it.',
          );
        case PurchaseStatus.error:
          state = state.copyWith(
            busy: false,
            message:
                'The purchase did not go through'
                '${purchase.error?.message == null ? '' : ': ${purchase.error!.message}'}.',
          );
        case PurchaseStatus.canceled:
          state = state.copyWith(busy: false, clearMessage: true);
      }
      // Google Play refunds purchases that are not acknowledged.
      if (purchase.pendingCompletePurchase) {
        try {
          await _gateway.complete(purchase);
        } catch (_) {}
      }
    }
  }

  Future<void> _revoke() async {
    await ref.read(premiumFlagStoreProvider).save(false);
    state = state.copyWith(
      isPremium: false,
      message:
          'Google Play no longer lists your "Remove ads" purchase on this '
          'account, so ads are back. If you paid, tap Restore purchase or '
          'switch to the Google account you bought it with.',
    );
  }

  Future<void> _grant(String message) async {
    await ref.read(premiumFlagStoreProvider).save(true);
    state = state.copyWith(isPremium: true, busy: false, message: message);
  }
}
