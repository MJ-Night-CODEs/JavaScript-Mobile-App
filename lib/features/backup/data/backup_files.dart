import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Where backup files go and come from: Android's own save and open dialogs.
abstract interface class BackupFiles {
  /// Lets the learner choose where to save; false if they cancel.
  Future<bool> save(String name, String text);

  /// Lets the learner pick a file; null if they cancel.
  Future<String?> open();
}

class ChannelBackupFiles implements BackupFiles {
  static const _channel = MethodChannel('jslab/backup_files');

  @override
  Future<bool> save(String name, String text) async =>
      await _channel.invokeMethod<bool>('save', {'name': name, 'text': text}) ??
      false;

  @override
  Future<String?> open() => _channel.invokeMethod<String>('open');
}

final backupFilesProvider = Provider<BackupFiles>((_) => ChannelBackupFiles());
