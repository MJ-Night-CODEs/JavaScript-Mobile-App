import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 're_editor_api.dart';

/// Syntax highlighting theme for a file, chosen by its extension.
CodeHighlightTheme highlightThemeFor(String path, {required bool dark}) {
  final lower = path.toLowerCase();
  final (name, mode) = lower.endsWith('.html') || lower.endsWith('.htm')
      ? ('xml', langXml)
      : lower.endsWith('.css')
      ? ('css', langCss)
      : lower.endsWith('.json')
      ? ('json', langJson)
      : ('javascript', langJavascript);
  return CodeHighlightTheme(
    languages: {name: CodeHighlightThemeMode(mode: mode)},
    theme: dark ? monokaiSublimeTheme : atomOneLightTheme,
  );
}

CodeFunctionPrompt _fn(String word, String type, [Map<String, String>? p]) =>
    CodeFunctionPrompt(word: word, type: type, parameters: p ?? const {});

CodeFieldPrompt _field(String word, String type) =>
    CodeFieldPrompt(word: word, type: type);

final _element = <CodePrompt>[
  _fn('addEventListener', 'void', {"'click'": 'type', '(event) => {}': 'fn'}),
  _fn('removeEventListener', 'void', {"'click'": 'type', 'handler': 'fn'}),
  _field('textContent', 'string'),
  _field('innerHTML', 'string'),
  _field('value', 'string'),
  _field('classList', 'DOMTokenList'),
  _field('dataset', 'DOMStringMap'),
  _field('style', 'CSSStyleDeclaration'),
  _field('children', 'HTMLCollection'),
  _field('parentElement', 'Element'),
  _fn('append', 'void', {'node': 'Node'}),
  _fn('remove', 'void'),
  _fn('querySelector', 'Element', {"'selector'": 'string'}),
  _fn('setAttribute', 'void', {"'name'": 'string', "'value'": 'string'}),
  _fn('getAttribute', 'string', {"'name'": 'string'}),
  _fn('closest', 'Element', {"'selector'": 'string'}),
  _fn('focus', 'void'),
];

final _array = <CodePrompt>[
  _fn('map', 'Array', {'(item) => item': 'fn'}),
  _fn('filter', 'Array', {'(item) => true': 'fn'}),
  _fn('reduce', 'any', {'(sum, item) => sum + item': 'fn', '0': 'initial'}),
  _fn('forEach', 'void', {'(item) => {}': 'fn'}),
  _fn('find', 'any', {'(item) => true': 'fn'}),
  _fn('some', 'boolean', {'(item) => true': 'fn'}),
  _fn('every', 'boolean', {'(item) => true': 'fn'}),
  _fn('includes', 'boolean', {'value': 'any'}),
  _fn('push', 'number', {'value': 'any'}),
  _fn('pop', 'any'),
  _fn('slice', 'Array', {'start': 'number'}),
  _fn('join', 'string', {"', '": 'separator'}),
  _fn('sort', 'Array', {'(a, b) => a - b': 'fn'}),
  _field('length', 'number'),
];

/// Autocomplete suggestions: JavaScript keywords come from the highlighter;
/// these add the browser APIs beginners use most, offered after `name.`.
final jsPromptsBuilder = DefaultCodeAutocompletePromptsBuilder(
  language: langJavascript,
  directPrompts: [
    _field('console', 'Console'),
    _field('document', 'Document'),
    _field('window', 'Window'),
    _field('localStorage', 'Storage'),
    _field('Math', 'Math'),
    _field('JSON', 'JSON'),
    _field('Promise', 'PromiseConstructor'),
    _fn('setTimeout', 'number', {'() => {}': 'fn', '1000': 'ms'}),
    _fn('setInterval', 'number', {'() => {}': 'fn', '1000': 'ms'}),
    _fn('clearTimeout', 'void', {'id': 'number'}),
    _fn('clearInterval', 'void', {'id': 'number'}),
    _fn('requestAnimationFrame', 'number', {'(time) => {}': 'fn'}),
    _fn('fetch', 'Promise<Response>', {"'./data.json'": 'url'}),
    _fn('queueMicrotask', 'void', {'() => {}': 'fn'}),
    _fn('parseInt', 'number', {'text': 'string', '10': 'radix'}),
    _fn('parseFloat', 'number', {'text': 'string'}),
  ],
  relatedPrompts: {
    'console': [
      _fn('log', 'void', {'value': 'any'}),
      _fn('info', 'void', {'value': 'any'}),
      _fn('warn', 'void', {'value': 'any'}),
      _fn('error', 'void', {'value': 'any'}),
      _fn('debug', 'void', {'value': 'any'}),
    ],
    'document': [
      _fn('querySelector', 'Element', {"'#id'": 'selector'}),
      _fn('querySelectorAll', 'NodeList', {"'.class'": 'selector'}),
      _fn('getElementById', 'Element', {"'id'": 'string'}),
      _fn('createElement', 'Element', {"'div'": 'tag'}),
      _fn('addEventListener', 'void', {
        "'DOMContentLoaded'": 'type',
        '() => {}': 'fn',
      }),
      _field('body', 'HTMLBodyElement'),
      _field('title', 'string'),
    ],
    'localStorage': [
      _fn('getItem', 'string | null', {"'key'": 'string'}),
      _fn('setItem', 'void', {"'key'": 'string', "'value'": 'string'}),
      _fn('removeItem', 'void', {"'key'": 'string'}),
      _fn('clear', 'void'),
    ],
    'Math': [
      _fn('random', 'number'),
      _fn('round', 'number', {'x': 'number'}),
      _fn('floor', 'number', {'x': 'number'}),
      _fn('ceil', 'number', {'x': 'number'}),
      _fn('max', 'number', {'a': 'number', 'b': 'number'}),
      _fn('min', 'number', {'a': 'number', 'b': 'number'}),
      _fn('abs', 'number', {'x': 'number'}),
      _field('PI', 'number'),
    ],
    'JSON': [
      _fn('stringify', 'string', {'value': 'any'}),
      _fn('parse', 'any', {'text': 'string'}),
    ],
    'Promise': [
      _fn('resolve', 'Promise', {'value': 'any'}),
      _fn('reject', 'Promise', {'error': 'Error'}),
      _fn('all', 'Promise', {'[promises]': 'Array'}),
      _fn('allSettled', 'Promise', {'[promises]': 'Array'}),
    ],
    'Object': [
      _fn('keys', 'Array', {'obj': 'object'}),
      _fn('values', 'Array', {'obj': 'object'}),
      _fn('entries', 'Array', {'obj': 'object'}),
      _fn('assign', 'object', {'target': 'object', 'source': 'object'}),
    ],
    'Array': [
      _fn('isArray', 'boolean', {'value': 'any'}),
      _fn('from', 'Array', {'items': 'Iterable'}),
    ],
    // Common variable names in beginner code.
    'button': _element,
    'el': _element,
    'element': _element,
    'input': _element,
    'form': _element,
    'list': _element,
    'items': _array,
    'scores': _array,
    'numbers': _array,
    'array': _array,
    'arr': _array,
  },
);

