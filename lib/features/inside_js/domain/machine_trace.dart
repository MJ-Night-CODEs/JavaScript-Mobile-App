import 'package:material_ui/material_ui.dart';

/// A name and the value it holds at one moment.
///
/// [value] is written as JavaScript shows it (`1`, `'Ada'`, `undefined`,
/// `ƒ square`). `@id` means a reference to the [HeapObject] with that id;
/// [uninitialized] means the name exists but cannot be used yet.
@immutable
class Binding {
  const Binding(this.name, this.value);

  static const uninitialized = '<uninitialized>';

  final String name;
  final String value;

  String? get reference => value.startsWith('@') ? value.substring(1) : null;

  @override
  bool operator ==(Object other) =>
      other is Binding && other.name == name && other.value == value;

  @override
  int get hashCode => Object.hash(name, value);
}

/// One call on the call stack, with the names it holds.
@immutable
class Frame {
  const Frame(this.name, [this.bindings = const []]);

  final String name;
  final List<Binding> bindings;
}

/// Something in memory that names can point at: an object, a function, or a
/// scope kept alive by a closure.
@immutable
class HeapObject {
  const HeapObject(this.id, this.label, [this.props = const []]);

  final String id;
  final String label;
  final List<Binding> props;
}

/// A node in the page's tree, drawn indented by [depth].
@immutable
class DomNode {
  const DomNode(this.label, this.depth, {this.focus = false});

  final String label;
  final int depth;

  /// Where an event is right now.
  final bool focus;
}

/// The whole machine at one step.
@immutable
class MachineStep {
  const MachineStep({
    required this.note,
    this.line,
    this.stack = const [],
    this.heap = const [],
    this.microtasks = const [],
    this.tasks = const [],
    this.console = const [],
    this.dom = const [],
    this.offPage = const [],
  });

  /// What is happening and why, in plain words.
  final String note;

  /// The line about to run or just run, from 1; null before or after the
  /// code runs.
  final int? line;

  /// Bottom first: the global frame, then each call on top of it.
  final List<Frame> stack;
  final List<HeapObject> heap;
  final List<String> microtasks;
  final List<String> tasks;

  /// Everything logged so far.
  final List<String> console;

  /// The page's tree, and nodes made but not yet attached to it.
  final List<DomNode> dom;
  final List<DomNode> offPage;
}

/// A short program shown running, one step at a time.
@immutable
class MachineTrace {
  const MachineTrace({
    required this.id,
    required this.title,
    required this.summary,
    required this.lessonId,
    required this.code,
    required this.steps,
    this.runsInNode = true,
  });

  final String id;
  final String title;
  final String summary;
  final String lessonId;
  final String code;
  final List<MachineStep> steps;

  /// False for page code, which needs a browser; the rest is checked against
  /// real JavaScript in Node by the tests.
  final bool runsInNode;
}
