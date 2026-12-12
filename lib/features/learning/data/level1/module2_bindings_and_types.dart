import '../../domain/curriculum_models.dart';

/// Level 1, Module 2: Bindings (`var`, `let`, `const`) & Value Types.
final CurriculumModule level1Module2 = CurriculumModule(
  id: 'l1_m2_bindings_types',
  level: CurriculumLevel.level1Foundations,
  title: 'Module 2: Variables, Primitives & References',
  description: 'Why `const` and `let` replaced `var`, and how primitive values differ from shared object references in memory.',
  lessons: [
    Lesson(
      id: 'l1_variables_bindings',
      contentVersion: 2,
      level: CurriculumLevel.level1Foundations,
      moduleId: 'l1_m2_bindings_types',
      moduleTitle: 'Module 2: Variables, Primitives & References',
      orderIndex: 3,
      title: 'var, let & const: Bindings vs Mutation',
      subtitle:
          'Block scope, reassignment, and why const objects can still mutate',
      estimatedMinutes: 9,
      analogy: 'A variable name is like a label on a storage box. `let` lets you move the label to a new value. `const` keeps the label fixed, though you can still rearrange items inside the box if it contains an object. `var` is an older label system that can be visible outside the braces where it was written.',
      tokenDefinitions: const {
        'var': 'Keyword: declares a function-scoped binding. It does not stop at ordinary block braces.',
        'let':
            'Keyword: declares a block-scoped binding that can be reassigned.',
        'const': 'Keyword: declares a block-scoped binding that cannot be reassigned after initialization.',
        'scores': 'Variable name: this binding refers to one array object.',
        'push': 'Array method: adds a new item to the same array.',
        'total': 'Variable name: this binding stores the running sum and is reassigned in the loop.',
        'i': 'Loop variable: counts from 1 through 3; each iteration gives it a new value.',
        'outsideBlock': 'Variable name: `var` makes this binding visible after the `if` block.',
        'insideBlock': 'Variable name: `const` keeps this binding inside the block where it is declared.',
        '+=': 'Addition assignment: adds the right side to the current value and stores the new total.',
      },
      prerequisiteLessonIds: const ['l1_syntax_statements'],
      keyTerms: const {
        'Binding': 'A named link between an identifier (like `score`) and a value or reference in memory.',
        'Reassignment': 'Pointing a variable name to a brand-new value (`x = 20`). Forbidden for `const`.',
        'Mutation': 'Changing the contents inside an existing object or array (`user.name = "Sam"`). Allowed for `const`.',
        'Block Scope': 'Visibility confined inside `{ ... }` braces (`if`, `for`, `{}`). Applies to `let` and `const`, NOT `var`.',
      },
      introduction:
          'Variables in JavaScript are bindings—labels pointing to values in memory. '
          'Modern JavaScript gives you `const` (cannot be reassigned) and `let` (can be reassigned), both scoped to `{ ... }` blocks. '
          'Legacy `var` ignores block boundaries like `if` and `for`, leaking into the enclosing function or global scope.',
      problemSolved: '`let` and `const` prevent accidental variable leaks out of `if`/`for` blocks and prevent silent re-declarations of the same name in the same scope.',
      whyJsNeedsIt: 'Keeping `var` behavior unchanged preserves older websites, while adding `const`/`let` lets developers express intent clearly and catch bugs earlier.',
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
        steps: [
          'Bind a name to a value, such as total -> 0.',
          'Choose let when the name must point to another value later; choose const when it should stay fixed.',
          'Braces create a block: let and const names stay inside the block where they are declared.',
          'var follows function scope, so a var name inside an if block can still be read afterward.',
        ],
        connections: 'In Level 2 you will inspect how `let`/`const` also create a Temporal Dead Zone before initialization.',
      ),
      demoCode: '''
const scores = [10, 20];
scores.push(30);
console.log('scores:', scores);

let total = 0;
for (let i = 1; i <= 3; i++) {
  total += i;
}
console.log('total:', total);

if (true) {
  var outsideBlock = 'var is visible here';
  const insideBlock = 'const stays in this block';
  console.log(insideBlock);
}
console.log('after block:', outsideBlock);''',
      demoLineNotes: const [
        CodeLineNote(
          lineLabel: 'Line 1',
          explanation: '`const` creates a fixed binding named `scores`. It refers to one array whose first two items are 10 and 20.',
        ),
        CodeLineNote(
          lineLabel: 'Line 2',
          explanation: '`push(30)` changes that same array. It does not assign a different array to `scores`, so `const` allows it.',
        ),
        CodeLineNote(
          lineLabel: 'Line 3',
          explanation: '`console.log` displays the array after the third score was added.',
        ),
        CodeLineNote(
          lineLabel: 'Line 5',
          explanation: '`let` creates `total` and initializes it to 0. The loop changes this binding, so it cannot be const.',
        ),
        CodeLineNote(
          lineLabel: 'Line 6',
          explanation: '`i` starts at 1, the loop repeats while `i` is at most 3, and `i++` adds one after every pass. The loop variable uses let.',
        ),
        CodeLineNote(
          lineLabel: 'Line 7',
          explanation: '`+=` adds the current value of `i` to `total`, then stores the result back in `total`.',
        ),
        CodeLineNote(
          lineLabel: 'Line 9',
          explanation: 'The loop adds 1, then 2, then 3. Their sum is 6.',
        ),
        CodeLineNote(
          lineLabel: 'Line 12',
          explanation: '`var` declares `outsideBlock` in the surrounding function or script scope, not only between these braces.',
        ),
        CodeLineNote(
          lineLabel: 'Line 13',
          explanation: '`const` declares `insideBlock` in this block. The name cannot be used after the closing brace.',
        ),
        CodeLineNote(
          lineLabel: 'Line 14',
          explanation: 'This log is still inside the block, so `insideBlock` is in scope and can be printed.',
        ),
        CodeLineNote(
          lineLabel: 'Line 16',
          explanation: 'The block has ended, but `outsideBlock` is still available because it was declared with var.',
        ),
      ],
      demoExpectedOutput: '''
scores: [10, 20, 30]
total: 6
const stays in this block
after block: var is visible here''',
      demoWhyItOccurs: '`scores` stays bound to one array while `push` changes that array. `total` is reassigned and therefore uses let. The loop and if bodies are blocks: let and const stay inside their block, while var uses the surrounding function or script scope.',
      workedExamples: const [
        WorkedExample(
          title: 'Choose a binding for each job',
          code: '''const price = 12;
let itemCount = 1;
itemCount = itemCount + 2;
console.log(price * itemCount);''',
          expectedOutput: '36',
          explanation: '`price` is not reassigned, so `const` makes that intent clear. `itemCount` changes from 1 to 3, so it uses `let`. Multiplication then produces 36.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: '`const` binds `price` to 12; assigning a different number to `price` later would throw.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: '`let` binds `itemCount` to 1 and permits a later reassignment.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'The right side reads the old count, adds 2, and stores 3 back in the same binding.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'The multiplication expression evaluates to 12 × 3, or 36, before it is logged.',
            ),
          ],
        ),
        WorkedExample(
          title: 'Object contents can change through const',
          code: '''const book = { title: 'Blue Sky' };
book.title = 'Green Hill';
console.log(book.title);''',
          expectedOutput: 'Green Hill',
          explanation: '`const` keeps the `book` binding attached to the same object. Updating the object’s `title` property does not reassign the binding.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation:
                  '`book` refers to an object with a `title` property.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'This changes a property inside the existing object; it does not replace the object held by `book`.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation:
                  'The updated property value is read and sent to the console.',
            ),
          ],
        ),
      ],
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
        whyItOccurs: '`settings` was not reassigned (`settings = ...`). Only its `.dark` property was mutated on the existing object, so it logs `true`.',
        wrongOptionFeedback: {
          0: 'TypeError only happens if you reassign `settings = ...` directly.',
          1: 'Objects are mutable unless explicitly frozen with `Object.freeze()`.',
          3: 'The syntax is completely valid.',
        },
      ),
      experiment: const ExperimentPrompt(
        instructions: 'Try reassigning `settings = { dark: true }` and also test accessing `let inside` outside an `if` block.',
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
      explanationSummary: 'Default to `const` for bindings that should not be reassigned, use `let` when reassignment is genuinely needed (e.g., loop counters), and avoid `var`.',
      underlyingRule: 'In ECMAScript, `const` creates an immutable binding in the lexical environment, not an immutable heap object.',
      howToApplyElsewhere: 'Prefer `const` everywhere by default; seeing `let` then signals immediately to readers that a variable will be reassigned.',
      exercises: const [
        LessonExercise(
          id: 'l1_var_ex1',
          type: AssessmentType.predictOutput,
          conceptTag: 'block_scope',
          learningObjective:
              'Contrast `var` function scope with `let` block scope.',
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
          explanation: '`var` is not block-scoped, so `var a = 2` overwrites the outer `a` and logs `2`.',
        ),
        LessonExercise(
          id: 'l1_var_ex2',
          type: AssessmentType.debugging,
          conceptTag: 'const_reassignment',
          learningObjective:
              'Fix a `const` reassignment bug in a counter helper.',
          instructions: 'Fix `sumTo(n)` so it returns the sum `1 + 2 + ... + n` without throwing a `TypeError`.',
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
              assertionScript: 'const r = sumTo(4); return { passed: r === 10, detail: "Got: " + r };',
            ),
            BehavioralTestCase(
              description: 'sumTo(1) returns 1',
              assertionScript: 'const r = sumTo(1); return { passed: r === 1, detail: "Got: " + r };',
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
          explanation: 'Because `total += i` reassigns `total` on every iteration, `total` must be declared with `let`, not `const`.',
        ),
      ],
    ),
    Lesson(
      id: 'l1_primitives_types',
      contentVersion: 2,
      level: CurriculumLevel.level1Foundations,
      moduleId: 'l1_m2_bindings_types',
      moduleTitle: 'Module 2: Variables, Primitives & References',
      orderIndex: 4,
      title: 'Primitive Values vs Reference Values',
      subtitle:
          'string, number, boolean, null, undefined, BigInt, symbol vs objects',
      estimatedMinutes: 10,
      analogy: 'A primitive is like a short note copied onto a new card: changing the new card does not rewrite the old one. An object is more like a shared library book: copying its location card gives two people directions to the same book, so either person can see a change to it.',
      tokenDefinitions: const {
        'big': 'Variable name: refers to a BigInt value that can represent large integers exactly.',
        'BigInt': 'Built-in type for integer values larger than Number can safely represent.',
        'Symbol': 'Built-in function that creates a unique primitive value, often used as a property key.',
        'typeof': 'Operator that returns a string naming a value type; some old results such as null are surprising.',
        'Array': 'Built-in object type for ordered, indexed collections.',
        'isArray': 'Static Array method that returns true only when its argument is an array.',
        'NaN': 'Special Number value for an invalid numeric result; it is not equal to itself.',
        'Number': 'Built-in object with numeric helpers such as isNaN and MAX_SAFE_INTEGER.',
        'null': 'Primitive value meaning no object value, even though typeof null says object.',
        'undefined': 'Primitive value often seen when a binding or property has no assigned value.',
        'id': 'Variable name that refers to the unique Symbol created on the next line.',
      },
      prerequisiteLessonIds: const ['l1_variables_bindings'],
      keyTerms: const {
        'Primitive Value': 'An immutable, single value (`string`, `number`, `boolean`, `null`, `undefined`, `bigint`, `symbol`). Copying copies the value itself.',
        'Reference Value': 'An object (including arrays and functions) stored on the heap; variables hold a reference (pointer) to it.',
        'undefined': 'Default value of uninitialized variables, missing parameters, or missing object properties.',
        'null': 'Intentional absence of an object value assigned explicitly by the programmer.',
      },
      introduction:
          'JavaScript has 7 primitive types (`string`, `number`, `boolean`, `undefined`, `null`, `bigint`, `symbol`) and 1 reference category (`object`, which includes plain objects, arrays, and functions). '
          'Primitives are immutable and copied by value; objects are mutable and copied by sharing the same reference.',
      problemSolved: 'Understanding primitive vs reference semantics explains why `let b = a; b++` leaves `a` untouched, while `let b = obj; b.x = 2` changes `obj.x` too.',
      whyJsNeedsIt: 'Copying small immutable primitives directly is fast, whereas sharing references to large objects/arrays avoids expensive memory duplication on every assignment or function call.',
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
        steps: [
          'A primitive variable contains a value, such as the string hello.',
          'Assigning a primitive to another variable copies the value, so the bindings change independently.',
          'An object variable holds a reference to an object, such as one shared array.',
          'Assigning that object value copies the reference, so both names can observe a mutation to the same object.',
        ],
        connections: 'Level 2 expands on reference sharing when passing arguments into functions and making shallow vs deep copies.',
      ),
      demoCode: '''
const big = 9007199254740991n + 2n; // BigInt precision beyond Number.MAX_SAFE_INTEGER
const id = Symbol('userId');
console.log('Types:', typeof 'hi', typeof 42, typeof true, typeof undefined, typeof big, typeof id);
console.log('Historical typeof null quirk:', typeof null);
console.log('Array check:', typeof [1, 2], Array.isArray([1, 2]));
console.log('NaN check:', Number.isNaN(0 / 0), NaN === NaN);
console.log('BigInt exact:', big);
console.log('Symbol values are unique:', id !== Symbol('userId'));''',
      demoLineNotes: const [
        CodeLineNote(
          lineLabel: 'Line 1',
          explanation: 'The `n` suffix makes both integer literals BigInts. Their sum stays exact beyond the largest safe Number integer.',
        ),
        CodeLineNote(
          lineLabel: 'Line 2',
          explanation:
              '`Symbol("userId")` produces a guaranteed-unique primitive key.',
        ),
        CodeLineNote(
          lineLabel: 'Line 3',
          explanation: '`typeof` returns a string for each value. BigInt reports bigint and Symbol reports symbol.',
        ),
        CodeLineNote(
          lineLabel: 'Line 4',
          explanation: '`typeof null` says object because of an old compatibility quirk. To detect null, compare with `value === null`.',
        ),
        CodeLineNote(
          lineLabel: 'Line 5',
          explanation: 'Arrays are objects, so typeof says object. `Array.isArray` is the reliable array check.',
        ),
        CodeLineNote(
          lineLabel: 'Line 6',
          explanation: '`0 / 0` produces NaN. `Number.isNaN` detects it, while `NaN === NaN` is false.',
        ),
        CodeLineNote(
          lineLabel: 'Line 7',
          explanation: 'Logging `big` shows the exact integer produced by adding 2 to the maximum safe integer.',
        ),
        CodeLineNote(
          lineLabel: 'Line 8',
          explanation: 'Each Symbol call makes a unique value, so these two symbols are unequal even with the same description.',
        ),
      ],
      demoExpectedOutput: '''
Types: string number boolean undefined bigint symbol
Historical typeof null quirk: object
Array check: object true
NaN check: true false
BigInt exact: 9007199254740993
Symbol values are unique: true''',
      demoWhyItOccurs: '`typeof` gives the normal labels for primitives, but has two historical surprises: null reports object and arrays also report object. BigInt retains integer precision beyond Number’s safe range, and each Symbol call creates a unique value.',
      workedExamples: const [
        WorkedExample(
          title: 'A primitive copy and a shared array',
          code: '''let firstName = 'Mina';
let secondName = firstName;
secondName = 'Tari';
const firstScores = [8, 9];
const secondScores = firstScores;
secondScores[0] = 10;
console.log(firstName, firstScores[0]);''',
          expectedOutput: 'Mina 10',
          explanation: 'The string assignment copies a primitive value, so changing `secondName` does not change `firstName`. The array assignment copies a reference, so both names point to the same array.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation:
                  '`firstName` is initialized with the primitive string Mina.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: '`secondName` receives a copy of the current string value in `firstName`.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'This changes only `secondName`; `firstName` still contains Mina.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: '`firstScores` refers to a newly created array containing 8 and 9.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: '`secondScores` receives the same array reference. No second array is created.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: 'Changing index 0 through `secondScores` mutates the shared array, so `firstScores[0]` is now 10.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation: 'The console prints Mina and 10: the string bindings are independent, but the array is shared.',
            ),
          ],
        ),
        WorkedExample(
          title: 'Check types without trusting typeof alone',
          code: '''const values = [null, [], 0.1 + 0.2];
console.log(typeof values[0], Array.isArray(values[1]));
console.log(values[2] === 0.3, Number.isNaN(0 / 0));''',
          expectedOutput: 'object true\nfalse true',
          explanation: '`typeof null` is a historical exception, arrays need `Array.isArray`, and binary floating-point arithmetic can make 0.1 + 0.2 slightly different from 0.3.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: '`values` is an array holding null, an empty array, and the sum of two decimal numbers.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: '`typeof null` returns object due to a historical quirk; `Array.isArray` correctly recognizes the nested array.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'The decimal comparison is false because 0.1 and 0.2 do not have exact binary representations. `0 / 0` is NaN, which `Number.isNaN` detects.',
            ),
          ],
        ),
      ],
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
        options: ['"world" 99', '"hello" 1', '"hello" 99', '"world" 1'],
        correctIndex: 2,
        whyItOccurs: '`a` holds a primitive string, so `b = a` copies the value and `b = "world"` leaves `a` as `"hello"`. `arr1` and `arr2` share a reference to the same array, so `arr2[0] = 99` is visible through `arr1[0]`.',
        wrongOptionFeedback: {
          0: 'Strings are primitives—changing `b` never changes `a`.',
          1: 'Arrays are reference values—`arr2` and `arr1` point to the same array.',
          3: 'Both parts are backwards: strings copy by value; arrays share references.',
        },
      ),
      experiment: const ExperimentPrompt(
        instructions: 'Inspect `typeof`, `BigInt`, `Symbol`, and `0.1 + 0.2` in the sandbox.',
        starterHtml:
            '<p>Inspect JS primitive & reference behavior in Console.</p>',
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
      explanationSummary: 'JavaScript’s 7 primitives are immutable values; objects/arrays/functions are mutable heap structures accessed through shared references.',
      underlyingRule: 'Variables hold either a primitive value directly or a reference pointer to an object; assignment copies whatever the variable holds.',
      howToApplyElsewhere: 'Never mutate an object or array passed into a helper unless mutation is intended; clone first when you need independent state.',
      exercises: const [
        LessonExercise(
          id: 'l1_types_ex1',
          type: AssessmentType.multipleChoice,
          conceptTag: 'type_checking',
          learningObjective:
              'Safely check for `null` and arrays in JavaScript.',
          instructions: 'Which expression accurately returns `true` ONLY when `val` is an Array (and `false` for `null` or `{}`)?',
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
          explanation: '`Array.isArray(val)` inspects the internal array exotic object tag and returns `true` only for arrays.',
        ),
        LessonExercise(
          id: 'l1_types_ex2',
          type: AssessmentType.codeCompletion,
          conceptTag: 'nan_handling',
          learningObjective:
              'Avoid the `NaN === NaN` trap by using `Number.isNaN`.',
          instructions: 'Write `safeDivide(a, b)` that returns `a / b`, or returns `0` if `b === 0` or the result is `NaN`.',
          starterCode: '''
function safeDivide(a, b) {
  // Handle division by zero and NaN results
}''',
          behavioralTests: [
            BehavioralTestCase(
              description: 'safeDivide(10, 2) returns 5',
              assertionScript: 'return { passed: safeDivide(10, 2) === 5, detail: "Got: " + safeDivide(10, 2) };',
            ),
            BehavioralTestCase(
              description: 'safeDivide(10, 0) returns 0',
              assertionScript: 'return { passed: safeDivide(10, 0) === 0, detail: "Got: " + safeDivide(10, 0) };',
            ),
            BehavioralTestCase(
              description: 'safeDivide("abc", 2) returns 0 instead of NaN',
              assertionScript: 'return { passed: safeDivide("abc", 2) === 0, detail: "Got: " + safeDivide("abc", 2) };',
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
          explanation: '`10 / 0` produces `Infinity` and `"abc" / 2` produces `NaN`. Checking `b === 0` and `Number.isNaN(result)` handles both cleanly.',
        ),
      ],
    ),
  ],
);
