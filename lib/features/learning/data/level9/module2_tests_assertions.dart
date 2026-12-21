import '../../domain/curriculum_models.dart';

/// Level 9, Module 2: tests and assertions.
///
/// Book connection: Chapter 19 (programming practice: plan, write, test).
/// Modernized with small automated checks, deep equality, edge cases and
/// writing the test before the fix.
final CurriculumModule level9Module2 = CurriculumModule(
  id: 'l9_m2_tests_assertions',
  level: CurriculumLevel.level9Advanced,
  title: 'Module 2: Tests & Assertions',
  description: 'Let small checks prove your code works, and keep proving it every time you change it.',
  lessons: const [
    Lesson(
      id: 'l9_tests_assertions',
      contentVersion: 1,
      level: CurriculumLevel.level9Advanced,
      moduleId: 'l9_m2_tests_assertions',
      moduleTitle: 'Module 2: Tests & Assertions',
      orderIndex: 32,
      title: 'Small Checks That Prove Your Code Works',
      subtitle: 'Assertions, expected versus actual, deep equality, edge cases and test first',
      estimatedMinutes: 22,
      prerequisiteLessonIds: ['l9_debugging_errors'],
      analogy: 'A test is a recipe card with a photo of the finished dish. After every change to the recipe you cook it again and compare with the photo. You do not taste-test by memory; the photo is written down, so anyone can check, and a change that spoils the dish is noticed the same day.',
      tokenDefinitions: {
        'assert': 'A check that a condition is true. If it is not, the test fails with a message.',
        'expected': 'The value the test says the code should produce.',
        'actual': 'The value the code really produced.',
        'Object.is': 'Compares two values like ===, but treats NaN as equal to NaN and 0 as different from -0.',
        'JSON.stringify': 'Turns a value into JSON text, handy for comparing simple arrays and objects.',
        'every': 'Array method returning true only if the callback is true for every item.',
        'keys': 'Object.keys(obj) returns an array of the object’s own property names.',
        'throw': 'Stops the function and reports an error; a failing assertion throws.',
        'try': 'Runs code whose errors are caught by the next catch.',
        'catch': 'Receives the error from a failing assertion, so the next test can still run.',
        'trim': 'String method removing spaces from both ends.',
        'replace': 'String method that swaps matched text, here using a regular expression.',
        'toLowerCase': 'String method returning a lower-case copy.',
        'typeof': 'Operator giving a value’s type as text, such as "object" or "number".',
        'console.assert': 'Logs “Assertion failed” when its condition is false, but does not stop the script.',
      },
      keyTerms: {
        'Test': 'Code that runs other code with a known input and compares the result with the expected value.',
        'Assertion': 'A single check inside a test, such as “the total is 15”.',
        'Edge case': 'An unusual but valid input, such as an empty list, zero, or a very long name.',
        'Regression': 'A bug that comes back, or appears, after a change to code that used to work.',
        'Test first': 'Writing the failing test before the fix, so you see it fail and then pass.',
      },
      introduction: 'Checking code by clicking around works once. A test does the checking for you: it calls a function with a known input and compares the actual result with the expected one. A handful of small tests runs in milliseconds after every change, and tells you at once if something that used to work has broken.',
      problemSolved: 'Without tests, every change risks breaking something you are not looking at, and you only find out from a user. Tests turn “I think it works” into a list of passes and fails you can see.',
      whyJsNeedsIt: 'JavaScript converts values quietly ("12" + 3 is "123"), so wrong results often look fine until someone checks. Tests make those checks automatic, and they are how professional JavaScript projects of every size keep working as they grow.',
      commonMisunderstandings: [
        '=== compares arrays and objects by reference, so two arrays with the same items are not ===. Tests need a deep comparison.',
        'NaN === NaN is false. Object.is(NaN, NaN) is true, which is why test helpers often use Object.is.',
        'A test that has never failed may not be testing anything. Watch it fail once before trusting it.',
        'Testing only the happy path misses most bugs. Empty, zero, negative and very long inputs find them.',
        'console.assert only logs a message; it does not stop the script or count as a failing test.',
        'Tests do not slow you down: they replace the manual re-checking you would otherwise do after every change.',
        'One test should check one behaviour, so a failure says exactly what broke.',
      ],
      mentalModel: MentalModelDiagram(
        title: 'Input, expected, actual',
        caption: 'Each test fixes an input and the expected result, runs the code, and compares.',
        asciiOrSteps: 'arrange (input) → act (call the function) → assert (actual vs expected) → pass | FAIL with both values',
        connections: 'The previous lesson ended with “keep the failing case”. A test is exactly that, written down so it runs again after every change. Level 1 Module 2 explained value versus reference, which is why arrays need a deep comparison.',
        steps: [
          'Arrange: choose an input, including the awkward ones.',
          'Act: call the function once.',
          'Assert: compare the actual result with the expected value.',
          'Report: on failure, print both values so the cause is easy to see.',
        ],
      ),
      demoCode: r'''function check(name, actual, expected) {
  const ok = Object.is(actual, expected);
  const detail = ok ? '' : ` (got "${actual}", expected "${expected}")`;
  console.log((ok ? 'pass ' : 'FAIL ') + name + detail);
  return ok;
}
function slugify(title) {
  return title.trim().toLowerCase().replace(/\s+/g, '-');
}
check('spaces become dashes', slugify('Hello World'), 'hello-world');
check('trims the ends', slugify('  Hi  '), 'hi');
check('many spaces, one dash', slugify('a   b'), 'a-b');
check('drops punctuation', slugify('Hi, you!'), 'hi-you');''',
      demoLineNotes: [
        CodeLineNote(
          lineLabel: 'Line 1',
          explanation: 'A tiny test helper: a name, the actual value and the expected value.',
        ),
        CodeLineNote(
          lineLabel: 'Line 2',
          explanation: 'Object.is compares like === but handles NaN correctly.',
        ),
        CodeLineNote(
          lineLabel: 'Line 3',
          explanation: 'On failure, both values are shown.',
        ),
        CodeLineNote(
          lineLabel: 'Line 4',
          explanation: 'Each test prints one line: pass or FAIL.',
        ),
        CodeLineNote(
          lineLabel: 'Line 5',
          explanation: 'The result is returned so it can be counted.',
        ),
        CodeLineNote(lineLabel: 'Line 6', explanation: 'The helper ends.'),
        CodeLineNote(
          lineLabel: 'Line 7',
          explanation:
              'The code under test turns a title into a web address part.',
        ),
        CodeLineNote(
          lineLabel: 'Line 8',
          explanation:
              'Trim, lower-case, then swap runs of spaces for one dash.',
        ),
        CodeLineNote(lineLabel: 'Line 9', explanation: 'The function ends.'),
        CodeLineNote(lineLabel: 'Line 10', explanation: 'The everyday case.'),
        CodeLineNote(
          lineLabel: 'Line 11',
          explanation: 'An edge: spaces at the ends.',
        ),
        CodeLineNote(
          lineLabel: 'Line 12',
          explanation: 'An edge: several spaces in a row.',
        ),
        CodeLineNote(
          lineLabel: 'Line 13',
          explanation:
              'A case the code does not handle yet: the test finds it.',
        ),
      ],
      demoExpectedOutput: 'pass spaces become dashes\npass trims the ends\npass many spaces, one dash\nFAIL drops punctuation (got "hi,-you!", expected "hi-you")',
      demoWhyItOccurs: 'Three tests pass, and the fourth shows exactly what is wrong: punctuation is kept. Because the failing message prints both values, you can see the fix needed (remove characters that are not letters, digits or spaces) without stepping through the code.',
      workedExamples: [
        WorkedExample(
          title: 'Compare arrays and objects by their contents',
          code: r'''function deepEqual(a, b) {
  if (Object.is(a, b)) return true;
  if (typeof a !== 'object' || typeof b !== 'object' || !a || !b) return false;
  const keysA = Object.keys(a);
  const keysB = Object.keys(b);
  if (keysA.length !== keysB.length) return false;
  return keysA.every((key) => deepEqual(a[key], b[key]));
}
console.log([1, 2] === [1, 2], deepEqual([1, 2], [1, 2]));
console.log(deepEqual({ a: [1, { b: 2 }] }, { a: [1, { b: 2 }] }));
console.log(deepEqual({ a: 1 }, { a: 1, b: undefined }));''',
          expectedOutput: 'false true\ntrue\nfalse',
          explanation: 'Two arrays made separately are different objects, so === is false even with the same items. deepEqual walks both values and compares item by item, including nested ones. An extra property, even one set to undefined, makes them different.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'Compares two values by content.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation:
                  'Same primitive value, or the very same object: equal.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'If either is not an object (or is null), they are different.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'Property names of the first value.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'Property names of the second value.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: 'Different counts mean different values.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation: 'Every property must match, checked the same way.',
            ),
            CodeLineNote(
              lineLabel: 'Line 8',
              explanation: 'The function ends.',
            ),
            CodeLineNote(
              lineLabel: 'Line 9',
              explanation:
                  'Reference equality is false; content equality is true.',
            ),
            CodeLineNote(
              lineLabel: 'Line 10',
              explanation: 'Nested arrays and objects work too.',
            ),
            CodeLineNote(
              lineLabel: 'Line 11',
              explanation: 'An extra key makes the objects different.',
            ),
          ],
        ),
        WorkedExample(
          title: 'Write the failing test first, then fix',
          code: r'''const tests = [];
const test = (name, fn) => tests.push({ name, fn });
let formatPrice = (cents) => '$' + cents / 100;
test('whole dollars', () => formatPrice(500) === '$5.00');
test('cents', () => formatPrice(1999) === '$19.99');
const run = () => tests.map((t) => (t.fn() ? 'pass' : 'FAIL') + ' ' + t.name).join(', ');
console.log(run());
formatPrice = (cents) => '$' + (cents / 100).toFixed(2);
console.log(run());''',
          expectedOutput:
              'FAIL whole dollars, pass cents\npass whole dollars, pass cents',
          explanation: 'The test for whole dollars was written first and failed, showing "\$5" instead of "\$5.00". After the fix, the same tests run again and both pass. Keeping the tests means this bug cannot quietly return.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'A list to hold tests.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'test() stores a name and a check.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'The first version of the code.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'A test for the case reported by a user.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'A test for a case that already works.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: 'run() runs every test and reports each one.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation:
                  'Red: the new test fails, so it really tests something.',
            ),
            CodeLineNote(
              lineLabel: 'Line 8',
              explanation: 'The fix: always show two decimal places.',
            ),
            CodeLineNote(
              lineLabel: 'Line 9',
              explanation: 'Green: both tests pass.',
            ),
          ],
        ),
      ],
      prediction: PredictionPrompt(
        question:
            'A test compares two arrays with the same items. What prints?',
        code: r'''const expected = [1, 2];
const actual = [1, 2];
console.log(actual === expected);
console.log(JSON.stringify(actual) === JSON.stringify(expected));''',
        options: [
          'false then true',
          'true then true',
          'false then false',
          'true then false',
        ],
        correctIndex: 0,
        whyItOccurs: 'Each array literal makes a new object, and === on objects asks “is this the very same object?”, so it is false. Turning both into JSON text compares their contents, which match.',
        wrongOptionFeedback: {
          1: '=== does not look inside arrays; it compares references.',
          2: 'The JSON texts are both "[1,2]", so the second line is true.',
          3: 'Two separately made arrays are never ===.',
        },
      ),
      experiment: ExperimentPrompt(
        instructions: 'A tiny test runner on the page. Edit the function at the top of the script, then tap Run tests to see each check pass or fail with the expected and actual values. Try adding a test for an edge case of your own.',
        starterHtml: r'''<h1>Initials</h1>
<p>initials("ada lovelace") should be "AL".</p>
<button id="run" type="button">Run tests</button>
<p id="summary" role="status"></p>
<ol id="results"></ol>''',
        starterCss: r'''body { font: 16px sans-serif; padding: 12px; }
button { min-height: 44px; font: inherit; }
li { margin: 6px 0; }
.pass { color: #047857; } .fail { color: #b91c1c; }''',
        starterJs: r'''// The code under test. It has two bugs: find them with the tests.
function initials(name) {
  return name.split(' ').map((word) => word[0]).join('');
}

const cases = [
  ['two words', 'ada lovelace', 'AL'],
  ['one word', 'grace', 'G'],
  ['extra spaces', '  alan   turing ', 'AT'],
  ['empty name', '', ''],
];

function runTests() {
  const results = document.querySelector('#results');
  results.replaceChildren();
  let passed = 0;
  for (const [label, input, expected] of cases) {
    let actual;
    try {
      actual = initials(input);
    } catch (error) {
      actual = `${error.name}: ${error.message}`;
    }
    const ok = Object.is(actual, expected);
    if (ok) passed++;
    const item = document.createElement('li');
    item.className = ok ? 'pass' : 'fail';
    item.textContent = ok
      ? `pass: ${label}`
      : `FAIL: ${label}. Expected "${expected}", got "${actual}"`;
    results.append(item);
  }
  document.querySelector('#summary').textContent = `${passed} of ${cases.length} passed`;
  console.log(`${passed} of ${cases.length} passed`);
}

document.querySelector('#run').addEventListener('click', runTests);''',
        thingsToTry: [
          'Tap Run tests. Which tests fail, and what do the expected and actual values tell you?',
          'Fix the lower-case problem with toUpperCase(), then run the tests again. One more should pass.',
          'Fix the extra-spaces case, for example by trimming and splitting on /\\s+/, and filtering out empty words.',
          'Add your own case to the list, such as a hyphenated name, and decide what the right answer should be.',
        ],
      ),
      explanationSummary: 'A test runs code with a fixed input and compares the actual result with the expected one. Compare arrays and objects by content, cover edge cases, print both values on failure, and write the failing test before the fix so you see it go from red to green.',
      underlyingRule: '=== and Object.is compare primitives by value but objects by reference, so tests of arrays and objects need a deep comparison. A test framework is only a loop over named checks that catches failures, so one failing test does not stop the others, and reports each result.',
      howToApplyElsewhere: 'Write functions that take inputs and return results instead of reading and changing the page directly; they are easy to test. When you fix a bug, add the input that caused it as a test. In bigger projects, tools such as the test runner built into Node (node --test) do the same job with better reports.',
      legacyComparison: LegacyComparison(
        bookChapter: 'Chapter 19, Programming and JavaScript',
        legacyCode: r'''// Book-era style (paraphrased)
// "Test" by loading the page and trying a few values by hand.
function initials(name) {
  var parts = name.split(" ");
  return parts[0].charAt(0) + parts[1].charAt(0);
}
alert(initials("Ada Lovelace"));   // looks right: AL
// one-word names were never tried, so they crashed for real users''',
        modernCode: r'''// Today
function initials(name) {
  return name.trim().split(/\s+/).filter(Boolean)
    .map((word) => word[0].toUpperCase()).join('');
}
const cases = [['Ada Lovelace', 'AL'], ['grace', 'G'], ['', '']];
for (const [input, expected] of cases) {
  const actual = initials(input);
  console.log(actual === expected ? 'pass' : 'FAIL', input, actual);
}''',
        whatChanged: [
          'Manual checks are forgotten and not repeated; written tests run every time in a few milliseconds.',
          'A list of cases makes edge cases visible: one word, extra spaces, an empty name.',
          'Failures print the expected and actual values instead of “it looks wrong”.',
          'Modern tooling, such as Node’s built-in test runner, runs whole folders of tests automatically before code is shared.',
          'Code written to be tested takes inputs and returns values, which also makes it easier to reuse.',
        ],
      ),
      exercises: [
        LessonExercise(
          id: 'l9_tests_ex1',
          type: AssessmentType.multipleChoice,
          conceptTag: 'good_test',
          learningObjective: 'Recognise a useful test.',
          instructions: 'Which of these is the most useful test for a function total(prices)?',
          options: [
            'total([]) should be 0, and total([2, 3]) should be 5',
            'total([2, 3]) should not throw',
            'total should be a function',
            'Calling total([2, 3]) and logging the result',
          ],
          correctOptionIndex: 0,
          wrongOptionFeedback: {
            1: 'It could return the wrong number without throwing and still pass.',
            2: 'This passes even if total always returns 42.',
            3: 'Logging needs a person to read and judge it every time; a test compares automatically.',
          },
          hints: [
            'A good test fixes an input and an expected value.',
            'Edge cases such as an empty list find many bugs.',
          ],
          explanation: 'Comparing the result with an expected value, including the empty-list edge case, fails whenever the function gives a wrong answer.',
        ),
        LessonExercise(
          id: 'l9_tests_ex2',
          type: AssessmentType.codeCompletion,
          conceptTag: 'write_assertion',
          learningObjective: 'Write an assertion helper that fails loudly.',
          instructions: 'Complete assertEqual(actual, expected, message). If Object.is(actual, expected) is false, throw an Error whose message includes the message you were given. Otherwise do nothing.',
          starterCode: 'function assertEqual(actual, expected, message) {\n  // throw an Error when actual and expected differ\n}',
          behavioralTests: [
            BehavioralTestCase(
              description: 'equal values do not throw',
              assertionScript: 'assertEqual(2, 2, "two"); assertEqual(NaN, NaN, "nan"); return true;',
            ),
            BehavioralTestCase(
              description: 'different values throw with the message',
              assertionScript: 'try { assertEqual(1, 2, "totals match"); } catch (e) { return e instanceof Error && e.message.includes("totals match"); } return false;',
            ),
          ],
          hints: [
            'Use if (!Object.is(actual, expected)).',
            'throw new Error(...) with the message, and the two values if you like.',
          ],
          referenceSolution: 'function assertEqual(actual, expected, message) {\n  if (!Object.is(actual, expected)) {\n    throw new Error(`\${message}: expected \${expected}, got \${actual}`);\n  }\n}',
          explanation: 'Throwing stops the test at the first wrong value and carries a message saying which check failed and why, which is what test frameworks do.',
        ),
        LessonExercise(
          id: 'l9_tests_ex3',
          type: AssessmentType.debugging,
          conceptTag: 'edge_cases_found_by_tests',
          learningObjective:
              'Make a function pass tests that include edge cases.',
          instructions: 'isLeapYear(year) passes for 2024 and 2023 but fails for century years. A year is a leap year if it divides by 4, except years dividing by 100, unless they also divide by 400. Fix it so 1900 is false and 2000 is true.',
          starterCode:
              'function isLeapYear(year) {\n  return year % 4 === 0;\n}',
          behavioralTests: [
            BehavioralTestCase(
              description: 'ordinary years',
              assertionScript: 'return isLeapYear(2024) === true && isLeapYear(2023) === false;',
            ),
            BehavioralTestCase(
              description: 'century years',
              assertionScript: 'return isLeapYear(1900) === false && isLeapYear(2000) === true;',
            ),
          ],
          hints: [
            'Check divisible by 400 first: those are always leap years.',
            'Then divisible by 100 means not a leap year; then divisible by 4 means a leap year.',
          ],
          referenceSolution: 'function isLeapYear(year) {\n  if (year % 400 === 0) return true;\n  if (year % 100 === 0) return false;\n  return year % 4 === 0;\n}',
          explanation: 'The everyday cases hid the bug; the century cases found it. That is why tests include the unusual inputs the rules mention.',
        ),
      ],
    ),
  ],
);
