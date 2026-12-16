import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import '../application/ads_controller.dart';
import '../domain/monetization_config.dart';

/// An anchored adaptive banner. Takes no space until an ad has loaded, and
/// none at all for Pro learners, without consent, or offline.
class AdBannerSlot extends ConsumerStatefulWidget {
  const AdBannerSlot({super.key});

  @override
  ConsumerState<AdBannerSlot> createState() => _AdBannerSlotState();
}

class _AdBannerSlotState extends ConsumerState<AdBannerSlot> {
  BannerAd? _ad;
  bool _loaded = false;
  int? _requestedWidth;
  int _failures = 0;
  Timer? _retry;

  @override
  void dispose() {
    _retry?.cancel();
    _ad?.dispose();
    super.dispose();
  }

  void _clear() {
    _retry?.cancel();
    _ad?.dispose();
    _ad = null;
    _loaded = false;
    _requestedWidth = null;
  }

  Future<void> _load(int width) async {
    _clear();
    _requestedWidth = width;
    final size = await AdSize.getLargeAnchoredAdaptiveBannerAdSize(width);
    if (!mounted || size == null || _requestedWidth != width) return;
    final ad = BannerAd(
      adUnitId: MonetizationConfig.bannerAdUnitId,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted || !identical(ad, _ad)) {
            ad.dispose();
            return;
          }
          _failures = 0;
          setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
          if (mounted && identical(ad, _ad)) {
            setState(() {
              _ad = null;
              _loaded = false;
            });
            // Offline or no ad available: try again later, backing off.
            _failures++;
            _retry?.cancel();
            _retry = Timer(MonetizationConfig.bannerRetryDelay(_failures), () {
              if (mounted && _ad == null && ref.read(adsProvider).ready) {
                _load(width);
              }
            });
          }
        },
      ),
    );
    _ad = ad;
    await ad.load();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(adsProvider.select((s) => s.ready), (_, ready) {
      if (!ready) setState(_clear);
    });
    final ready = ref.watch(adsProvider.select((s) => s.ready));
    if (!ready) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.truncate();
        if (width > 0 && _requestedWidth != width) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _requestedWidth != width) _load(width);
          });
        }
        final ad = _ad;
        if (!_loaded || ad == null) return const SizedBox.shrink();
        return ColoredBox(
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          child: SafeArea(
            top: false,
            child: Center(
              child: SizedBox(
                width: ad.size.width.toDouble(),
                height: ad.size.height.toDouble(),
                child: AdWidget(ad: ad),
              ),
            ),
          ),
        );
      },
    );
  }
}
