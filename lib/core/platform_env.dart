import 'dart:io';

/// True while running under `flutter test`.
///
/// Google Play billing, AdMob, in-app review and update checks talk to
/// platform plugins that do not exist in widget tests, so their providers use
/// inert implementations there.
final bool isFlutterTest = Platform.environment.containsKey('FLUTTER_TEST');
