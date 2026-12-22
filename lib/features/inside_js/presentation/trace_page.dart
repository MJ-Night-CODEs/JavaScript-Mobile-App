import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/glass_panel.dart';
import '../../../core/widgets/lab_ui.dart';
import '../../../core/widgets/prose_text.dart';
import '../domain/machine_trace.dart';

/// One walkthrough, stepped through with Back and Next.
class TracePage extends StatefulWidget {
  const TracePage({super.key, required this.trace});

  final MachineTrace trace;

  @override
  State<TracePage> createState() => _TracePageState();
}

class _TracePageState extends State<TracePage> {
  var _index = 0;

  MachineTrace get _trace => widget.trace;

  void _go(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    final steps = _trace.steps;
    final last = _index == steps.length - 1;
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: labHeaderBackground,
        title: Text(_trace.title),
      ),
      body: AmbientBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Text(
              _trace.summary.replaceAll('`', ''),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            MachineView(
              trace: _trace,
              step: steps[_index],
              previous: _index == 0 ? null : steps[_index - 1],
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Material(
          elevation: 3,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LinearProgressIndicator(
                  value: (_index + 1) / steps.length,
                  minHeight: 4,
                  borderRadius: BorderRadius.circular(2),
                ),
                const SizedBox(height: 6),
                Text('Step ${_index + 1} of ${steps.length}'),
                const SizedBox(height: 6),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _index == 0 ? null : () => _go(_index - 1),
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Back'),
                    ),
                    FilledButton.icon(
                      onPressed: () => _go(last ? 0 : _index + 1),
                      icon: Icon(last ? Icons.replay : Icons.arrow_forward),
                      label: Text(last ? 'Start again' : 'Next'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The code, the explanation, and the machine's state at one step. Panels
/// a walkthrough never uses are left out; values that changed since the
/// previous step are marked.
class MachineView extends StatelessWidget {
  const MachineView({
    super.key,
    required this.trace,
    required this.step,
    this.previous,
  });

  final MachineTrace trace;
  final MachineStep step;
  final MachineStep? previous;

  @override
  Widget build(BuildContext context) {
    final uses = (
      stack: trace.steps.any((s) => s.stack.isNotEmpty),
      heap: trace.steps.any((s) => s.heap.isNotEmpty),
      queues: trace.steps.any(
        (s) => s.microtasks.isNotEmpty || s.tasks.isNotEmpty,
      ),
      page: trace.steps.any((s) => s.dom.isNotEmpty || s.offPage.isNotEmpty),
    );
    final colours = _ReferenceColours(context, trace);
    final panels = [
      if (uses.stack)
        _Panel(
          title: 'Call stack',
          icon: Icons.layers_outlined,
          child: _StackView(step: step, previous: previous, colours: colours),
        ),
      if (uses.heap)
        _Panel(
          title: 'Memory',
          icon: Icons.memory,
          child: _HeapView(step: step, previous: previous, colours: colours),
        ),
      if (uses.queues)
        _Panel(
          title: 'Waiting work',
          icon: Icons.schedule,
          child: _QueuesView(step: step),
        ),
      if (uses.page)
        _Panel(
          title: 'Page',
          icon: Icons.account_tree_outlined,
          child: _DomView(step: step),
        ),
      _Panel(
        title: 'Console',
        icon: Icons.terminal,
        child: _ConsoleView(lines: step.console),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _CodeView(code: trace.code, line: step.line),
        const SizedBox(height: 12),
        _Note(text: step.note),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 600) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final p in panels) ...[p, const SizedBox(height: 12)],
                ],
              );
            }
            final width = (constraints.maxWidth - 12) / 2;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final p in panels) SizedBox(width: width, child: p),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// A colour per object, kept for the whole walkthrough, so an arrow and the
/// object it points at match.
class _ReferenceColours {
  _ReferenceColours(BuildContext context, MachineTrace trace)
    : _dark = Theme.of(context).brightness == Brightness.dark,
      _labels = {
        for (final s in trace.steps)
          for (final o in s.heap) o.id: o.label,
      } {
    for (final s in trace.steps) {
      for (final o in s.heap) {
        _order.putIfAbsent(o.id, () => _order.length);
      }
    }
  }

  final bool _dark;
  final Map<String, String> _labels;
  final _order = <String, int>{};

  static const _light = [
    Color(0xFF0F5C45),
    Color(0xFFB45309),
    Color(0xFF1D4ED8),
    Color(0xFF0E7490),
  ];
  static const _darkSet = [
    Color(0xFF7FD1AE),
    Color(0xFFF8A651),
    Color(0xFF93B4FF),
    Color(0xFF67D4E8),
  ];

  Color of(String id) {
    final set = _dark ? _darkSet : _light;
    return set[(_order[id] ?? 0) % set.length];
  }

  String label(String id) => _labels[id] ?? id;
}

class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.icon, required this.child});

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

class _CodeView extends StatelessWidget {
  const _CodeView({required this.code, required this.line});

