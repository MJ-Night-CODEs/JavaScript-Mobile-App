import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/curriculum_models.dart';

/// A request from the sidebar to show one level, or the lesson search, on the
/// Curriculum screen. The app shell switches to the screen; the screen acts on
/// the request, including one made before it was first built.
@immutable
class CurriculumRequest {
  const CurriculumRequest({required this.serial, this.level});

  /// The level to open; null focuses the lesson search instead.
  final CurriculumLevel? level;
  final int serial;
}

final curriculumRequestProvider =
    NotifierProvider<CurriculumRequestController, CurriculumRequest?>(
      CurriculumRequestController.new,
    );

class CurriculumRequestController extends Notifier<CurriculumRequest?> {
  int _serial = 0;

  @override
  CurriculumRequest? build() => null;

  void openLevel(CurriculumLevel level) =>
      state = CurriculumRequest(serial: ++_serial, level: level);

  void openSearch() => state = CurriculumRequest(serial: ++_serial);

  void consumed(int serial) {
    if (state?.serial == serial) state = null;
  }
}
