import '../../domain/curriculum_models.dart';

/// Level 1, Module 2: Bindings (`var`, `let`, `const`) & Value Types.
final CurriculumModule level1Module2 = CurriculumModule(
  id: 'l1_m2_bindings_types',
  level: CurriculumLevel.level1Foundations,
  title: 'Module 2: Variables, Primitives & References',
  description:
      'Why `const` and `let` replaced `var`, and how primitive values differ from shared object references in memory.',
  lessons: [
    Lesson(
      id: 'l1_variables_bindings',
      contentVersion: 1,
      level: CurriculumLevel.level1Foundations,
      moduleId: 'l1_m2_bindings_types',
      moduleTitle: 'Module 2: Variables, Primitives & References',
      orderIndex: 3,
      title: 'var, let & const: Bindings vs Mutation',
      subtitle: 'Block scope, reassignment, and why const objects can still mutate',
      estimatedMinutes: 9,
      prerequisiteLessonIds: const ['l1_syntax_statements'],
      keyTerms: const {
        'Binding':
            'A named link between an identifier (like `score`) and a value or reference in memory.',
        'Reassignment':
            'Pointing a variable name to a brand-new value (`x = 20`). Forbidden for `const`.',
        'Mutation':
            'Changing the contents inside an existing object or array (`user.name = "Sam"`). Allowed for `const`.',
        'Block Scope':
            'Visibility confined inside `{ ... }` braces (`if`, `for`, `{}`). Applies to `let` and `const`, NOT `var`.',
      },
      introduction:
          'Variables in JavaScript are bindings—labels pointing to values in memory. '
          'Modern JavaScript gives you `const` (cannot be reassigned) and `let` (can be reassigned), both scoped to `{ ... }` blocks. '
          'Legacy `var` ignores block boundaries like `if` and `for`, leaking into the enclosing function or global scope.',
      problemSolved:
          '`let` and `const` prevent accidental variable leaks out of `if`/`for` blocks and prevent silent re-declarations of the same name in the same scope.',
      whyJsNeedsIt:
          'Keeping `var` behavior unchanged preserves older websites, while adding `const`/`let` lets developers express intent clearly and catch bugs earlier.',
      commonMisunderstandings: const [
        'Thinking `const` makes an object or array immutable (`const arr = [1]; arr.push(2);` IS valid!).',
        'Thinking `var` inside an `if (false) { var x = 1; }` stays inside the `if` block—it leaks out as `undefined`.',
      ],
      mentalModel: const MentalModelDiagram(
        title: 'Reassignment vs Mutation',
        caption: '`const` locks the arrow from name -> box, not what is inside the box.',
        asciiOrSteps: '''
const user = { name: "Ada" };

  [user] ===(locked)===> { name: "Ada" }
                              |
  user.name = "Grace"  -------+--> edits property inside same object (ALLOWED)
  user = { name: "B" } ----------> tries to move arrow to new object (TypeError!)''',
        connections:
            'In Level 2 you will inspect how `let`/`const` also create a Temporal Dead Zone before initialization.',
      ),
      demoCode: '''
const scores = [10, 20];
scores.push(30); // Mutates array contents (allowed)
console.log('scores:', scores);

let total = 0;
total = 60; // Reassignment (allowed for let)
console.log('total:', total);

if (true) {
  var leaked = 'I escaped the if-block';
  let stayed = 'I stayed inside';
  console.log('inside:', stayed);
}
console.log('outside var:', leaked);''',
      demoLineNotes: const [
        CodeLineNote(
          lineLabel: 'Lines 1–2',
          explanation:
              '`scores` still points to the same array; `.push(30)` modifies the array’s elements.',
        ),
        CodeLineNote(
          lineLabel: 'Lines 5–6',
          explanation: '`let` allows changing which number `total` points to.',
        ),
        CodeLineNote(
          lineLabel: 'Lines 9–14',
          explanation:
              '`var leaked` ignores `{}` block boundaries and remains accessible outside `if`; `let stayed` would throw `ReferenceError` outside.',
        ),
      ],
      demoExpectedOutput: '''
scores: [10, 20, 30]
total: 60
inside: I stayed inside
outside var: I escaped the if-block''',
      demoWhyItOccurs:
          '`const` protects the binding reference, not deep object contents. `var` is function-scoped (or global), whereas `let` is block-scoped.',
      prediction: const PredictionPrompt(
        question: 'What do you expect this code to do?',
        code: '''
const settings = { dark: false };
settings.dark = true;
console.log(settings.dark);''',
        options: [
          'Throws TypeError: Assignment to constant variable',
          'Logs false (mutation silently ignored)',
          'Logs true',
          'Throws SyntaxError',
        ],
        correctIndex: 2,
        whyItOccurs:
            '`settings` was not reassigned (`settings = ...`). Only its `.dark` property was mutated on the existing object, so it logs `true`.',
        wrongOptionFeedback: {
          0: 'TypeError only happens if you reassign `settings = ...` directly.',
          1: 'Objects are mutable unless explicitly frozen with `Object.freeze()`.',
          3: 'The syntax is completely valid.',
        },
      ),
      experiment: const ExperimentPrompt(
        instructions:
            'Try reassigning `settings = { dark: true }` and also test accessing `let inside` outside an `if` block.',
        starterHtml: '<p>Open Console to observe binding rules.</p>',
        starterCss: 'body { font-family: sans-serif; padding: 12px; }',
        starterJs: '''
const settings = { dark: false };
settings.dark = true;
console.log('After mutation:', settings);
// Uncomment the next line to see const reassignment error:
// settings = { dark: true };''',
        thingsToTry: [
          'Uncomment `settings = { dark: true };` and read the exact `TypeError` message.',
          'Wrap `Object.freeze(settings)` before mutating `.dark` and observe what happens.',
        ],
      ),
      explanationSummary:
          'Default to `const` for bindings that should not be reassigned, use `let` when reassignment is genuinely needed (e.g., loop counters), and avoid `var`.',
      underlyingRule:
          'In ECMAScript, `const` creates an immutable binding in the lexical environment, not an immutable heap object.',
      howToApplyElsewhere:
          'Prefer `const` everywhere by default; seeing `let` then signals immediately to readers that a variable will be reassigned.',
      exercises: const [
        LessonExercise(
          id: 'l1_var_ex1',
          type: AssessmentType.predictOutput,
          conceptTag: 'block_scope',
          learningObjective: 'Contrast `var` function scope with `let` block scope.',
          instructions: 'What does `console.log(a)` print after the block?',
          codeSnippet: '''
var a = 1;
{
  var a = 2;
}
console.log(a);''',
          options: ['1', '2', 'undefined', 'Throws ReferenceError'],
          correctOptionIndex: 1,
          wrongOptionFeedback: {
            0: '`var` ignores `{}` block boundaries, so both `var a` declarations refer to the exact same binding!',
            2: '`a` is already initialized to `2`.',
            3: '`var` does not create a separate block scope.',
          },
          hints: [
            'Does `var` respect plain `{ ... }` block scope?',
            'With `let`, the inner `a` would be separate; with `var`, both refer to the outer `a`.',
          ],
          explanation:
              '`var` is not block-scoped, so `var a = 2` overwrites the outer `a` and logs `2`.',
        ),
        LessonExercise(
          id: 'l1_var_ex2',
          type: AssessmentType.debugging,
          conceptTag: 'const_reassignment',
          learningObjective:
              'Fix a `const` reassignment bug in a counter helper.',
          instructions:
              'Fix `sumTo(n)` so it returns the sum `1 + 2 + ... + n` without throwing a `TypeError`.',
          starterCode: '''
function sumTo(n) {
  const total = 0;
  for (let i = 1; i <= n; i++) {
    total += i;
  }
  return total;
}''',
          behavioralTests: [
            BehavioralTestCase(
              description: 'sumTo(4) returns 10',
              assertionScript:
                  'const r = sumTo(4); return { passed: r === 10, detail: "Got: " + r };',
            ),
            BehavioralTestCase(
              description: 'sumTo(1) returns 1',
              assertionScript:
                  'const r = sumTo(1); return { passed: r === 1, detail: "Got: " + r };',
            ),
          ],
          hints: [
            '`total += i` is shorthand for `total = total + i`—a reassignment.',
            'Change `const total = 0;` to `let total = 0;`.',
          ],
          referenceSolution: '''
function sumTo(n) {
  let total = 0;
  for (let i = 1; i <= n; i++) {
    total += i;
  }
  return total;
}''',
          explanation:
              'Because `total += i` reassigns `total` on every iteration, `total` must be declared with `let`, not `const`.',
        ),
      ],
    ),
    Lesson(
      id: 'l1_primitives_types',
      contentVersion: 1,
      level: CurriculumLevel.level1Foundations,
      moduleId: 'l1_m2_bindings_types',
      moduleTitle: 'Module 2: Variables, Primitives & References',
      orderIndex: 4,
      title: 'Primitive Values vs Reference Values',
      subtitle: 'string, number, boolean, null, undefined, BigInt, symbol vs objects',
      estimatedMinutes: 10,
      prerequisiteLessonIds: const ['l1_variables_bindings'],
      keyTerms: const {
        'Primitive Value':
            'An immutable, single value (`string`, `number`, `boolean`, `null`, `undefined`, `bigint`, `symbol`). Copying copies the value itself.',
        'Reference Value':
            'An object (including arrays and functions) stored on the heap; variables hold a reference (pointer) to it.',
        'undefined':
            'Default value of uninitialized variables, missing parameters, or missing object properties.',
        'null':
            'Intentional absence of an object value assigned explicitly by the programmer.',
      },
      introduction:
          'JavaScript has 7 primitive types (`string`, `number`, `boolean`, `undefined`, `null`, `bigint`, `symbol`) and 1 reference category (`object`, which includes plain objects, arrays, and functions). '
          'Primitives are immutable and copied by value; objects are mutable and copied by sharing the same reference.',
      problemSolved:
          'Understanding primitive vs reference semantics explains why `let b = a; b++` leaves `a` untouched, while `let b = obj; b.x = 2` changes `obj.x` too.',
      whyJsNeedsIt:
          'Copying small immutable primitives directly is fast, whereas sharing references to large objects/arrays avoids expensive memory duplication on every assignment or function call.',
      commonMisunderstandings: const [
        '`typeof null` returns `"object"`—a famous historical bug from JavaScript 1.0 in 1995 (`null` is still a primitive!).',
        '`typeof []` returns `"object"` because arrays ARE objects; check with `Array.isArray(x)`.',
        'Number `0.1 + 0.2 === 0.30000000000000004` because JS `number` uses IEEE-754 64-bit binary floating point; use `BigInt` (`10n`) for arbitrarily large integers.',
      ],
      mentalModel: const MentalModelDiagram(
        title: 'Copying a Primitive vs Copying an Object Reference',
        caption: 'Primitives duplicate the value; objects duplicate the reference pointer.',
        asciiOrSteps: '''
Primitive:                    Reference (Object / Array):
  let x = 10;                   const a = { count: 1 };
  let y = x;                    const b = a;
  y = 99;                       b.count = 99;

  [x] -> 10                     [a] --+
  [y] -> 99 (independent)       [b] --+--> Heap: { count: 99 } (shared!)''',
        connections:
            'Level 2 expands on reference sharing when passing arguments into functions and making shallow vs deep copies.',
      ),
      demoCode: '''
const big = 9007199254740991n + 2n; // BigInt precision beyond Number.MAX_SAFE_INTEGER
const id = Symbol('userId');
console.log('Types:', typeof 'hi', typeof 42, typeof true, typeof undefined, typeof big, typeof id);
console.log('Historical typeof null quirk:', typeof null);
console.log('Array check:', typeof [1, 2], Array.isArray([1, 2]));
console.log('NaN check:', Number.isNaN(0 / 0), NaN === NaN);''',
      demoLineNotes: const [
        CodeLineNote(
          lineLabel: 'Line 1',
          explanation:
              '`n` suffix creates a `BigInt` for integers larger than `9007199254740991`.',
        ),
        CodeLineNote(
          lineLabel: 'Line 2',
          explanation:
              '`Symbol("userId")` produces a guaranteed-unique primitive key.',
        ),
        CodeLineNote(
          lineLabel: 'Line 4',
          explanation:
              '`typeof null === "object"` is a legacy quirk; always test `value === null`.',
        ),
        CodeLineNote(
          lineLabel: 'Line 6',
          explanation:
              '`NaN` is the only JS value not equal to itself (`NaN === NaN` is `false`); use `Number.isNaN()`.',
        ),
      ],
      demoExpectedOutput: '''
Types: string number boolean undefined bigint symbol
Historical typeof null quirk: object
Array check: object true
NaN check: true false''',
      demoWhyItOccurs:
          'Each primitive type maps to its `typeof` string except `null` (`"object"`). Arrays are objects, so `Array.isArray` is needed to distinguish them.',
      prediction: const PredictionPrompt(
        question: 'What do you expect JavaScript to log for `a` and `arr1[0]`?',
        code: '''
let a = 'hello';
let b = a;
b = 'world';

const arr1 = [1, 2];
const arr2 = arr1;
arr2[0] = 99;

console.log(a, arr1[0]);''',
        options: [
          '"world" 99',
          '"hello" 1',
          '"hello" 99',
          '"world" 1',
        ],
        correctIndex: 2,
        whyItOccurs:
            '`a` holds a primitive string, so `b = a` copies the value and `b = "world"` leaves `a` as `"hello"`. `arr1` and `arr2` share a reference to the same array, so `arr2[0] = 99` is visible through `arr1[0]`.',
        wrongOptionFeedback: {
          0: 'Strings are primitives—changing `b` never changes `a`.',
          1: 'Arrays are reference values—`arr2` and `arr1` point to the same array.',
          3: 'Both parts are backwards: strings copy by value; arrays share references.',
        },
      ),
      experiment: const ExperimentPrompt(
        instructions:
            'Inspect `typeof`, `BigInt`, `Symbol`, and `0.1 + 0.2` in the sandbox.',
        starterHtml: '<p>Inspect JS primitive & reference behavior in Console.</p>',
        starterCss: 'body { font-family: sans-serif; padding: 12px; }',
        starterJs: '''
console.log('0.1 + 0.2 =', 0.1 + 0.2);
console.log('Symbol equality:', Symbol('k') === Symbol('k'));
console.log('BigInt:', 9007199254740991n + 2n);''',
        thingsToTry: [
          'Try adding `10n + 5` (BigInt + regular number) and observe the TypeError explaining why JS refuses implicit mixing.',
          'Check `typeof (() => {})` to see what `typeof` returns for functions.',
        ],
      ),
      explanationSummary:
          'JavaScript’s 7 primitives are immutable values; objects/arrays/functions are mutable heap structures accessed through shared references.',
      underlyingRule:
          'Variables hold either a primitive value directly or a reference pointer to an object; assignment copies whatever the variable holds.',
      howToApplyElsewhere:
          'Never mutate an object or array passed into a helper unless mutation is intended; clone first when you need independent state.',
      exercises: const [
        LessonExercise(
          id: 'l1_types_ex1',
          type: AssessmentType.multipleChoice,
          conceptTag: 'type_checking',
          learningObjective: 'Safely check for `null` and arrays in JavaScript.',
          instructions:
              'Which expression accurately returns `true` ONLY when `val` is an Array (and `false` for `null` or `{}`)?',
          options: [
            'typeof val === "array"',
            'typeof val === "object"',
            'Array.isArray(val)',
            'val !== null && typeof val === "object"',
          ],
          correctOptionIndex: 2,
          wrongOptionFeedback: {
            0: '`typeof []` returns `"object"`, never `"array"`.',
            1: '`typeof null` and `typeof {}` also return `"object"`.',
            3: 'Plain objects `{}` also satisfy `val !== null && typeof val === "object"`.',
          },
          hints: [
            '`typeof` cannot tell plain objects `{}` apart from arrays `[]`.',
            'Use the built-in static method on `Array`.',
          ],
          explanation:
              '`Array.isArray(val)` inspects the internal array exotic object tag and returns `true` only for arrays.',
        ),
        LessonExercise(
          id: 'l1_types_ex2',
          type: AssessmentType.codeCompletion,
          conceptTag: 'nan_handling',
          learningObjective:
              'Avoid the `NaN === NaN` trap by using `Number.isNaN`.',
          instructions:
              'Write `safeDivide(a, b)` that returns `a / b`, or returns `0` if `b === 0` or the result is `NaN`.',
          starterCode: '''
function safeDivide(a, b) {
  // Handle division by zero and NaN results
}''',
          behavioralTests: [
            BehavioralTestCase(
              description: 'safeDivide(10, 2) returns 5',
              assertionScript:
                  'return { passed: safeDivide(10, 2) === 5, detail: "Got: " + safeDivide(10, 2) };',
            ),
            BehavioralTestCase(
              description: 'safeDivide(10, 0) returns 0',
              assertionScript:
                  'return { passed: safeDivide(10, 0) === 0, detail: "Got: " + safeDivide(10, 0) };',
            ),
            BehavioralTestCase(
              description: 'safeDivide("abc", 2) returns 0 instead of NaN',
              assertionScript:
                  'return { passed: safeDivide("abc", 2) === 0, detail: "Got: " + safeDivide("abc", 2) };',
            ),
          ],
          hints: [
            'Check `if (b === 0) return 0;` first.',
            'Compute `const result = a / b;` and check `if (Number.isNaN(result)) return 0;`.',
          ],
          referenceSolution: '''
function safeDivide(a, b) {
  if (b === 0) return 0;
  const result = a / b;
  return Number.isNaN(result) ? 0 : result;
}''',
          explanation:
              '`10 / 0` produces `Infinity` and `"abc" / 2` produces `NaN`. Checking `b === 0` and `Number.isNaN(result)` handles both cleanly.',
        ),
      ],
    ),
  ],
);