  final String code;
  final int? line;

  @override
  Widget build(BuildContext context) {
    final semantics = AppTheme.semanticsOf(context);
    final lines = code.split('\n');
    final style = TextStyle(
      fontFamily: 'monospace',
      fontSize: 13,
      height: 1.5,
      color: semantics.codeText,
    );
    return Container(
      decoration: BoxDecoration(
        color: semantics.codeSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: semantics.codeBorder),
      ),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: IntrinsicWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, text) in lines.indexed)
                    _codeLine(i + 1, text, style, i + 1 == line),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _codeLine(int number, String text, TextStyle style, bool current) {
    return Semantics(
      label: current ? 'Current line $number' : null,
      child: Container(
        decoration: BoxDecoration(
          color: current ? AppTheme.accent.withValues(alpha: 0.22) : null,
          border: Border(
            left: BorderSide(
              color: current ? AppTheme.accent : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        padding: const EdgeInsets.only(right: 12),
        child: Row(
          children: [
            SizedBox(
              width: 32,
              child: Text(
                '$number',
                textAlign: TextAlign.right,
                style: style.copyWith(
                  color: style.color?.withValues(alpha: 0.5),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(text, style: style, softWrap: false),
          ],
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb_outline, color: theme.colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: ProseText(text, style: theme.textTheme.bodyLarge),
            ),
          ),
        ],
      ),
    );
  }
}

/// Marks something that changed since the previous step.
class _Changed extends StatelessWidget {
  const _Changed({required this.changed, required this.child});

  final bool changed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!changed) return child;
    return Semantics(
      label: 'changed',
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.accent.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.accent.withValues(alpha: 0.7)),
        ),
        child: child,
      ),
    );
  }
}

class _BindingRow extends StatelessWidget {
  const _BindingRow({
    required this.binding,
    required this.changed,
    required this.colours,
  });

  final Binding binding;
  final bool changed;
  final _ReferenceColours colours;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mono = TextStyle(
      fontFamily: 'monospace',
      fontSize: 13,
      color: theme.colorScheme.onSurface,
    );
    final ref = binding.reference;
    final Widget value;
    if (ref != null) {
      final colour = colours.of(ref);
      value = Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: colour, width: 1.5),
          color: colour.withValues(alpha: 0.12),
        ),
        child: Text(
          '→ ${colours.label(ref)}',
          style: mono.copyWith(fontWeight: FontWeight.w600),
        ),
      );
    } else if (binding.value == Binding.uninitialized) {
      value = Text(
        'not yet usable',
        style: theme.textTheme.bodySmall?.copyWith(
          fontStyle: FontStyle.italic,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      );
    } else {
      value = Text(binding.value, style: mono);
    }
    return _Changed(
      changed: changed,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 2,
          children: [
            Text(
              binding.name,
              style: mono.copyWith(color: theme.colorScheme.primary),
            ),
            value,
          ],
        ),
      ),
    );
  }
}

class _StackView extends StatelessWidget {
  const _StackView({
    required this.step,
    required this.previous,
    required this.colours,
  });