/// Suggestion popup shown above the keyboard while typing.
class CompletionListView extends StatefulWidget implements PreferredSizeWidget {
  const CompletionListView({
    super.key,
    required this.notifier,
    required this.onSelected,
  });

  static const double itemHeight = 40;

  final ValueNotifier<CodeAutocompleteEditingValue> notifier;
  final ValueChanged<CodeAutocompleteResult> onSelected;

  @override
  Size get preferredSize => Size(
    280,
    math.min(itemHeight * notifier.value.prompts.length, itemHeight * 4) + 2,
  );

  @override
  State<CompletionListView> createState() => _CompletionListViewState();
}

class _CompletionListViewState extends State<CompletionListView> {
  @override
  void initState() {
    super.initState();
    widget.notifier.addListener(_changed);
  }

  @override
  void dispose() {
    widget.notifier.removeListener(_changed);
    super.dispose();
  }

  void _changed() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final value = widget.notifier.value;
    final colors = Theme.of(context).colorScheme;
    return Material(
      elevation: 6,
      color: colors.surface,
      borderRadius: BorderRadius.circular(8),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints.loose(widget.preferredSize),
        child: ListView.builder(
          padding: EdgeInsets.zero,
          itemCount: value.prompts.length,
          itemExtent: CompletionListView.itemHeight,
          itemBuilder: (context, index) {
            final prompt = value.prompts[index];
            final type = switch (prompt) {
              CodeFunctionPrompt(:final type) => '() → $type',
              CodeFieldPrompt(:final type) => type,
              _ => 'keyword',
            };
            return InkWell(
              onTap: () =>
                  widget.onSelected(value.copyWith(index: index).autocomplete),
              child: Container(
                color: index == value.index ? colors.secondaryContainer : null,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        prompt.word,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      type,
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Cut / Copy / Paste / Select all bar for touch selection in the editor.
final mobileSelectionToolbar = MobileSelectionToolbarController(
  builder:
      ({
        required BuildContext context,
        required TextSelectionToolbarAnchors anchors,
        required CodeLineEditingController controller,
        required VoidCallback onDismiss,
        required VoidCallback onRefresh,
      }) {
        void act(VoidCallback action) {
          action();
          onDismiss();
        }

        final hasSelection = !controller.selection.isCollapsed;
        return AdaptiveTextSelectionToolbar.buttonItems(
          anchors: anchors,
          buttonItems: [
            if (hasSelection)
              ContextMenuButtonItem(
                type: ContextMenuButtonType.cut,
                onPressed: () => act(controller.cut),
              ),
            if (hasSelection)
              ContextMenuButtonItem(
                type: ContextMenuButtonType.copy,
                onPressed: () => act(() => controller.copy()),
              ),
            ContextMenuButtonItem(
              type: ContextMenuButtonType.paste,
              onPressed: () => act(controller.paste),
            ),
            ContextMenuButtonItem(
              type: ContextMenuButtonType.selectAll,
              onPressed: () {
                controller.selectAll();
                onRefresh();
              },
            ),
          ],
        );
      },
);
