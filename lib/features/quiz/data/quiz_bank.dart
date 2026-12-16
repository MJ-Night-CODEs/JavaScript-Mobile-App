import 'package:material_ui/material_ui.dart';

import '../domain/quiz_models.dart';

/// The quiz question bank, grouped by topic in curriculum order.
const quizTopics = <QuizTopic>[
  QuizTopic(
    id: 'values',
    title: 'Values, types & operators',
    description: 'typeof, coercion, equality and number surprises.',
    icon: Icons.data_object,
    questions: _values,
  ),
  QuizTopic(
    id: 'control',
    title: 'Control flow & loops',
    description: 'if, switch, loops, break, continue and ??.',
    icon: Icons.alt_route,
    questions: _control,
  ),
  QuizTopic(
    id: 'functions',
    title: 'Functions, scope & closures',
    description: 'Hoisting, closures, default and rest parameters.',
    icon: Icons.functions,
    questions: _functions,
  ),
  QuizTopic(
    id: 'objects',
    title: 'Objects, arrays & this',
    description: 'References, copies, destructuring and array methods.',
    icon: Icons.view_list_outlined,
    questions: _objects,
  ),
  QuizTopic(
    id: 'classes',
    title: 'Prototypes & classes',
    description: 'Inheritance, private fields, static and getters.',
    icon: Icons.account_tree_outlined,
    questions: _classes,
  ),
  QuizTopic(
    id: 'async',
    title: 'Event loop & async',
    description: 'Timers, promises, microtasks and async/await.',
    icon: Icons.sync,
    questions: _async,
  ),
  QuizTopic(
    id: 'dom',
    title: 'DOM & events',
    description: 'Selecting, changing the page and handling events.',
    icon: Icons.web,
    questions: _dom,
  ),
  QuizTopic(
    id: 'browser',
    title: 'Browser APIs & data',
    description: 'Storage, JSON, URLs, fetch and timers.',
    icon: Icons.public,
    questions: _browser,
  ),
];

List<QuizQuestion> get allQuizQuestions => [
  for (final topic in quizTopics) ...topic.questions,
];

QuizTopic? quizTopicById(String id) {
  for (final topic in quizTopics) {
    if (topic.id == id) return topic;
  }
  return null;
}

const _values = <QuizQuestion>[
  QuizQuestion(
    id: 'values-typeof-null',
    prompt: 'What does this print?',
    code: 'console.log(typeof null);',
    options: ['null', 'object', 'undefined', 'NullType'],
    answer: 1,
    explanation:
        'A bug from the first version of JavaScript that can never be fixed '
        'without breaking the web. null is a primitive, but typeof reports '
        '"object". Check for it with value === null.',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'values-float',
    prompt: 'What does this print?',
    code: 'console.log(0.1 + 0.2 === 0.3);',
    options: ['true', 'false', 'NaN', 'TypeError'],
    answer: 1,
    explanation:
        'Numbers are binary floating point, so 0.1 + 0.2 is '
        '0.30000000000000004. Compare with a tolerance: '
        'Math.abs(a - b) < Number.EPSILON.',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'values-plus-minus',
    prompt: 'What does this print?',
    code: "console.log('5' + 3, '5' - 3);",
    options: ['8 2', '53 2', '53 NaN', '8 8'],
    answer: 1,
    explanation:
        '+ joins strings when either side is a string, so you get "53". '
        'The - operator only works on numbers, so "5" is converted to 5.',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'values-typeof-nan',
    prompt: 'What does this print?',
    code: 'console.log(typeof NaN);',
    options: ['NaN', 'undefined', 'number', 'object'],
    answer: 2,
    explanation:
        'NaN ("not a number") is a special value of the number type. Test '
        'for it with Number.isNaN(value).',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'values-null-undefined',
    prompt: 'What does this print?',
    code: 'console.log(null == undefined, null === undefined);',
    options: ['true true', 'false false', 'true false', 'false true'],
    answer: 2,
    explanation:
        'Loose equality treats null and undefined as equal to each other '
        '(and to nothing else). Strict equality also compares the type, and '
        'they are different types.',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'values-falsy',
    prompt: 'Which of these values is falsy?',
    options: ["'0'", '[]', '0', "'false'"],
    answer: 2,
    explanation:
        'The falsy values are false, 0, -0, 0n, "", null, undefined and NaN. '
        'Every non-empty string (even "0" and "false") and every object '
        '(even an empty array) is truthy.',
  ),
  QuizQuestion(
    id: 'values-chained-compare',
    prompt: 'What does this print?',
    code: 'console.log(1 < 2 < 3, 3 > 2 > 1);',
    options: ['true true', 'true false', 'false true', 'false false'],
    answer: 1,
    explanation:
        'Comparisons run left to right. 3 > 2 is true, then true > 1 becomes '
        '1 > 1, which is false. Write 3 > 2 && 2 > 1 instead.',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'values-const-assign',
    prompt: 'What happens when this runs?',
    code: 'const x = 1;\nx = 2;',
    options: [
      'x becomes 2',
      'A TypeError is thrown',
      'x silently stays 1',
      'Nothing; const only matters for objects',
    ],
    answer: 1,
    explanation:
        'const creates a binding that cannot be reassigned, so the assignment '
        'throws "TypeError: Assignment to constant variable". The value of a '
        'const object can still be changed: const fixes the binding, not the '
        'object.',
  ),
  QuizQuestion(
    id: 'values-number-parse',
    prompt: 'What does this print?',
    code: "console.log(Number(''), Number(' 12 '), Number('12px'));",
    options: ['NaN 12 12', '0 12 NaN', '0 NaN NaN', 'NaN NaN 12'],
    answer: 1,
    explanation:
        'Number() trims spaces, turns an empty string into 0 and rejects any '
        'extra characters. parseInt("12px") would return 12.',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'values-template',
    prompt: 'What does this print?',
    code: r'console.log(`${1 + 1}` + 1);',
    options: ['3', '21', '11', '2 1'],
    answer: 1,
    explanation:
        'The template literal evaluates 1 + 1 and produces the string "2"; '
        'adding 1 to a string joins it, giving "21".',
    kind: QuizKind.output,
  ),
];

