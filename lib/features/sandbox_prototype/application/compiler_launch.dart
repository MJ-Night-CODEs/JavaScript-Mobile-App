import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/playground_workspace.dart';

/// A request from another screen (Programs, Q&A) to open code in the JS
/// Compiler. The app shell switches to the compiler; the compiler loads the
/// workspace, offers Undo, and optionally runs it.
@immutable
class CompilerLaunchRequest {
  const CompilerLaunchRequest({
    required this.workspace,
    required this.run,
    required this.serial,
  });

  final PlaygroundWorkspace workspace;
  final bool run;
  final int serial;
}

final compilerLaunchProvider =
    NotifierProvider<CompilerLaunchController, CompilerLaunchRequest?>(
      CompilerLaunchController.new,
    );

class CompilerLaunchController extends Notifier<CompilerLaunchRequest?> {
  int _serial = 0;

  @override
  CompilerLaunchRequest? build() => null;

  void open(PlaygroundWorkspace workspace, {bool run = true}) {
    state = CompilerLaunchRequest(
      workspace: workspace,
      run: run,
      serial: ++_serial,
    );
  }

  void consumed(int serial) {
    if (state?.serial == serial) state = null;
  }
}