  final MachineStep step;
  final MachineStep? previous;
  final _ReferenceColours colours;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (step.stack.isEmpty) {
      return Text(
        'Empty: nothing is running.',
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      );
    }
    final before = previous?.stack ?? const <Frame>[];
    final frames = step.stack.indexed.toList().reversed;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, frame) in frames) ...[
          _frame(context, i, frame, before, top: i == step.stack.length - 1),
          const SizedBox(height: 6),
        ],
      ],
    );
  }

  Widget _frame(
    BuildContext context,
    int index,
    Frame frame,
    List<Frame> before, {
    required bool top,
  }) {
    final theme = Theme.of(context);
    final old = index < before.length && before[index].name == frame.name
        ? before[index]
        : null;
    final oldValues = {
      for (final b in old?.bindings ?? <Binding>[]) b.name: b.value,
    };
    return _Changed(
      changed: previous != null && old == null,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: top
                ? theme.colorScheme.primary
                : theme.colorScheme.outlineVariant,
            width: top ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  frame.name,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (top)
                  Text(
                    'running',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
              ],
            ),
            for (final b in frame.bindings)
              _BindingRow(
                binding: b,
                colours: colours,
                changed:
                    previous != null &&
                    old != null &&
                    oldValues[b.name] != b.value,
              ),
          ],
        ),
      ),
    );
  }
}

class _HeapView extends StatelessWidget {
  const _HeapView({
    required this.step,
    required this.previous,
    required this.colours,
  });

  final MachineStep step;
  final MachineStep? previous;
  final _ReferenceColours colours;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (step.heap.isEmpty) {
      return Text(
        'Nothing in memory yet.',
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      );
    }
    final before = {for (final o in previous?.heap ?? <HeapObject>[]) o.id: o};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final o in step.heap) ...[
          _object(context, o, before[o.id]),
          const SizedBox(height: 6),
        ],
      ],
    );
  }

  Widget _object(BuildContext context, HeapObject o, HeapObject? old) {
    final theme = Theme.of(context);
    final colour = colours.of(o.id);
    final oldValues = {
      for (final b in old?.props ?? <Binding>[]) b.name: b.value,
    };
    return _Changed(
      changed: previous != null && old == null,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border(left: BorderSide(color: colour, width: 4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              o.label,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            for (final b in o.props)
              _BindingRow(
                binding: b,
                colours: colours,
                changed:
                    previous != null &&
                    old != null &&
                    oldValues[b.name] != b.value,
              ),
          ],
        ),
      ),
    );
  }
}

class _QueuesView extends StatelessWidget {
  const _QueuesView({required this.step});

  final MachineStep step;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _queue(context, 'Microtasks (run first)', step.microtasks),
        const SizedBox(height: 8),
        _queue(context, 'Tasks', step.tasks),
      ],
    );
  }

  Widget _queue(BuildContext context, String title, List<String> items) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: theme.textTheme.labelMedium),
        const SizedBox(height: 4),
        if (items.isEmpty)
          Text(
            'Empty',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          )
        else
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final item in items)
                Chip(label: Text(item), visualDensity: VisualDensity.compact),
            ],
          ),
      ],
    );
  }
}

class _DomView extends StatelessWidget {
  const _DomView({required this.step});

  final MachineStep step;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final n in step.dom) _node(context, n),
        if (step.offPage.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(
            'Not in the page yet',
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          for (final n in step.offPage) _node(context, n),
        ],
      ],
    );
  }

  Widget _node(BuildContext context, DomNode n) {
    final theme = Theme.of(context);
    final text = n.label.startsWith('"');
    final row = Padding(
      padding: EdgeInsets.only(left: 14.0 * n.depth, top: 2, bottom: 2),
      child: Text(
        n.label,
        style: TextStyle(
          fontFamily: 'monospace',
          fontSize: 13,
          fontStyle: text ? FontStyle.italic : null,
          color: text
              ? theme.colorScheme.onSurfaceVariant
              : theme.colorScheme.onSurface,
          fontWeight: n.focus ? FontWeight.w700 : null,
        ),
      ),
    );
    if (!n.focus) return row;
    return Semantics(
      label: 'The event is here',
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.accent.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(6),
        ),
        child: row,
      ),
    );
  }
}

class _ConsoleView extends StatelessWidget {
  const _ConsoleView({required this.lines});

  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final semantics = AppTheme.semanticsOf(context);
    final style = TextStyle(
      fontFamily: 'monospace',
      fontSize: 13,
      color: semantics.codeText,
    );
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: semantics.codeSurface,
        borderRadius: BorderRadius.circular(10),
      ),
      child: lines.isEmpty
          ? Text(
              'Nothing logged yet',
              style: style.copyWith(color: style.color?.withValues(alpha: 0.6)),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [for (final l in lines) Text(l, style: style)],
            ),
    );
  }
}