const _control = <QuizQuestion>[
  QuizQuestion(
    id: 'control-continue',
    prompt: 'What does this print?',
    code:
        'let total = 0;\n'
        'for (let i = 1; i <= 4; i++) {\n'
        '  if (i === 3) continue;\n'
        '  total += i;\n'
        '}\n'
        'console.log(total);',
    options: ['10', '7', '6', '3'],
    answer: 1,
    explanation:
        'continue skips the rest of one iteration, so 3 is never added: '
        '1 + 2 + 4 = 7.',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'control-break',
    prompt: 'What does this print?',
    code:
        'for (const n of [1, 2, 3]) {\n'
        '  if (n === 2) break;\n'
        '  console.log(n);\n'
        '}',
    options: ['1', '1\n2', '1\n3', '1\n2\n3'],
    answer: 0,
    explanation: 'break leaves the loop completely the first time n is 2.',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'control-switch-fallthrough',
    prompt: 'What does this print?',
    code:
        'const day = 2;\n'
        'switch (day) {\n'
        "  case 1: console.log('one');\n"
        "  case 2: console.log('two');\n"
        "  case 3: console.log('three'); break;\n"
        "  default: console.log('other');\n"
        '}',
    options: ['two', 'two\nthree', 'two\nthree\nother', 'one\ntwo\nthree'],
    answer: 1,
    explanation:
        'Without break, execution "falls through" into the next case until a '
        'break (or the end). It starts at case 2 and stops after case 3.',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'control-nullish',
    prompt: 'What does this print?',
    code: "console.log(null ?? 'default', 0 ?? 'default', 0 || 'default');",
    options: [
      'default default default',
      'default 0 default',
      'null 0 0',
      'default 0 0',
    ],
    answer: 1,
    explanation:
        '?? only replaces null and undefined, so 0 is kept. || replaces every '
        'falsy value, including 0. Use ?? for defaults when 0 or "" are valid.',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'control-do-while',
    prompt: 'What does this print?',
    code:
        'let i = 0;\n'
        'do {\n'
        '  i++;\n'
        '} while (i < 0);\n'
        'console.log(i);',
    options: ['0', '1', 'Infinite loop', '-1'],
    answer: 1,
    explanation:
        'A do...while body always runs once before the condition is checked.',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'control-for-in-keys',
    prompt: 'What does this print?',
    code:
        "const letters = ['a', 'b'];\n"
        'for (const key in letters) {\n'
        '  console.log(typeof key);\n'
        '}',
    options: ['number\nnumber', 'string\nstring', 'a\nb', 'object'],
    answer: 1,
    explanation:
        'for...in walks property names, and property names are strings ("0", '
        '"1"). Use for...of to loop over the values of an array.',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'control-ternary',
    prompt: 'What does this print?',
    code:
        'const n = 7;\n'
        "console.log(n % 2 === 0 ? 'even' : 'odd');",
    options: ['even', 'odd', 'true', '1'],
    answer: 1,
    explanation:
        '7 % 2 is the remainder of 7 / 2, which is 1, so the condition is false '
        'and the ternary returns the value after the colon.',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'control-best-loop',
    prompt: 'Which loop reads the values of an array most directly?',
    options: ['for...in', 'for...of', 'while (true)', 'switch'],
    answer: 1,
    explanation:
        'for...of iterates the values of any iterable: arrays, strings, Maps '
        'and Sets. for...in is meant for the keys of plain objects.',
  ),
  QuizQuestion(
    id: 'control-map-filter',
    prompt: 'What does this print?',
    code:
        "console.log([1, 2, 3].map(n => n * 2).filter(n => n > 2).join(','));",
    options: ['2,4,6', '4,6', '3', '6'],
    answer: 1,
    explanation:
        'map doubles every value ([2, 4, 6]), then filter keeps the values '
        'greater than 2 ([4, 6]).',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'control-block-scope',
    prompt: 'What does this print?',
    code:
        'const x = 5;\n'
        'if (x > 3) {\n'
        '  const x = 1;\n'
        '}\n'
        'console.log(x);',
    options: ['1', '5', 'ReferenceError', 'TypeError'],
    answer: 1,
    explanation:
        'const and let are block scoped: the inner x is a different variable '
        'that only exists between the braces.',
    kind: QuizKind.output,
  ),
];

