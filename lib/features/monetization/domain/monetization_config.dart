/// Store and ad identifiers.
///
/// The ad unit ids below are Google's public TEST ids: they always serve
/// labelled test ads and never pay out. Before publishing, create the app and
/// two ad units (an anchored adaptive banner and an interstitial) in AdMob and
/// paste their ids here, and replace the AdMob app id in
/// android/app/src/main/AndroidManifest.xml. See docs/PUBLISHING.md.
abstract final class MonetizationConfig {
  /// Google Play product id of the one-time "Remove ads" purchase. Create a
  /// one-time product with exactly this id in the Play Console.
  static const removeAdsProductId = 'remove_ads';

  static const bannerAdUnitId = 'ca-app-pub-3940256099942544/9214589741';
  static const interstitialAdUnitId = 'ca-app-pub-3940256099942544/1033173712';

  /// A full-screen ad may follow a finished quiz, but only after every
  /// [interstitialEveryNthQuiz] quizzes and never twice within
  /// [interstitialMinGap]. Lessons, the editor and running code never show
  /// full-screen ads.
  static const interstitialEveryNthQuiz = 2;
  static const interstitialMinGap = Duration(minutes: 4);

  /// When the consent check fails because the phone is offline, ads try
  /// again this often, at most [consentRetries] times per app start.
  static const consentRetryDelay = Duration(minutes: 2);
  static const consentRetries = 3;

  /// A banner that failed to load (offline, no fill) tries again after
  /// 30 s, doubling up to 5 minutes.
  static Duration bannerRetryDelay(int failures) {
    final seconds = 30 * (1 << (failures - 1).clamp(0, 4));
    return Duration(seconds: seconds.clamp(30, 300));
  }
}

/// Whether a full-screen ad may be shown after a quiz.
bool shouldShowInterstitial({
  required int quizzesSinceLastAd,
  required DateTime? lastShown,
  required DateTime now,
}) {
  if (quizzesSinceLastAd < MonetizationConfig.interstitialEveryNthQuiz) {
    return false;
  }
  return lastShown == null ||
      now.difference(lastShown) >= MonetizationConfig.interstitialMinGap;
}
