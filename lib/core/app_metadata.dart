/// Public project metadata shared by screens that display app attribution
/// and link to the app's Google Play pages.
abstract final class AppMetadata {
  static const appName = 'JS First Principles & DOM Lab';
  static const developerName = 'Muhirwa Jules';

  /// The Android application id; also the Google Play listing id.
  static const packageName =
      'com.jslab.firstprinciples.js_first_principles_dom_lab';

  /// The developer name exactly as it appears on Google Play. "More apps"
  /// searches for it, so it must match the Play Console account name.
  static const playDeveloperName = developerName;

  /// Where "Send feedback" emails go. It is shown on the feedback screen and
  /// fills the To line of the email the learner sends.
  static const supportEmail = 'onight252@gmail.com';

  static final Uri playListingMarket = Uri.parse(
    'market://details?id=$packageName',
  );
  static final Uri playListingWeb = Uri.https(
    'play.google.com',
    '/store/apps/details',
    {'id': packageName},
  );
  static final Uri moreAppsMarket = Uri(
    scheme: 'market',
    host: 'search',
    queryParameters: {'q': 'pub:$playDeveloperName'},
  );
  static final Uri moreAppsWeb = Uri.https('play.google.com', '/store/search', {
    'q': 'pub:$playDeveloperName',
    'c': 'apps',
  });
}
