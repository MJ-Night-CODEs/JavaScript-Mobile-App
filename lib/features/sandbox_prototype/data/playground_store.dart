import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/playground_workspace.dart';

/// Keeps the JS Compiler workspace on the device between app launches.
abstract interface class PlaygroundStore {
  Future<PlaygroundWorkspace?> load();
  Future<void> save(PlaygroundWorkspace workspace);
}

final playgroundStoreProvider = Provider<PlaygroundStore>(
  (ref) => SharedPreferencesPlaygroundStore(),
);

class SharedPreferencesPlaygroundStore implements PlaygroundStore {
  static const _key = 'compiler.workspace.v1';

  @override
  Future<PlaygroundWorkspace?> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return PlaygroundWorkspace.tryDecode(prefs.getString(_key));
    } catch (_) {
      // Storage unavailable: start from the default example.
      return null;
    }
  }

  @override
  Future<void> save(PlaygroundWorkspace workspace) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, workspace.encode());
    } catch (_) {
      // Saving is best effort; the code stays in memory for this session.
    }
  }
}

/// In-memory store for tests.
class MemoryPlaygroundStore implements PlaygroundStore {
  PlaygroundWorkspace? saved;

  @override
  Future<PlaygroundWorkspace?> load() async => saved;

  @override
  Future<void> save(PlaygroundWorkspace workspace) async => saved = workspace;
}