const _functions = <QuizQuestion>[
  QuizQuestion(
    id: 'functions-counter',
    prompt: 'What does this print?',
    code:
        'function makeCounter() {\n'
        '  let count = 0;\n'
        '  return () => ++count;\n'
        '}\n'
        'const next = makeCounter();\n'
        'next();\n'
        'next();\n'
        'console.log(next());',
    options: ['1', '2', '3', 'undefined'],
    answer: 2,
    explanation:
        'The returned arrow function is a closure: it keeps the count variable '
        'of the call that created it alive, so each call adds one.',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'functions-var-loop',
    prompt: 'What does this print?',
    code:
        'for (var i = 0; i < 3; i++) {\n  setTimeout(() => console.log(i));\n}',
    options: ['0\n1\n2', '3\n3\n3', '2\n2\n2', 'undefined'],
    answer: 1,
    explanation:
        'var creates one variable for the whole function, and the timers run '
        'after the loop has finished, when i is already 3.',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'functions-let-loop',
    prompt: 'What does this print?',
    code:
        'for (let i = 0; i < 3; i++) {\n  setTimeout(() => console.log(i));\n}',
    options: ['0\n1\n2', '3\n3\n3', '1\n2\n3', '0\n0\n0'],
    answer: 0,
    explanation:
        'let creates a fresh binding for every iteration, so each timer closes '
        'over its own i.',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'functions-hoisted-declaration',
    prompt: 'What does this print?',
    code: 'console.log(typeof greet);\nfunction greet() {}',
    options: ['undefined', 'function', 'ReferenceError', 'object'],
    answer: 1,
    explanation:
        'Function declarations are hoisted with their body, so they can be '
        'used before the line where they are written.',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'functions-hoisted-var',
    prompt: 'What does this print?',
    code: 'console.log(score);\nvar score = 5;',
    options: ['5', 'undefined', 'ReferenceError', 'null'],
    answer: 1,
    explanation:
        'The var declaration is hoisted and starts as undefined; the '
        'assignment of 5 only happens when its line runs.',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'functions-tdz',
    prompt: 'What happens when this runs?',
    code: 'console.log(level);\nlet level = 5;',
    options: [
      'It prints undefined',
      'It prints 5',
      'A ReferenceError is thrown',
      'It prints null',
    ],
    answer: 2,
    explanation:
        'let and const are hoisted too, but they stay in the "temporal dead '
        'zone" until their declaration runs. Reading them earlier throws '
        '"Cannot access \'level\' before initialization".',
  ),
  QuizQuestion(
    id: 'functions-default-params',
    prompt: 'What does this print?',
    code:
        "function greet(name = 'friend') {\n"
        "  return 'Hi ' + name;\n"
        '}\n'
        'console.log(greet(undefined), greet(null));',
    options: [
      'Hi friend Hi friend',
      'Hi friend Hi null',
      'Hi undefined Hi null',
      'Hi null Hi null',
    ],
    answer: 1,
    explanation:
        'A default value is used only when the argument is missing or '
        'undefined. null is a real value, so it is kept.',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'functions-rest',
    prompt: 'What does this print?',
    code:
        'function sum(...nums) {\n'
        '  return nums.reduce((a, b) => a + b, 0);\n'
        '}\n'
        'console.log(sum(1, 2, 3), sum());',
    options: ['6 0', '6 undefined', '6 NaN', '123 0'],
    answer: 0,
    explanation:
        'Rest parameters collect the arguments into a real array; with no '
        'arguments it is empty, and reduce returns its starting value 0.',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'functions-lexical-scope',
    prompt: 'What does this print?',
    code:
        "let place = 'outer';\n"
        'function show() {\n'
        '  console.log(place);\n'
        '}\n'
        'function run() {\n'
        "  let place = 'inner';\n"
        '  show();\n'
        '}\n'
        'run();',
    options: ['inner', 'outer', 'undefined', 'ReferenceError'],
    answer: 1,
    explanation:
        'Scope is lexical: show sees the variables around where it was '
        'written, not around where it was called.',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'functions-higher-order',
    prompt: 'What does this print?',
    code:
        'const twice = (f) => (x) => f(f(x));\n'
        'console.log(twice((n) => n + 3)(1));',
    options: ['4', '7', '6', '1'],
    answer: 1,
    explanation:
        'twice returns a function that applies f two times: 1 + 3 = 4, then '
        '4 + 3 = 7.',
    kind: QuizKind.output,
  ),
];

