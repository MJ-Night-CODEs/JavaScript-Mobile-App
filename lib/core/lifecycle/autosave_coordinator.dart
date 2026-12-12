import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef AutosaveTask = Future<void> Function();

final autosaveCoordinatorProvider = Provider<AutosaveCoordinator>((ref) {
  return AutosaveCoordinator();
});

/// Coordinates flushing dirty workspace, progress, and settings state when
/// Android pauses/stops the app or before sandbox code execution.
class AutosaveCoordinator {
  final Map<String, AutosaveTask> _tasks = {};
  Future<void>? _inFlight;

  void register(String key, AutosaveTask task) {
    _tasks[key] = task;
  }

  void unregister(String key) {
    _tasks.remove(key);
  }

  int get registeredCount => _tasks.length;

  /// Runs all registered autosave tasks sequentially, coalescing concurrent flushes.
  Future<void> flushAll() async {
    if (_inFlight != null) {
      await _inFlight;
      return;
    }
    final completer = _runTasks();
    _inFlight = completer;
    try {
      await completer;
    } finally {
      _inFlight = null;
    }
  }

  Future<void> _runTasks() async {
    final snapshot = List<AutosaveTask>.from(_tasks.values);
    for (final task in snapshot) {
      try {
        await task();
      } catch (_) {
        // Individual save errors are handled/reported by each repository.
      }
    }
  }
}
