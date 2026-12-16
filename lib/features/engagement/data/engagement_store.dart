import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/engagement_snapshot.dart';

abstract interface class EngagementStore {
  Future<EngagementSnapshot> load();
  Future<void> save(EngagementSnapshot snapshot);
}

final engagementStoreProvider = Provider<EngagementStore>(
  (ref) => SharedPreferencesEngagementStore(),
);

class SharedPreferencesEngagementStore implements EngagementStore {
  static const _key = 'engagement.v1';

  @override
  Future<EngagementSnapshot> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return EngagementSnapshot.decode(prefs.getString(_key));
    } catch (_) {
      return const EngagementSnapshot();
    }
  }

  @override
  Future<void> save(EngagementSnapshot snapshot) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, snapshot.encode());
    } catch (_) {
      // Best effort: progress stays in memory for this session.
    }
  }
}

class MemoryEngagementStore implements EngagementStore {
  MemoryEngagementStore([this.saved = const EngagementSnapshot()]);

  EngagementSnapshot saved;

  @override
  Future<EngagementSnapshot> load() async => saved;

  @override
  Future<void> save(EngagementSnapshot snapshot) async => saved = snapshot;
}