const _objects = <QuizQuestion>[
  QuizQuestion(
    id: 'objects-reference',
    prompt: 'What does this print?',
    code:
        'const a = { n: 1 };\n'
        'const b = a;\n'
        'b.n = 2;\n'
        'console.log(a.n);',
    options: ['1', '2', 'undefined', 'TypeError'],
    answer: 1,
    explanation:
        'Objects are stored by reference. a and b point to the same object, '
        'so a change through b is visible through a.',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'objects-shallow-copy',
    prompt: 'What does this print?',
    code:
        'const a = { inner: { n: 1 } };\n'
        'const b = { ...a };\n'
        'b.inner.n = 2;\n'
        'console.log(a.inner.n);',
    options: ['1', '2', 'undefined', 'TypeError'],
    answer: 1,
    explanation:
        'Spread makes a shallow copy: b is a new object, but b.inner is the '
        'same nested object. Use structuredClone(a) for a deep copy.',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'objects-equality',
    prompt: 'What does this print?',
    code: "console.log({} === {}, [1] == '1');",
    options: ['true true', 'false true', 'false false', 'true false'],
    answer: 1,
    explanation:
        'Two object literals are two different objects, so === is false. With '
        '==, the array is converted to the string "1" before comparing.',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'objects-this-detached',
    prompt: 'What does this print?',
    code:
        'const user = {\n'
        "  name: 'Ada',\n"
        '  isUser() {\n'
        '    return this === user;\n'
        '  },\n'
        '};\n'
        'const check = user.isUser;\n'
        'console.log(user.isUser(), check());',
    options: ['true true', 'true false', 'false false', 'TypeError'],
    answer: 1,
    explanation:
        'this is decided by how a function is called. user.isUser() sets this '
        'to user; a plain call check() does not, so this is undefined (strict '
        'mode) or the global object.',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'objects-arrow-this',
    prompt: 'What does this print?',
    code:
        'const timer = {\n'
        '  seconds: 5,\n'
        '  read() {\n'
        '    return [1].map(() => this.seconds)[0];\n'
        '  },\n'
        '};\n'
        'console.log(timer.read());',
    options: ['5', 'undefined', '1', 'TypeError'],
    answer: 0,
    explanation:
        'Arrow functions have no this of their own; they use the this of the '
        'surrounding method, which is timer.',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'objects-destructuring',
    prompt: 'What does this print?',
    code:
        'const { a, b = 2, ...rest } = { a: 1, c: 3, d: 4 };\n'
        "console.log(a, b, Object.keys(rest).join(','));",
    options: ['1 2 c,d', '1 undefined c,d', '1 2 a,c,d', '1 2 3,4'],
    answer: 0,
    explanation:
        'Destructuring picks a, uses the default 2 because b is missing, and '
        '...rest collects the remaining properties c and d.',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'objects-default-sort',
    prompt: 'What does this print?',
    code:
        'const nums = [3, 1, 10, 2];\n'
        'nums.sort();\n'
        "console.log(nums.join(','));",
    options: ['1,2,3,10', '1,10,2,3', '10,3,2,1', '3,1,10,2'],
    answer: 1,
    explanation:
        'Without a compare function, sort compares values as strings, and '
        '"10" comes before "2". Sort numbers with nums.sort((a, b) => a - b).',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'objects-reduce-string',
    prompt: 'What does this print?',
    code: "console.log([1, 2, 3].reduce((acc, n) => acc + n, ''));",
    options: ['6', '123', '0123', 'NaN'],
    answer: 1,
    explanation:
        'The starting value is an empty string, so + joins: "" + 1 + 2 + 3 '
        'gives "123".',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'objects-optional-chaining',
    prompt: 'What does this print?',
    code:
        'const user = { profile: null };\n'
        "console.log(user.profile?.name ?? 'anonymous');",
    options: ['null', 'undefined', 'anonymous', 'TypeError'],
    answer: 2,
    explanation:
        '?. stops and returns undefined when profile is null, instead of '
        'throwing, and ?? then supplies the default.',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'objects-array-length',
    prompt: 'What does this print?',
    code:
        'const arr = [1, 2, 3];\n'
        'arr.length = 1;\n'
        "console.log(arr.join(','), arr.length);",
    options: ['1,2,3 1', '1 1', '1,2,3 3', '1 3'],
    answer: 1,
    explanation:
        'Setting length shorter removes the elements past the new length.',
    kind: QuizKind.output,
  ),
];

