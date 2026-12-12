import '../../domain/curriculum_models.dart';

/// Level 2, Module 1: how source execution uses contexts and stack frames.
final CurriculumModule level2Module1 = CurriculumModule(
  id: 'l2_m1_source_call_stack',
  level: CurriculumLevel.level2Mechanics,
  title: 'Module 1: Source Processing & Call Stack',
  description: 'Follow a script from its declarations through function calls and returns.',
  lessons: const [
    Lesson(
      id: 'l2_source_processing_call_stack',
      contentVersion: 1,
      level: CurriculumLevel.level2Mechanics,
      moduleId: 'l2_m1_source_call_stack',
      moduleTitle: 'Module 1: Source Processing & Call Stack',
      orderIndex: 10,
      title: 'A Script Runs Through Call Frames',
      subtitle: 'See how a function call pauses its caller and later returns',
      estimatedMinutes: 12,
      analogy: 'Imagine a cook following a recipe. The main recipe can pause to use a smaller recipe, finish it, then continue at the next step. JavaScript keeps a stack of those currently active calls.',
      tokenDefinitions: {
        'addTax': 'Function name: labels a reusable set of instructions.',
        'price': 'Parameter: a local name that receives the call argument.',
        'tax': 'Local binding: a value available inside this function call.',
        'return': 'Keyword: sends a result to the caller and ends this function call.',
        'addTax(20)': 'Function call: runs addTax with 20 as its argument.',
        'total': 'Binding: stores the value returned by addTax.',
        'console.log':
            'Host-provided function: displays a value for inspection.',
      },
      keyTerms: {
        'Source code': 'The instructions written by a programmer.',
        'Execution context': 'The current environment that tracks bindings and the code being evaluated.',
        'Call stack': 'The ordered list of active function calls; the most recent call finishes first.',
        'Stack frame': 'The call-specific record for a function that is currently running.',
        'Argument and parameter': 'An argument is supplied at the call; a parameter is the local name receiving it.',
      },
      introduction: 'A JavaScript engine does not jump randomly through a file. It processes source, establishes the information needed to run it, then evaluates statements in order. When a function is called, the engine tracks that call separately so it can use its parameters and locals, then return to the caller.',
      problemSolved: 'Without a model of active calls, nested functions can look like several lines running at once. The call stack explains which function is running now and where execution resumes after a return.',
      whyJsNeedsIt: 'The same rule works for a short calculation, a chain of helper functions, and many browser callbacks. It helps explain return values, stack traces, and errors caused by calls that never finish.',
      commonMisunderstandings: [
        'A function declaration does not run its body; calling the function runs it.',
        'A parameter is a local name for one call, not a permanent replacement for the argument.',
        'A caller pauses while a synchronous function runs, then resumes after that call returns.',
        'The call stack tracks active calls; it is not the same thing as all variables stored by the program.',
      ],
      mentalModel: MentalModelDiagram(
        title: 'Calls are stacked; returns unwind them',
        caption: 'The newest synchronous call is the next one to finish.',
        asciiOrSteps:
            'script frame → addTax frame → return 22 → script resumes',
        connections: 'Bindings and function parameters from Level 1 live inside the active execution of a function.',
        steps: [
          'The host starts evaluating the script and creates its top-level execution context.',
          'The script reaches a function call and pauses at that expression.',
          'A new call frame tracks the argument and local bindings while the function body runs.',
          'Return sends a value back, removes that active frame, and resumes the script after the call.',
        ],
      ),
      demoCode: '''function addTax(price) {
  const tax = price * 0.1;
  return price + tax;
}
const total = addTax(20);
console.log(total);''',
      demoLineNotes: [
        CodeLineNote(
          lineLabel: 'Line 1',
          explanation: 'This declares `addTax`; the body is stored as instructions and does not run yet.',
        ),
        CodeLineNote(
          lineLabel: 'Line 2',
          explanation: 'When called, the argument becomes the local parameter `price`; this line calculates a local `tax` value.',
        ),
        CodeLineNote(
          lineLabel: 'Line 3',
          explanation: '`return` computes 22, sends it back to the caller, and ends this call.',
        ),
        CodeLineNote(
          lineLabel: 'Line 4',
          explanation: 'The closing brace ends the function body; reaching it later returns control if no earlier return did.',
        ),
        CodeLineNote(
          lineLabel: 'Line 5',
          explanation: 'The script calls `addTax` with 20, waits for its frame to finish, then stores the returned 22.',
        ),
        CodeLineNote(
          lineLabel: 'Line 6',
          explanation: 'The script displays the saved result, 22.',
        ),
      ],
      demoExpectedOutput: '22',
      demoWhyItOccurs: 'The script calls addTax with 20. Inside that active call, tax is 2 and the returned sum is 22. The call ends, and the paused script stores and logs 22.',
      workedExamples: [
        WorkedExample(
          title: 'Nested calls finish from the inside out',
          code: '''function double(number) {
  return number * 2;
}
function addOne(number) {
  return double(number) + 1;
}
console.log(addOne(4));''',
          expectedOutput: '9',
          explanation: 'addOne pauses while double runs. double returns 8; addOne adds 1 and returns 9 to the script.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation:
                  '`double` is declared with a parameter for one call.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'The active call returns twice its argument.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'This brace ends the first function body.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation:
                  '`addOne` is declared and can call the earlier function.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'The inner `double` call runs first; then its result is increased by one.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: 'This brace ends `addOne`.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation: '`addOne(4)` returns 9, which is displayed.',
            ),
          ],
        ),
        WorkedExample(
          title: 'A return value moves back to its caller',
          code: '''function makeLabel(word) {
  return '[' + word + ']';
}
function showLabel(value) {
  const label = makeLabel(value);
  return label;
}
console.log(showLabel('ready'));''',
          expectedOutput: '[ready]',
          explanation: 'The inner function returns a string to showLabel. showLabel returns that value to the top-level script.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation:
                  '`makeLabel` receives a word in its own parameter binding.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: '`return` builds and sends the bracketed string to the caller.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'This brace closes `makeLabel`.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: '`showLabel` starts a second function with a separate local parameter.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: '`showLabel` pauses while `makeLabel` runs, then saves its returned string.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation:
                  'The saved string is returned to showLabel’s caller.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation: 'This brace closes `showLabel`.',
            ),
            CodeLineNote(
              lineLabel: 'Line 8',
              explanation:
                  'The outer call returns `[ready]`, which is displayed.',
            ),
          ],
        ),
      ],
      prediction: PredictionPrompt(
        question:
            'In what order do these synchronous calls display their labels?',
        code: '''function first() { console.log('first'); }
function second() { console.log('second'); }
console.log('begin');
first();
second();
console.log('done');''',
        options: [
          'first, second, begin, done',
          'begin, first, second, done',
          'begin, second, first, done',
          'begin, done, first, second',
        ],
        correctIndex: 1,
        whyItOccurs: 'The script logs begin, calls first and waits for it to return, calls second and waits, then logs done.',
        wrongOptionFeedback: {
          0: 'The top-level log runs before either function call.',
          2: 'The script calls first before it calls second.',
          3: 'Synchronous calls finish before the script reaches the next statement.',
        },
      ),
      experiment: ExperimentPrompt(
        instructions: 'Run the starter, then add one function call between `first()` and `second()`. Predict the call order before each run.',
        starterHtml: '<p>Watch how a paused caller resumes after each function returns.</p>',
        starterCss: 'body { font-family: sans-serif; padding: 16px; }',
        starterJs: '''function step(label) {
  console.log('enter ' + label);
  console.log('leave ' + label);
}
console.log('script start');
step('A');
step('B');
console.log('script end');''',
        thingsToTry: [
          'Add a helper that calls `step("inside")`, then call that helper from the script.',
          'Add a `return` value and log it after the call to see where the caller continues.',
        ],
      ),
      explanationSummary: 'A script evaluates statements in order. A synchronous function call creates active call state, runs its body, returns a value, and lets the caller continue.',
      underlyingRule: 'The most recently called synchronous function is the active frame on top of the call stack. It must return or throw before its caller can continue past that call.',
      howToApplyElsewhere: 'When reading nested code, start at the call site, follow one function body, note its return, then resume the paused caller. This is also a useful way to read a stack trace from the failing call outward.',
      exercises: [
        LessonExercise(
          id: 'l2_callstack_ex1',
          type: AssessmentType.multipleChoice,
          conceptTag: 'call_stack_order',
          learningObjective:
              'Identify which synchronous function call finishes first.',
          instructions: 'Function A calls function B. Which function must finish before A can continue after the call to B?',
          options: [
            'A',
            'B',
            'Both continue at once',
            'Neither function is active',
          ],
          correctOptionIndex: 1,
          wrongOptionFeedback: {
            0: 'A is paused at its call to B until B returns or throws.',
            2: 'Ordinary synchronous calls run one active frame at a time.',
            3: 'Both functions have active calls while B is running, with B on top.',
          },
          hints: [
            'Picture the stack as a pile: the newest call is on top.',
            'The top frame finishes before control returns to the one beneath it.',
          ],
          explanation:
              'B is the newest active call, so it returns before A continues.',
        ),
        LessonExercise(
          id: 'l2_callstack_ex2',
          type: AssessmentType.codeCompletion,
          conceptTag: 'call_return_values',
          learningObjective: 'Use a function return value in the caller.',
          instructions: 'Complete `withPrefix(text)` so it returns `"JS: "` followed by the supplied text.',
          starterCode:
              'function withPrefix(text) {\n  // return the prefixed text\n}',
          behavioralTests: [
            BehavioralTestCase(
              description: 'returns a prefixed word',
              assertionScript: 'return withPrefix("ready") === "JS: ready";',
            ),
            BehavioralTestCase(
              description: 'returns a prefixed empty string',
              assertionScript: 'return withPrefix("") === "JS: ";',
            ),
          ],
          hints: [
            'The function should send a value to its caller.',
            'Use `return` with string concatenation or a template literal.',
          ],
          referenceSolution:
              'function withPrefix(text) {\n  return `JS: \${text}`;\n}',
          explanation: 'The return expression becomes the result of the call, so the caller can store or display it.',
        ),
      ],
    ),
  ],
);
