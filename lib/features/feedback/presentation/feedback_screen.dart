import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_metadata.dart';
import '../../../core/widgets/glass_panel.dart';
import '../../../core/widgets/lab_ui.dart';
import '../../app_actions/data/app_actions.dart';
import '../../engagement/application/engagement_controller.dart';

enum FeedbackKind {
  bug(
    'Report a bug',
    Icons.bug_report_outlined,
    'What happened, and what did '
        'you expect? Which screen or lesson were you on?',
  ),
  idea(
    'Suggest an idea',
    Icons.lightbulb_outline,
    'What would you like to '
        'learn or do in the app?',
  ),
  content(
    'Fix a lesson or answer',
    Icons.menu_book_outlined,
    'Which lesson, '
        'quiz question or program, and what is wrong?',
  ),
  other(
    'Something else',
    Icons.chat_bubble_outline,
    'Tell us anything: '
        'praise, questions or problems.',
  );

  const FeedbackKind(this.label, this.icon, this.hint);

  final String label;
  final IconData icon;
  final String hint;
}

/// A short feedback form that hands the message to the learner's email app,
/// addressed to [AppMetadata.supportEmail]. Nothing is sent until the learner
/// presses Send there, from their own address.
class FeedbackScreen extends ConsumerStatefulWidget {
  const FeedbackScreen({super.key});

  static const maxLength = 2000;

  @override
  ConsumerState<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends ConsumerState<FeedbackScreen> {
  final _message = TextEditingController();
  FeedbackKind _kind = FeedbackKind.bug;
  bool _includeDetails = true;
  bool _sending = false;
  String _version = '';

  @override
  void initState() {
    super.initState();
    _message.addListener(() => setState(() {}));
    ref.read(appActionsProvider).versionLabel().then((label) {
      if (mounted) setState(() => _version = label);
    });
  }

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  String get _details {
    String system;
    try {
      // On Android this is the build id (for example SP2A.220505.008),
      // which identifies the exact Android release.
      system = Platform.isAndroid
          ? 'Android build: ${Platform.operatingSystemVersion}'
          : 'System: ${Platform.operatingSystem} '
                '${Platform.operatingSystemVersion}';
    } catch (_) {
      system = 'System: unknown';
    }
    return 'App: ${AppMetadata.appName} $_version\n'
        '$system\n'
        'Language: ${Localizations.localeOf(context).toLanguageTag()}';
  }

  /// The date and time the learner pressed Send, with its UTC offset so the
  /// reader knows the learner's local time.
  static String _stamp(DateTime at) {
    String two(int n) => n.toString().padLeft(2, '0');
    final offset = at.timeZoneOffset;
    final sign = offset.isNegative ? '-' : '+';
    final minutes = offset.inMinutes.abs();
    return '${at.year}-${two(at.month)}-${two(at.day)} '
        '${two(at.hour)}:${two(at.minute)} '
        '(UTC$sign${two(minutes ~/ 60)}:${two(minutes % 60)})';
  }

  Future<void> _send() async {
    final text = _message.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    final subject = '${AppMetadata.appName} feedback: ${_kind.label}';
    // The app keeps no name or email for the learner: their email app sends
    // from their own address, which is how the reply reaches them.
    final heading =
        'Category: ${_kind.label}\n'
        'Sent: ${_stamp(ref.read(clockProvider)())}';
    final body = _includeDetails
        ? '$heading\n\n$text\n\n---\n$_details'
        : '$heading\n\n$text';
    final channel = await ref
        .read(appActionsProvider)
        .sendFeedback(subject: subject, body: body);
    if (!mounted) return;
    setState(() => _sending = false);
    final messenger = ScaffoldMessenger.of(context);
    switch (channel) {
      case FeedbackChannel.email:
        // Only opened: the email leaves when the learner presses Send there.
        // The message stays in the form, because Android does not tell the
        // app whether the learner picked an email app or closed the "Open
        // with" menu. Leaving this screen discards it.
        messenger.showSnackBar(
          const SnackBar(
            content: Text(
              'Thank you! Your email app is open with your message. '
              'Press Send there to deliver it.',
            ),
          ),
        );
      case FeedbackChannel.failed:
        // Kept, so nothing the learner wrote is lost.
        messenger.showSnackBar(
          SnackBar(
            duration: const Duration(seconds: 8),
            content: const Text(
              'Not sent: no email app could be opened. Your message is kept.',
            ),
            action: SnackBarAction(
              label: 'Copy',
              onPressed: () => _copy(subject, body),
            ),
          ),
        );
    }
  }

  /// The whole email as text, for a learner whose phone has no email app.
  Future<void> _copy(String subject, String body) async {
    await Clipboard.setData(
      ClipboardData(
        text:
            'To: ${AppMetadata.supportEmail}\n'
            'Subject: $subject\n\n$body',
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Copied. Paste it into an email to ${AppMetadata.supportEmail}.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final canSend = _message.text.trim().isNotEmpty && !_sending;

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: labHeaderBackground,
        title: const Text('Send feedback'),
      ),
      body: AmbientBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            Text(
              'Help make the app better',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Every message is read. Bug reports, ideas and corrections '
              'decide what gets built next.',
            ),
            const SizedBox(height: 16),
            Text('What is it about?', style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final kind in FeedbackKind.values)
                  ChoiceChip(
                    avatar: Icon(kind.icon, size: 18),
                    label: Text(kind.label),
                    selected: _kind == kind,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _kind = kind),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _message,
              minLines: 6,
              maxLines: 12,
              maxLength: FeedbackScreen.maxLength,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: 'Your message',
                hintText: _kind.hint,
                alignLabelWithHint: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _includeDetails,
              onChanged: (value) => setState(() => _includeDetails = value),
              title: const Text('Include app and Android version'),
              subtitle: const Text(
                'Helps to fix bugs. No personal data or progress is included.',
              ),
            ),
            if (_includeDetails && _version.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _details,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                ),
              ),
            const SizedBox(height: 20),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: canSend ? _send : null,
              icon: _sending
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send),
              label: const Text('Send'),
            ),
            const SizedBox(height: 12),
            Text(
              'Your message opens in your email app, addressed to '
              '${AppMetadata.supportEmail}, so you can see exactly what is '
              'sent.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