const _classes = <QuizQuestion>[
  QuizQuestion(
    id: 'classes-super',
    prompt: 'What does this print?',
    code:
        'class Animal {\n'
        "  speak() { return 'generic'; }\n"
        '}\n'
        'class Dog extends Animal {\n'
        "  speak() { return 'woof + ' + super.speak(); }\n"
        '}\n'
        'console.log(new Dog().speak());',
    options: ['woof', 'generic', 'woof + generic', 'TypeError'],
    answer: 2,
    explanation:
        'Dog overrides speak, and super.speak() calls the version from the '
        'parent class.',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'classes-prototype-method',
    prompt: 'What does this print?',
    code:
        'function Person(name) {\n'
        '  this.name = name;\n'
        '}\n'
        'Person.prototype.hi = function () {\n'
        "  return 'hi ' + this.name;\n"
        '};\n'
        "const p = new Person('Lin');\n"
        "console.log(p.hi(), p.hasOwnProperty('hi'));",
    options: ['hi Lin true', 'hi Lin false', 'hi undefined false', 'TypeError'],
    answer: 1,
    explanation:
        'hi lives once on Person.prototype and is shared by every person; p '
        'finds it through its prototype chain, so it is not an own property.',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'classes-typeof-class',
    prompt: 'What does this print?',
    code: 'console.log(typeof class {});',
    options: ['class', 'object', 'function', 'undefined'],
    answer: 2,
    explanation:
        'A class is a special kind of constructor function; the class syntax '
        'is a clearer way to write prototype-based code.',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'classes-private-field',
    prompt: 'What does this print?',
    code:
        'class Counter {\n'
        '  #count = 0;\n'
        '  inc() { return ++this.#count; }\n'
        '}\n'
        'const c = new Counter();\n'
        'c.inc();\n'
        "console.log(c.inc(), 'count' in c);",
    options: ['2 false', '2 true', '1 false', 'SyntaxError'],
    answer: 0,
    explanation:
        '#count is a private field: code outside the class cannot read it, and '
        'it is not a normal property called "count".',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'classes-static',
    prompt: 'What does this print?',
    code:
        'class MathUtil {\n'
        '  static square(n) { return n * n; }\n'
        '}\n'
        'console.log(MathUtil.square(4), typeof new MathUtil().square);',
    options: ['16 function', '16 undefined', '8 undefined', 'TypeError'],
    answer: 1,
    explanation:
        'Static methods belong to the class itself, not to its instances.',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'classes-object-create',
    prompt: 'What does this print?',
    code:
        "const base = { greet() { return 'hello'; } };\n"
        'const child = Object.create(base);\n'
        'console.log(child.greet(), Object.getPrototypeOf(child) === base);',
    options: ['hello true', 'hello false', 'undefined true', 'TypeError'],
    answer: 0,
    explanation:
        'Object.create makes a new, empty object whose prototype is base, so '
        'child inherits greet.',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'classes-instanceof',
    prompt: 'What does this print?',
    code:
        'class A {}\n'
        'class B extends A {}\n'
        'const b = new B();\n'
        'console.log(b instanceof A, b instanceof B, b.constructor.name);',
    options: ['true true B', 'false true B', 'true true A', 'true false B'],
    answer: 0,
    explanation:
        'instanceof checks the whole prototype chain, so a B is also an A.',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'classes-getter',
    prompt: 'What does this print?',
    code:
        'class Temperature {\n'
        '  constructor(celsius) { this.celsius = celsius; }\n'
        '  get fahrenheit() { return this.celsius * 9 / 5 + 32; }\n'
        '}\n'
        'console.log(new Temperature(100).fahrenheit);',
    options: ['212', '100', 'undefined', 'function'],
    answer: 0,
    explanation:
        'A getter runs when the property is read, without parentheses: '
        '100 * 9 / 5 + 32 = 212.',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'classes-lookup',
    prompt:
        'An object does not have a property you read. Where does JavaScript '
        'look next?',
    options: [
      'In the global scope',
      'Along the object\'s prototype chain',
      'In the function that created the object',
      'Nowhere; it throws an error',
    ],
    answer: 1,
    explanation:
        'Property lookup walks the prototype chain until the property is found '
        'or the chain ends at null, in which case the result is undefined.',
  ),
  QuizQuestion(
    id: 'classes-without-new',
    prompt: 'What happens when this runs?',
    code: 'class Car {}\nconst car = Car();',
    options: [
      'car is undefined',
      'car is a new Car',
      'A TypeError is thrown',
      'car is the Car class',
    ],
    answer: 2,
    explanation:
        'Class constructors must be called with new: "Class constructor Car '
        'cannot be invoked without \'new\'".',
  ),
];

