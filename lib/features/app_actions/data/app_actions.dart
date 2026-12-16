import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/app_metadata.dart';
import '../../../core/platform_env.dart';

enum UpdateCheckResult {
  /// Google Play has no newer version.
  upToDate,

  /// Google Play is downloading or installing a newer version.
  updating,

  /// The app was not installed from Google Play (for example a test APK), so
  /// Play cannot update it in place.
  notFromPlay,
}

/// How a feedback message left the app.
enum FeedbackChannel {
  /// The learner's email app opened with the message filled in.
  email,

  /// No support address or no email app: the share sheet opened instead
  /// and the learner picked an app.
  share,

  /// The learner closed the share sheet without picking an app.
  cancelled,

  /// Nothing could be opened.
  failed,
}

/// Store and sharing actions, behind an interface for tests.
abstract interface class AppActions {
  Future<bool> openStoreListing();
  Future<bool> openMoreApps();
  Future<void> shareApp();
  Future<UpdateCheckResult> checkForUpdate();

  /// Google's in-app review card. Google decides whether it actually shows.
  Future<void> requestReview();
  Future<String> versionLabel();

  /// Opens the email app (or the share sheet) with a feedback message.
  Future<FeedbackChannel> sendFeedback({
    required String subject,
    required String body,
  });
}

final appActionsProvider = Provider<AppActions>(
  (ref) => isFlutterTest ? RecordingAppActions() : PlatformAppActions(),
);

class PlatformAppActions implements AppActions {
  Future<bool> _open(Uri primary, Uri fallback) async {
    try {
      if (await launchUrl(primary, mode: LaunchMode.externalApplication)) {
        return true;
      }
    } catch (_) {}
    try {
      return await launchUrl(fallback, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> openStoreListing() =>
      _open(AppMetadata.playListingMarket, AppMetadata.playListingWeb);

  @override
  Future<bool> openMoreApps() =>
      _open(AppMetadata.moreAppsMarket, AppMetadata.moreAppsWeb);

  @override
  Future<void> shareApp() async {
    await SharePlus.instance.share(
      ShareParams(
        subject: AppMetadata.appName,
        text:
            'I am learning JavaScript with ${AppMetadata.appName}: lessons, '
            'quizzes, 30+ explained programs and a JS compiler that work '
            'offline. ${AppMetadata.playListingWeb}',
      ),
    );
  }

  @override
  Future<UpdateCheckResult> checkForUpdate() async {
    final AppUpdateInfo info;
    try {
      info = await InAppUpdate.checkForUpdate();
    } catch (_) {
      return UpdateCheckResult.notFromPlay;
    }
    if (info.updateAvailability ==
        UpdateAvailability.developerTriggeredUpdateInProgress) {
      return UpdateCheckResult.updating;
    }
    if (info.updateAvailability != UpdateAvailability.updateAvailable) {
      return UpdateCheckResult.upToDate;
    }
    try {
      if (info.immediateUpdateAllowed) {
        await InAppUpdate.performImmediateUpdate();
      } else if (info.flexibleUpdateAllowed) {
        await InAppUpdate.startFlexibleUpdate();
        await InAppUpdate.completeFlexibleUpdate();
      } else {
        await openStoreListing();
      }
    } catch (_) {
      await openStoreListing();
    }
    return UpdateCheckResult.updating;
  }

  @override
  Future<void> requestReview() async {
    try {
      final review = InAppReview.instance;
      if (await review.isAvailable()) await review.requestReview();
    } catch (_) {}
  }

  @override
  Future<String> versionLabel() async {
    try {
      final info = await PackageInfo.fromPlatform();
      return '${info.version} (build ${info.buildNumber})';
    } catch (_) {
      return '1.0.0';
    }
  }

  @override
  Future<FeedbackChannel> sendFeedback({
    required String subject,
    required String body,
  }) async {
    const address = AppMetadata.supportEmail;
    if (address.isNotEmpty) {
      // Encoded by hand: Uri.queryParameters writes spaces as "+", which
      // some email apps show literally.
      final mail = Uri.parse(
        'mailto:$address'
        '?subject=${Uri.encodeComponent(subject)}'
        '&body=${Uri.encodeComponent(body)}',
      );
      try {
        if (await launchUrl(mail, mode: LaunchMode.externalApplication)) {
          return FeedbackChannel.email;
        }
      } catch (_) {}
    }
    try {
      final result = await SharePlus.instance.share(
        ShareParams(subject: subject, text: '$subject\n\n$body'),
      );
      return result.status == ShareResultStatus.dismissed
          ? FeedbackChannel.cancelled
          : FeedbackChannel.share;
    } catch (_) {
      return FeedbackChannel.failed;
    }
  }
}

/// Records calls instead of leaving the app (tests).
class RecordingAppActions implements AppActions {
  final calls = <String>[];
  UpdateCheckResult updateResult = UpdateCheckResult.upToDate;

  @override
  Future<bool> openStoreListing() async {
    calls.add('storeListing');
    return true;
  }

  @override
  Future<bool> openMoreApps() async {
    calls.add('moreApps');
    return true;
  }

  @override
  Future<void> shareApp() async => calls.add('share');

  @override
  Future<UpdateCheckResult> checkForUpdate() async {
    calls.add('checkForUpdate');
    return updateResult;
  }

  @override
  Future<void> requestReview() async => calls.add('requestReview');

  @override
  Future<String> versionLabel() async => '1.0.0 (build 1)';

  final feedback = <({String subject, String body})>[];
  FeedbackChannel feedbackChannel = FeedbackChannel.email;

  @override
  Future<FeedbackChannel> sendFeedback({
    required String subject,
    required String body,
  }) async {
    calls.add('feedback');
    feedback.add((subject: subject, body: body));
    return feedbackChannel;
  }
}
