import '../../domain/curriculum_models.dart';

/// Level 9, Module 1: reading errors and debugging with a method.
///
/// Book connection: Chapter 19 (programming practice) and Appendix D (common
/// errors). Modernized with error types, stack traces, `cause`, and a
/// reproduce, narrow, fix, confirm routine instead of alert() debugging.
final CurriculumModule level9Module1 = CurriculumModule(
  id: 'l9_m1_debugging_errors',
  level: CurriculumLevel.level9Advanced,
  title: 'Module 1: Debugging & Errors',
  description: 'Read what an error is telling you, then find the cause with a method instead of guesses.',
  lessons: const [
    Lesson(
      id: 'l9_debugging_errors',
      contentVersion: 1,
      level: CurriculumLevel.level9Advanced,
      moduleId: 'l9_m1_debugging_errors',
      moduleTitle: 'Module 1: Debugging & Errors',
      orderIndex: 31,
      title: 'Read the Error, Then Find the Cause',
      subtitle: 'Error names, messages and stack traces; reproduce, narrow down, fix, confirm',
      estimatedMinutes: 22,
      prerequisiteLessonIds: [
        'l1_syntax_statements',
        'l2_source_processing_call_stack',
      ],
      analogy: 'An error is a smoke alarm that tells you which room it is in. The name says what kind of fire (TypeError: something was the wrong kind of value), the message says what was burning, and the stack trace is the list of rooms you walked through to get there. You do not repaint the whole house: you go to the room, find what is burning, and put out that one thing.',
      tokenDefinitions: {
        'Error': 'Built-in constructor for errors. Every error has a name and a message.',
        'TypeError': 'Thrown when a value is the wrong kind for an operation, such as reading a property of null.',
        'ReferenceError': 'Thrown when code uses a name that does not exist or is still in its dead zone.',
        'SyntaxError':
            'Thrown when code or text (such as JSON) cannot be parsed.',
        'RangeError': 'Thrown when a value is outside the allowed range, such as an invalid array length.',
        'name':
            'Property of an error giving its type, for example "TypeError".',
        'message': 'Property of an error describing what went wrong. Wording differs between browsers.',
        'stack': 'Text listing the chain of calls that led to the error, newest first. Not standard, but available in all major engines.',
        'cause': 'Option passed to new Error(message, { cause }) to keep the original error inside a new one.',
        'throw': 'Statement that stops the current function and hands an error to the nearest catch.',
        'try': 'Block whose errors are caught by the following catch.',
        'catch': 'Block that receives an error thrown inside try.',
        'finally': 'Block that runs after try and catch whether or not an error happened.',
        'instanceof': 'Operator that checks whether an object was made by a constructor, such as error instanceof TypeError.',
        'slice': 'Array method returning a copy of part of an array. Negative numbers count from the end.',
        'JSON': 'Built-in object with parse and stringify for reading and writing JSON text.',
      },
      keyTerms: {
        'Stack trace': 'The list of function calls that were running when an error was thrown, newest first.',
        'Reproduce': 'Make the bug happen again on purpose, with the smallest input that shows it.',
        'Root cause': 'The first wrong value or decision, not the place where the program finally failed.',
        'Error type': 'The kind of failure, given by the error’s name, which narrows where to look.',
        'Minimal example':
            'The shortest code and input that still show the bug.',
      },
      introduction: 'Every programmer meets errors daily; the skill is reading them. An error’s name tells you the kind of problem, its message tells you what went wrong, and its stack trace shows which calls led there. With those three clues and a simple routine (reproduce, narrow down, fix, confirm) most bugs are found in minutes instead of hours.',
      problemSolved: 'Without a method, debugging becomes guessing: changing lines at random, adding pop-ups, or hiding errors so the page looks fine. This lesson turns an error into a set of clues and gives you a repeatable way to find the real cause.',
      whyJsNeedsIt: 'JavaScript runs on many browsers and devices with real user data you did not plan for: empty strings, null, missing fields. Errors are how the engine tells you an assumption failed, and the same habits work in any language you learn next.',
      commonMisunderstandings: [
        'The line where an error appears is not always where the bug is. A null created earlier often fails later, where it is used.',
        '“Cannot read properties of undefined (reading ‘name’)” is about the value before .name, not about name itself.',
        'TypeError and ReferenceError are different: a TypeError means the value exists but is the wrong kind; a ReferenceError means the name itself is unknown.',
        'Error messages are worded differently in different browsers, but error names such as TypeError are the same everywhere.',
        'An empty catch block hides bugs. Catch only where you can do something useful, and keep the original error.',
        'Changing several things at once makes it impossible to know which change fixed the bug.',
        'A bug is not fixed until the case that failed has been run again and passes.',
      ],
      mentalModel: MentalModelDiagram(
        title: 'Clues first, then a routine',
        caption: 'Read the name, message and stack, then reproduce, narrow down, fix one thing, and confirm.',
        asciiOrSteps: 'error → name (what kind) + message (what) + stack (where from) → reproduce → narrow down → fix one cause → run the failing case again',
        connections: 'Level 1 Module 1 separated syntax errors from runtime errors, and Level 2 Module 1 showed the call stack. A stack trace is a printed copy of that call stack at the moment of the error.',
        steps: [
          'Read the error name and message: they say what kind of thing went wrong.',
          'Follow the stack trace from the top to the first line of your own code.',
          'Reproduce the bug with the smallest input that still shows it.',
          'Change one thing, then run the failing case again to confirm the fix.',
        ],
      ),
      demoCode: r'''function doublePrice(item) {
  return item.price * 2;
}
const cart = [{ price: 100 }, null];
for (const item of cart) {
  try {
    console.log(doublePrice(item));
  } catch (error) {
    console.log(error.name + ': ' + error.message);
    console.log(error instanceof TypeError);
  }
}''',
      demoLineNotes: [
        CodeLineNote(
          lineLabel: 'Line 1',
          explanation: 'A function that expects an object with a price.',
        ),
        CodeLineNote(
          lineLabel: 'Line 2',
          explanation: 'It reads item.price, which fails if item is null.',
        ),
        CodeLineNote(lineLabel: 'Line 3', explanation: 'The function ends.'),
        CodeLineNote(
          lineLabel: 'Line 4',
          explanation:
              'The second entry is null: the kind of data real apps receive.',
        ),
        CodeLineNote(
          lineLabel: 'Line 5',
          explanation: 'Each item is processed in turn.',
        ),
        CodeLineNote(
          lineLabel: 'Line 6',
          explanation: 'Errors thrown inside try are caught below.',
        ),
        CodeLineNote(
          lineLabel: 'Line 7',
          explanation: 'The first item prints 200.',
        ),
        CodeLineNote(
          lineLabel: 'Line 8',
          explanation: 'For null, the read throws and control jumps here.',
        ),
        CodeLineNote(
          lineLabel: 'Line 9',
          explanation: 'The name says what kind; the message says what was read from what.',
        ),
        CodeLineNote(
          lineLabel: 'Line 10',
          explanation:
              'instanceof confirms it is a TypeError, which code can check.',
        ),
        CodeLineNote(
          lineLabel: 'Line 11',
          explanation: 'The catch block ends; the loop carries on.',
        ),
        CodeLineNote(
          lineLabel: 'Line 12',
          explanation: 'The loop ends. One bad item did not stop the others.',
        ),
      ],
      demoExpectedOutput: "200\nTypeError: Cannot read properties of null (reading 'price')\ntrue",
      demoWhyItOccurs: 'Reading a property of null is not allowed, so the engine throws a TypeError. The message names the value (null) and the property (price), which points straight at the cause: an item that is null. This wording is from Chrome and Android WebView; Firefox says “item is null”, but the name TypeError is the same everywhere.',
      workedExamples: [
        WorkedExample(
          title: 'Keep the original error when adding context',
          code: r'''function parsePrice(text) {
  const value = Number(text);
  if (Number.isNaN(value)) throw new RangeError(`Not a price: "${text}"`);
  return value;
}
function loadOrder(row) {
  try { return { total: parsePrice(row.total) }; }
  catch (error) { throw new Error(`Order ${row.id} failed`, { cause: error }); }
}
try { loadOrder({ id: 7, total: 'ten' }); } catch (e) { console.log(e.message, '<-', e.cause.message); }''',
          expectedOutput: 'Order 7 failed <- Not a price: "ten"',
          explanation: 'The outer error says which order failed; its cause keeps the inner error that says why. Logging both gives the whole story without losing the original stack trace.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'Turns text into a number.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'Number("ten") gives NaN.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'A clear error with the bad text in its message.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'Good input returns the number.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'The function ends.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: 'Loads one order row.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation: 'Tries to parse the total.',
            ),
            CodeLineNote(
              lineLabel: 'Line 8',
              explanation:
                  'Adds which order failed, keeping the original as cause.',
            ),
            CodeLineNote(
              lineLabel: 'Line 9',
              explanation: 'The function ends.',
            ),
            CodeLineNote(
              lineLabel: 'Line 10',
              explanation:
                  'Prints the context and the original reason together.',
            ),
          ],
        ),
        WorkedExample(
          title: 'Reproduce with the smallest input, then test the edges',
          code: r'''function lastItems(list, count) {
  return list.slice(list.length - count - 1);
}
console.log(JSON.stringify(lastItems([1, 2, 3, 4], 2)));
const lastItemsFixed = (list, count) => (count > 0 ? list.slice(-count) : []);
console.log(JSON.stringify(lastItemsFixed([1, 2, 3, 4], 2)));
console.log(JSON.stringify(lastItemsFixed([1, 2, 3, 4], 0)));
console.log(JSON.stringify(lastItemsFixed([], 3)));''',
          expectedOutput: '[2,3,4]\n[3,4]\n[]\n[]',
          explanation: 'A four-item list is enough to see the off-by-one: asking for 2 gives 3. The fix uses a negative start, but slice(-0) is slice(0) and would return everything, so the count of 0 is handled first. Testing 0 and an empty list after the fix is what catches that second bug.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'Meant to return the last count items.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'The extra - 1 starts one item too early.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'The function ends.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'The smallest input that shows the bug: three items instead of two.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'A negative start counts from the end; 0 is handled on its own.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: 'The failing case now passes.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation: 'An edge: zero items asked for.',
            ),
            CodeLineNote(
              lineLabel: 'Line 8',
              explanation: 'Another edge: an empty list.',
            ),
          ],
        ),
      ],
      prediction: PredictionPrompt(
        question: 'Reading length of null inside try, with a finally block. What prints?',
        code: r'''try {
  null.length;
} catch (error) {
  console.log(error.name);
} finally {
  console.log('done');
}''',
        options: [
          'TypeError then done',
          'ReferenceError then done',
          'TypeError',
          'done',
        ],
        correctIndex: 0,
        whyItOccurs: 'null is a value, so this is not a ReferenceError; reading a property of it is a TypeError, which catch prints. finally runs after try and catch whether or not an error happened, so “done” follows.',
        wrongOptionFeedback: {
          1: 'A ReferenceError is for unknown names. null is a known value of the wrong kind.',
          2: 'finally always runs after try and catch.',
          3: 'The catch block runs first, because the read throws.',
        },
      ),
      experiment: ExperimentPrompt(
        instructions: 'An order form with a hidden bug: the total is wrong. Use the clues on screen and in the Console to find and fix it. A page-wide error handler shows any thrown error with its name, message and line, the way a real app might report problems.',
        starterHtml: r'''<h1>Order total</h1>
<label>Books <input id="books" inputmode="decimal" value="12"></label>
<label>Delivery <input id="delivery" inputmode="decimal" value="3"></label>
<button id="add" type="button">Add up</button>
<button id="boom" type="button">Throw an error on purpose</button>
<p id="total" role="status"></p>
<pre id="report" hidden></pre>''',
        starterCss: r'''body { font: 16px sans-serif; padding: 12px; }
label { display: block; margin: 8px 0; }
input { font: inherit; width: 6em; }
button { min-height: 44px; margin: 4px 4px 4px 0; font: inherit; }
#report { background: #fef2f2; color: #7f1d1d; padding: 8px; white-space: pre-wrap; }''',
        starterJs: r'''const $ = (selector) => document.querySelector(selector);

// Shows every uncaught error on the page instead of hiding it.
window.addEventListener('error', (event) => {
  const report = $('#report');
  report.hidden = false;
  report.textContent = `${event.message}\nline ${event.lineno}`;
});

function total(values) {
  // BUG: input values are strings, so + joins them.
  return values.reduce((sum, value) => sum + value, 0);
}

$('#add').addEventListener('click', () => {
  const values = [$('#books').value, $('#delivery').value];
  console.log('values', values, values.map((v) => typeof v));
  const result = total(values);
  console.log('result', result, typeof result);
  $('#total').textContent = `Total: ${result}`;
});

$('#boom').addEventListener('click', () => {
  const order = null;
  console.log(order.total); // TypeError on purpose
});''',
        thingsToTry: [
          'Tap Add up. The total shows 0123 instead of 15. Read the two Console lines: what type are the values?',
          'Fix total() so it adds numbers, for example with Number(value), and tap Add up again to confirm.',
          'Clear the Delivery box and tap Add up. Is an empty box 0, or should the page ask for a number?',
          'Tap “Throw an error on purpose” and read the report: name, message and line point to the exact cause.',
        ],
      ),
      explanationSummary: 'An error’s name says what kind of thing went wrong, its message says what, and its stack trace says which calls led there. Reproduce the bug with the smallest input, follow the clues to the first wrong value, change one thing, and run the failing case again.',
      underlyingRule: 'When an operation cannot be done, the engine creates an Error object (TypeError, ReferenceError, SyntaxError, RangeError and others) and throws it. Throwing unwinds the call stack until a catch receives the error; if none does, the page’s error event reports it. The error keeps its name, message and stack, and an error made with { cause } keeps the original too.',
      howToApplyElsewhere: 'Make failures loud and specific: throw errors with messages that include the bad value, keep the original as cause when adding context, and never leave a catch block empty. When something breaks, write down the smallest input that shows it, and keep it as a test once fixed (the next lesson).',
      legacyComparison: LegacyComparison(
        bookChapter: 'Chapter 19, Programming and JavaScript (and Appendix D, Common Errors)',
        legacyCode: r'''// Book-era style (paraphrased)
function total(a, b) {
  alert("a is " + a);   // debug by popping up values
  alert("b is " + b);
  return a + b;
}
// hide every error so the page "looks fine"
window.onerror = function () { return true; };''',
        modernCode: r'''// Today
function total(a, b) {
  console.log({ a, b });          // logs without stopping the page
  return Number(a) + Number(b);
}
window.addEventListener('error', (event) => {
  console.error(event.error);     // keep the name, message and stack
  showToast('Something went wrong. Your work is saved.');
});''',
        whatChanged: [
          'alert() stops the page for every value and loses them once closed. console.log keeps a record, shows objects in full and does not block.',
          'Swallowing every error hides real problems from you and from users. Report them and show a friendly message instead.',
          'Developer tools now offer breakpoints, step-by-step running and live variable views, so you can watch values change instead of guessing.',
          'Errors carry a name, a message, a stack trace and an optional cause, which together point to the call that failed.',
          'Small reproducible examples and tests replace “try it again and see”.',
        ],
      ),
      exercises: [
        LessonExercise(
          id: 'l9_debug_ex1',
          type: AssessmentType.multipleChoice,
          conceptTag: 'read_type_error',
          learningObjective: 'Read what a TypeError message points at.',
          instructions: 'The console shows: TypeError: Cannot read properties of undefined (reading \'name\'). What does it tell you?',
          options: [
            'The value before .name is undefined, so look at where that value came from',
            'The property is misspelled and should be Name',
            'A variable called name has not been declared',
            'There is a syntax error on that line',
          ],
          correctOptionIndex: 0,
          wrongOptionFeedback: {
            1: 'A misspelled property just gives undefined; it does not throw.',
            2: 'An unknown name would be a ReferenceError, not a TypeError.',
            3: 'Syntax errors stop the script before it runs; this happened while running.',
          },
          hints: [
            'TypeError means a value exists but is the wrong kind.',
            'Which value is being read from?',
          ],
          explanation: 'Something like user.name failed because user was undefined. The fix is wherever user should have been set, which may be far from this line.',
        ),
        LessonExercise(
          id: 'l9_debug_ex2',
          type: AssessmentType.debugging,
          conceptTag: 'off_by_one_and_empty',
          learningObjective:
              'Find and fix an off-by-one bug and an empty-input bug.',
          instructions: 'average(numbers) gives NaN for [2, 4, 6] and for an empty list. Fix it so average([2, 4, 6]) is 4, average([5]) is 5, and average([]) is 0.',
          starterCode: 'function average(numbers) {\n  let sum = 0;\n  for (let i = 1; i <= numbers.length; i++) sum += numbers[i];\n  return sum / numbers.length;\n}',
          behavioralTests: [
            BehavioralTestCase(
              description: 'averages a list correctly',
              assertionScript:
                  'return average([2, 4, 6]) === 4 && average([5]) === 5;',
            ),
            BehavioralTestCase(
              description: 'an empty list averages to 0',
              assertionScript: 'return average([]) === 0;',
            ),
          ],
          hints: [
            'Arrays start at index 0 and the last index is length - 1.',
            'What is 0 / 0? Handle an empty list before dividing.',
          ],
          referenceSolution: 'function average(numbers) {\n  if (numbers.length === 0) return 0;\n  let sum = 0;\n  for (let i = 0; i < numbers.length; i++) sum += numbers[i];\n  return sum / numbers.length;\n}',
          explanation: 'Starting at 1 skipped the first number and reading index length gave undefined, which turned the sum into NaN. 0 / 0 is also NaN, so the empty case needs its own answer.',
        ),
        LessonExercise(
          id: 'l9_debug_ex3',
          type: AssessmentType.codeCompletion,
          conceptTag: 'catch_with_result',
          learningObjective:
              'Turn a thrown error into a result the caller can check.',
          instructions: 'Complete safeParse(text). Return { ok: true, value } when JSON.parse succeeds, and { ok: false, error } with the error’s name when it throws.',
          starterCode: 'function safeParse(text) {\n  // return { ok: true, value } or { ok: false, error: name }\n}',
          behavioralTests: [
            BehavioralTestCase(
              description: 'good JSON gives its value',
              assertionScript: 'const r = safeParse(\'{"a":1}\'); return r.ok === true && r.value.a === 1;',
            ),
            BehavioralTestCase(
              description: 'bad JSON reports a SyntaxError',
              assertionScript: 'const r = safeParse(\'{bad\'); return r.ok === false && r.error === "SyntaxError";',
            ),
          ],
          hints: [
            'Put JSON.parse inside try.',
            'In catch, the error’s type is error.name.',
          ],
          referenceSolution: 'function safeParse(text) {\n  try {\n    return { ok: true, value: JSON.parse(text) };\n  } catch (error) {\n    return { ok: false, error: error.name };\n  }\n}',
          explanation: 'The caller gets one object to check instead of a crash, and the error’s name says what went wrong. Only JSON.parse is inside try, so other bugs are not hidden.',
        ),
      ],
    ),
  ],
);