const _async = <QuizQuestion>[
  QuizQuestion(
    id: 'async-order',
    prompt: 'What does this print?',
    code:
        "console.log('A');\n"
        "setTimeout(() => console.log('B'), 0);\n"
        "Promise.resolve().then(() => console.log('C'));\n"
        "console.log('D');",
    options: ['A\nB\nC\nD', 'A\nD\nB\nC', 'A\nD\nC\nB', 'A\nC\nD\nB'],
    answer: 2,
    explanation:
        'Synchronous code runs first (A, D). Then all microtasks (promise '
        'callbacks, C) run before the next task, the timer (B).',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'async-returns-promise',
    prompt: 'What does this print?',
    code:
        'async function getOne() { return 1; }\n'
        'console.log(typeof getOne(), getOne() instanceof Promise);',
    options: ['number false', 'object true', 'promise true', 'number true'],
    answer: 1,
    explanation:
        'An async function always returns a promise; its return value becomes '
        'the promise\'s result.',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'async-await-pause',
    prompt: 'What does this print?',
    code:
        'async function run() {\n'
        '  console.log(1);\n'
        '  await null;\n'
        '  console.log(2);\n'
        '}\n'
        'run();\n'
        'console.log(3);',
    options: ['1\n2\n3', '1\n3\n2', '3\n1\n2', '1\n3'],
    answer: 1,
    explanation:
        'An async function runs synchronously until its first await. The rest '
        'is resumed as a microtask, after the current code (which logs 3).',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'async-all',
    prompt: 'What does this print?',
    code:
        'Promise.all([\n'
        '  1,\n'
        '  Promise.resolve(2),\n'
        '  new Promise((resolve) => setTimeout(() => resolve(3), 10)),\n'
        "]).then((values) => console.log(values.join('+')));",
    options: ['1+2+3', '3+2+1', '6', '1+2'],
    answer: 0,
    explanation:
        'Promise.all waits for every value and keeps the input order, no '
        'matter which finishes first. Plain values count as resolved.',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'async-all-settled',
    prompt: 'What does this print?',
    code:
        'Promise.allSettled([\n'
        "  Promise.reject(new Error('x')),\n"
        '  Promise.resolve(1),\n'
        "]).then((results) => console.log(results.map((r) => r.status).join(',')));",
    options: [
      'rejected,fulfilled',
      'Error: x',
      'fulfilled,fulfilled',
      'rejected',
    ],
    answer: 0,
    explanation:
        'allSettled never rejects: it waits for every promise and reports '
        'each outcome. Promise.all would reject as soon as one promise fails.',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'async-chain-catch',
    prompt: 'What does this print?',
    code:
        'Promise.resolve(1)\n'
        '  .then((x) => x + 1)\n'
        "  .then((x) => { throw new Error('boom ' + x); })\n"
        '  .catch((e) => console.log(e.message))\n'
        "  .then(() => console.log('done'));",
    options: ['boom 2\ndone', 'boom 1\ndone', 'boom 2', 'done'],
    answer: 0,
    explanation:
        'The error skips to the nearest catch. A catch that returns normally '
        'gives back a fulfilled promise, so the chain continues with "done".',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'async-microtask',
    prompt: 'What does this print?',
    code:
        "setTimeout(() => console.log('timeout'));\n"
        "queueMicrotask(() => console.log('micro'));\n"
        "console.log('sync');",
    options: [
      'timeout\nmicro\nsync',
      'sync\ntimeout\nmicro',
      'sync\nmicro\ntimeout',
      'micro\nsync\ntimeout',
    ],
    answer: 2,
    explanation:
        'Current code first, then the microtask queue is emptied, then the '
        'next task (the timer) runs.',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'async-await-meaning',
    prompt: 'What does await do inside an async function?',
    options: [
      'Freezes the whole page until the promise settles',
      'Pauses only that function until the promise settles',
      'Runs the promise again',
      'Turns the promise into a callback',
    ],
    answer: 1,
    explanation:
        'await suspends the async function and returns control to the event '
        'loop, so the page stays responsive. The function resumes with the '
        'result, or throws if the promise rejected.',
  ),
  QuizQuestion(
    id: 'async-try-catch',
    prompt: 'What does this print?',
    code:
        'async function load() {\n'
        '  try {\n'
        "    await Promise.reject(new Error('offline'));\n"
        '  } catch (error) {\n'
        "    return 'fallback: ' + error.message;\n"
        '  }\n'
        '}\n'
        'load().then(console.log);',
    options: [
      'fallback: offline',
      'Error: offline',
      'undefined',
      'Uncaught (in promise) Error',
    ],
    answer: 0,
    explanation:
        'Awaiting a rejected promise throws inside the async function, so a '
        'normal try/catch handles it.',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'async-parallel',
    prompt:
        'loadUser() and loadPosts() are independent requests. Which line runs '
        'them at the same time?',
    options: [
      'await loadUser(); await loadPosts();',
      'await Promise.all([loadUser(), loadPosts()]);',
      'loadUser().then(loadPosts);',
      'await (loadUser() && loadPosts());',
    ],
    answer: 1,
    explanation:
        'Calling both functions before awaiting starts both requests at once; '
        'Promise.all waits for both. Two awaits in a row wait for the first '
        'request before starting the second.',
  ),
];

