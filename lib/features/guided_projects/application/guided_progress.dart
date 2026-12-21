import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Which steps of each guided project have passed their checks.
typedef GuidedProgress = Map<String, Set<int>>;

abstract interface class GuidedProgressStore {
  Future<GuidedProgress> load();
  Future<void> save(GuidedProgress progress);
}

final guidedProgressStoreProvider = Provider<GuidedProgressStore>(
  (ref) => SharedPreferencesGuidedProgressStore(),
);

class SharedPreferencesGuidedProgressStore implements GuidedProgressStore {
  /// Under the `guided.` prefix, which backups include.
  static const key = 'guided.progress.v1';

  @override
  Future<GuidedProgress> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return decodeGuidedProgress(prefs.getString(key));
    } catch (_) {
      return {};
    }
  }

  @override
  Future<void> save(GuidedProgress progress) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, encodeGuidedProgress(progress));
    } catch (_) {
      // Best effort: progress stays in memory for this session.
    }
  }
}

class MemoryGuidedProgressStore implements GuidedProgressStore {
  MemoryGuidedProgressStore([GuidedProgress? saved]) : saved = saved ?? {};

  GuidedProgress saved;

  @override
  Future<GuidedProgress> load() async => saved;

  @override
  Future<void> save(GuidedProgress progress) async => saved = progress;
}

String encodeGuidedProgress(GuidedProgress progress) => jsonEncode({
  for (final entry in progress.entries)
    entry.key: (entry.value.toList()..sort()),
});

GuidedProgress decodeGuidedProgress(String? text) {
  if (text == null) return {};
  try {
    final decoded = jsonDecode(text);
    if (decoded is! Map) return {};
    return {
      for (final entry in decoded.entries)
        if (entry.key is String && entry.value is List)
          entry.key as String: {
            for (final step in entry.value as List)
              if (step is int && step >= 0) step,
          },
    };
  } catch (_) {
    return {};
  }
}

final guidedProgressProvider =
    NotifierProvider<GuidedProgressController, GuidedProgress>(
      GuidedProgressController.new,
    );

class GuidedProgressController extends Notifier<GuidedProgress> {
  @override
  GuidedProgress build() {
    unawaited(reload());
    return const {};
  }

  /// Reads the saved progress, at start and after a restore.
  Future<void> reload() async {
    final saved = await ref.read(guidedProgressStoreProvider).load();
    // Keep a step passed while loading.
    state = {
      for (final id in {...saved.keys, ...state.keys})
        id: {...?saved[id], ...?state[id]},
    };
  }

  void markDone(String projectId, int step) {
    if (state[projectId]?.contains(step) ?? false) return;
    state = {
      ...state,
      projectId: {...?state[projectId], step},
    };
    unawaited(ref.read(guidedProgressStoreProvider).save(state));
  }
}