const _dom = <QuizQuestion>[
  QuizQuestion(
    id: 'dom-query-selector',
    prompt: 'Which call returns the first element that matches a CSS selector?',
    options: [
      "document.getElementsByClassName('.card')",
      "document.querySelector('.card')",
      "document.querySelectorAll('.card')",
      "document.find('.card')",
    ],
    answer: 1,
    explanation:
        'querySelector returns the first match or null. querySelectorAll '
        'returns all matches, and getElementsByClassName takes a class name '
        'without the dot.',
  ),
  QuizQuestion(
    id: 'dom-text-content',
    prompt: 'Which property is safe for putting text a user typed on the page?',
    options: ['innerHTML', 'outerHTML', 'textContent', 'insertAdjacentHTML'],
    answer: 2,
    explanation:
        'textContent always inserts plain text. innerHTML parses HTML, so '
        'typed text like <img onerror=...> could run code (cross-site '
        'scripting).',
  ),
  QuizQuestion(
    id: 'dom-node-list',
    prompt: "What does document.querySelectorAll('li') return?",
    options: [
      'An Array',
      'A live HTMLCollection',
      'A static NodeList',
      'The first <li>',
    ],
    answer: 2,
    explanation:
        'A static NodeList: it does not update when the page changes. It has '
        'forEach; use Array.from(list) for map and filter.',
  ),
  QuizQuestion(
    id: 'dom-bubbling-order',
    prompt:
        'A <button> inside a <div> both have click listeners. In which order '
        'do they run when the button is clicked?',
    options: [
      'The div, then the button',
      'The button, then the div',
      'Only the button',
      'In a random order',
    ],
    answer: 1,
    explanation:
        'Events bubble: the target\'s listeners run first, then each ancestor '
        'up to the document. Pass { capture: true } to listen on the way down '
        'instead.',
  ),
  QuizQuestion(
    id: 'dom-prevent-default',
    prompt: 'What does event.preventDefault() do in a form\'s submit listener?',
    options: [
      'Stops other listeners from running',
      'Stops the browser from submitting the form and reloading the page',
      'Clears every input',
      'Removes the listener',
    ],
    answer: 1,
    explanation:
        'preventDefault cancels the browser\'s built-in action for the event, '
        'so your code can validate and send the data itself.',
  ),
  QuizQuestion(
    id: 'dom-stop-propagation',
    prompt: 'What does event.stopPropagation() do?',
    options: [
      'Cancels the browser\'s default action',
      'Stops the event from reaching ancestor elements',
      'Removes the element',
      'Stops all future events',
    ],
    answer: 1,
    explanation:
        'It stops bubbling (or capturing) at the current element. It does not '
        'cancel the default action; that is preventDefault.',
  ),
  QuizQuestion(
    id: 'dom-delegation',
    prompt:
        'Why put one click listener on a <ul> instead of one on every <li>?',
    options: [
      'Listeners on <li> elements are not allowed',
      'It also works for items added later and uses fewer listeners',
      'It makes clicks faster to register',
      'It stops events from bubbling',
    ],
    answer: 1,
    explanation:
        'Event delegation relies on bubbling: the list\'s listener checks '
        'event.target.closest(\'li\') to find which item was clicked, even for '
        'items created after the listener was added.',
  ),
  QuizQuestion(
    id: 'dom-class-toggle',
    prompt: "What does element.classList.toggle('dark') do?",
    options: [
      'Always adds the class',
      'Adds the class if missing, removes it if present',
      'Replaces every class with "dark"',
      'Returns the class names as a string',
    ],
    answer: 1,
    explanation:
        'toggle flips the class and returns true if it is now present. It is '
        'the usual way to switch themes and open/closed states.',
  ),
  QuizQuestion(
    id: 'dom-content-loaded',
    prompt: 'When does the DOMContentLoaded event fire?',
    options: [
      'After every image has loaded',
      'When the HTML has been parsed, without waiting for images',
      'When the user first clicks',
      'Before the HTML is downloaded',
    ],
    answer: 1,
    explanation:
        'DOMContentLoaded fires once the DOM tree is ready. The load event '
        'waits for images, stylesheets and other resources too.',
  ),
  QuizQuestion(
    id: 'dom-create-element',
    prompt: 'Which code adds a new paragraph saying "Hi" to the page?',
    options: [
      "document.body.add('<p>Hi</p>');",
      "const p = document.createElement('p'); p.textContent = 'Hi'; document.body.append(p);",
      "document.createElement('<p>Hi</p>');",
      "new Paragraph('Hi').show();",
    ],
    answer: 1,
    explanation:
        'createElement makes a detached element; it appears only after you '
        'insert it with append, prepend, before or after.',
  ),
];

const _browser = <QuizQuestion>[
  QuizQuestion(
    id: 'browser-storage-strings',
    prompt:
        "After localStorage.setItem('n', 5), what type does "
        "localStorage.getItem('n') return?",
    options: ['number', 'string', 'object', 'undefined'],
    answer: 1,
    explanation:
        'Web Storage only stores strings: 5 becomes "5". Store objects with '
        'JSON.stringify and read them back with JSON.parse.',
  ),
  QuizQuestion(
    id: 'browser-json-date',
    prompt: 'What does this print?',
    code:
        'const data = { when: new Date(0) };\n'
        'const copy = JSON.parse(JSON.stringify(data));\n'
        'console.log(typeof copy.when);',
    options: ['object', 'string', 'number', 'undefined'],
    answer: 1,
    explanation:
        'JSON has no date type, so dates are written as ISO strings and come '
        'back as strings. Rebuild them with new Date(copy.when).',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'browser-session-storage',
    prompt: 'How is sessionStorage different from localStorage?',
    options: [
      'It is shared with every website',
      'It is cleared when the tab is closed',
      'It can store objects directly',
      'It is sent to the server with each request',
    ],
    answer: 1,
    explanation:
        'Both store strings per origin; sessionStorage lasts only for that '
        'tab\'s session, localStorage stays until it is cleared.',
  ),
  QuizQuestion(
    id: 'browser-json-drops',
    prompt: 'What does this print?',
    code: 'console.log(JSON.stringify({ a: undefined, b: () => 1, c: 3 }));',
    options: [
      '{"a":undefined,"b":"() => 1","c":3}',
      '{"c":3}',
      '{"a":null,"b":null,"c":3}',
      'TypeError',
    ],
    answer: 1,
    explanation:
        'JSON cannot represent undefined or functions, so those properties '
        'are left out of objects (inside arrays they become null).',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'browser-fetch-reject',
    prompt: 'When does the promise from fetch() reject?',
    options: [
      'On any status other than 200',
      'Only when the request fails, for example offline or blocked',
      'On 404 only',
      'Never',
    ],
    answer: 1,
    explanation:
        'A 404 or 500 response still resolves; check response.ok (status '
        '200–299) yourself and throw if it is false.',
  ),
  QuizQuestion(
    id: 'browser-url-params',
    prompt: 'What does this print?',
    code:
        "const url = new URL('https://shop.example/items?id=7&sort=asc');\n"
        "console.log(url.searchParams.get('sort'), url.pathname);",
    options: ['asc /items', 'sort=asc items', 'asc items?id=7', 'null /items'],
    answer: 0,
    explanation:
        'URL parses an address into parts; searchParams reads query values '
        'without any manual string splitting.',
    kind: QuizKind.output,
  ),
  QuizQuestion(
    id: 'browser-clear-interval',
    prompt: 'const id = setInterval(tick, 1000); How do you stop it?',
    options: [
      'clearTimeout(tick)',
      'clearInterval(id)',
      'id.stop()',
      'setInterval(null)',
    ],
    answer: 1,
    explanation:
        'setInterval returns an id; pass it to clearInterval. Forgetting this '
        'keeps the timer running forever.',
  ),
  QuizQuestion(
    id: 'browser-raf',
    prompt: 'What is requestAnimationFrame for?',
    options: [
      'Loading images faster',
      'Running a callback just before the next repaint, for smooth animation',
      'Delaying code by exactly 16 ms',
      'Playing videos',
    ],
    answer: 1,
    explanation:
        'The browser calls it in step with the screen\'s refresh rate and '
        'pauses it in background tabs, which saves battery.',
  ),
  QuizQuestion(
    id: 'browser-httponly',
    prompt: 'Which cookie attribute hides a cookie from document.cookie?',
    options: ['Secure', 'HttpOnly', 'SameSite=Lax', 'Max-Age'],
    answer: 1,
    explanation:
        'HttpOnly cookies are sent to the server but cannot be read by '
        'scripts, which protects session cookies from cross-site scripting.',
  ),
  QuizQuestion(
    id: 'browser-intersection-observer',
    prompt: 'What does IntersectionObserver tell you?',
    options: [
      'When two elements overlap on screen',
      'When an element enters or leaves the visible area',
      'When the window is resized',
      'When the network changes',
    ],
    answer: 1,
    explanation:
        'It is the efficient way to lazy-load images or start animations as '
        'the user scrolls, without listening to every scroll event.',
  ),
];
