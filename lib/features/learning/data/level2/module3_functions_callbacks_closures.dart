import '../../domain/curriculum_models.dart';

/// Level 2, Module 3: functions as values, callbacks, closures, and references.
final CurriculumModule level2Module3 = CurriculumModule(
  id: 'l2_m3_callbacks_closures',
  level: CurriculumLevel.level2Mechanics,
  title: 'Module 3: Functions, Callbacks & Closures',
  description: 'Pass functions as values and see how they remember their outer bindings.',
  lessons: const [
    Lesson(
      id: 'l2_functions_callbacks_closures',
      contentVersion: 1,
      level: CurriculumLevel.level2Mechanics,
      moduleId: 'l2_m3_callbacks_closures',
      moduleTitle: 'Module 3: Functions, Callbacks & Closures',
      orderIndex: 12,
      title: 'A Function Can Remember Its Workshop',
      subtitle: 'Use callbacks and keep lexical state alive with a closure',
      estimatedMinutes: 14,
      analogy: 'A callback is like handing a worker a small instruction card to use later. A closure is like that card carrying a note of the supplies and names from the workshop where it was made, even after the workshop has closed.',
      tokenDefinitions: {
        'makeCounter': 'Higher-order function: returns another function.',
        'start': 'Parameter: the starting number for one counter.',
        'value':
            'Closed-over binding: remains available to the returned function.',
        'return': 'Keyword: sends the inner function back to the caller.',
        'next':
            'Binding: holds the returned function so it can be called later.',
        'callback':
            'Parameter: a function value that another function will call.',
        'forEach': 'Method: calls the provided callback for each array item.',
        'item': 'Callback parameter: receives the current array element.',
      },
      keyTerms: {
        'First-class function': 'A function value that can be stored, passed to another function, or returned.',
        'Callback': 'A function supplied to another function so that function can call it.',
        'Higher-order function':
            'A function that takes a function as input, returns one, or both.',
        'Closure': 'A function together with access to the lexical bindings around where it was created.',
        'Lexical capture': 'Using a surrounding binding according to the function’s written location.',
      },
      introduction: 'Functions are values in JavaScript. A program can store one in a variable, pass it as an argument, or return one from another function. The created function looks up names from where it was written, not from wherever it is later called. That remembered access is what makes closures useful.',
      problemSolved: 'Callbacks let code describe an action without deciding exactly when it runs. Closures let that action keep private state or configuration between calls, even after its creating function has returned.',
      whyJsNeedsIt: 'Array methods use callbacks, event listeners run functions later, and many small APIs rely on closures for counters, settings, and private state. Knowing the rule makes these patterns predictable.',
      commonMisunderstandings: [
        'Passing `show` gives a function to another function; passing `show()` calls it immediately and passes its result.',
        'A closure keeps access to bindings, not a frozen copy of every value.',
        'A returned inner function can keep its outer lexical environment reachable.',
        'When an object is passed, the parameter receives a copy of the object reference; it can mutate the shared object, but reassigning the parameter does not replace the caller’s binding.',
      ],
      mentalModel: MentalModelDiagram(
        title: 'The function travels with lexical access',
        caption:
            'A callback can run later and still resolve names from its origin.',
        asciiOrSteps: 'outer call creates value → inner function captures access → outer returns → inner runs with that access',
        connections: 'The scope chain from Module 2 explains how the inner function finds `value` after makeCounter has returned.',
        steps: [
          'Call the outer function and create its parameter and local bindings.',
          'Create an inner function while those surrounding bindings are in scope.',
          'Return or pass the inner function as a value.',
          'When it runs later, lexical lookup can still reach the bindings it captured.',
        ],
      ),
      demoCode: '''function makeCounter(start) {
  let value = start;
  return function next() {
    value = value + 1;
    return value;
  };
}
const next = makeCounter(4);
console.log(next());
console.log(next());''',
      demoLineNotes: [
        CodeLineNote(
          lineLabel: 'Line 1',
          explanation: '`makeCounter` is a function that will create and return a second function.',
        ),
        CodeLineNote(
          lineLabel: 'Line 2',
          explanation: 'Each call gets a local `value` initialized from its own `start` argument.',
        ),
        CodeLineNote(
          lineLabel: 'Line 3',
          explanation: 'The inner function is created inside the scope containing `value`.',
        ),
        CodeLineNote(
          lineLabel: 'Line 4',
          explanation: 'Calling `next` updates the remembered binding by one.',
        ),
        CodeLineNote(
          lineLabel: 'Line 5',
          explanation:
              'The updated number becomes the result of this `next` call.',
        ),
        CodeLineNote(
          lineLabel: 'Line 6',
          explanation: 'This brace ends the inner function body.',
        ),
        CodeLineNote(
          lineLabel: 'Line 7',
          explanation: 'The inner function value is returned; the call to makeCounter can now finish.',
        ),
        CodeLineNote(
          lineLabel: 'Line 8',
          explanation: '`next` stores the function returned by makeCounter(4), along with its lexical access to value.',
        ),
        CodeLineNote(
          lineLabel: 'Line 9',
          explanation:
              'The first call changes value from 4 to 5 and displays 5.',
        ),
        CodeLineNote(
          lineLabel: 'Line 10',
          explanation: 'The same closure uses the updated binding, changes it to 6, and displays 6.',
        ),
      ],
      demoExpectedOutput: '5\n6',
      demoWhyItOccurs: 'makeCounter returns the inner function, but the inner function can still access its value binding. Each call updates that same binding, so the counter continues from 4 to 5 to 6.',
      workedExamples: [
        WorkedExample(
          title: 'A callback receives each item',
          code: '''const numbers = [2, 3, 4];
const doubled = numbers.map(function (number) {
  return number * 2;
});
console.log(doubled.join(', '));''',
          expectedOutput: '4, 6, 8',
          explanation: 'The function is passed to map rather than called at the call site. map calls it once for each number and collects the returned values.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: '`numbers` stores the input values.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: '`map` receives a function value as its callback.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'On each callback call, the current number is multiplied by two.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation:
                  '`return` provides one transformed value for the new array.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'The brace closes the callback function.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: '`map` returns the completed array, which is saved as doubled.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation:
                  'The result array is joined and displayed as readable text.',
            ),
          ],
        ),
        WorkedExample(
          title: 'Two closures keep separate state',
          code: '''function makeTag(prefix) {
  return function (word) {
    return prefix + ': ' + word;
  };
}
const warn = makeTag('Note');
const tip = makeTag('Tip');
console.log(warn('Save'));
console.log(tip('Try again'));''',
          expectedOutput: 'Note: Save\nTip: Try again',
          explanation: 'Each makeTag call creates its own prefix binding. The returned functions remember their own prefix.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: '`makeTag` takes a setting that will be kept by its returned function.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation:
                  'The returned function takes the later word argument.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'Its expression reads `prefix` from the surrounding makeTag call.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'This brace closes the inner function.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'This brace closes makeTag, which returns the inner function.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: '`warn` keeps the prefix Note.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation:
                  '`tip` comes from a separate call and keeps the prefix Tip.',
            ),
            CodeLineNote(
              lineLabel: 'Line 8',
              explanation: 'The warn closure combines Note with Save.',
            ),
            CodeLineNote(
              lineLabel: 'Line 9',
              explanation: 'The tip closure combines Tip with Try again.',
            ),
          ],
        ),
      ],
      prediction: PredictionPrompt(
        question: 'What values are displayed by this closure?',
        code: '''function makeBox() {
  let count = 0;
  return () => ++count;
}
const box = makeBox();
console.log(box(), box());''',
        options: ['0 0', '1 1', '1 2', 'undefined undefined'],
        correctIndex: 2,
        whyItOccurs: 'Both calls use the same captured count binding. The first prefix increment makes it 1; the second makes it 2.',
        wrongOptionFeedback: {
          0: 'The arrow returns the incremented count, not the starting value.',
          1: 'The closure preserves one changing binding; it does not reset count on each call.',
          3: 'The returned arrow function returns the result of the increment expression.',
        },
      ),
      experiment: ExperimentPrompt(
        instructions: 'Pass a callback to the array and change what it returns. Then create two counters and check whether their state is shared or separate.',
        starterHtml: '<p>Callbacks run supplied behavior; closures can keep state between runs.</p>',
        starterCss: 'body { font-family: sans-serif; padding: 16px; }',
        starterJs: '''const labels = ['a', 'b', 'c'];
labels.forEach(function (label) {
  console.log('item:', label);
});''',
        thingsToTry: [
          'Replace the callback with an arrow function and log a transformed label.',
          'Make two counters with different starting numbers and alternate their calls.',
        ],
      ),
      explanationSummary: 'Functions are values that can be passed and returned. A callback is called by the function receiving it. A closure keeps lexical access to surrounding bindings, which can provide private state across later calls.',
      underlyingRule: 'A function resolves free variable names through the lexical scopes where it was created. Returning the function does not erase bindings that the function can still reach.',
      howToApplyElsewhere: 'Use callbacks for reusable actions and closures for small pieces of independent state. When passing objects, remember that the reference value is copied: property mutation is shared, but reassigning the parameter is local.',
      exercises: [
        LessonExercise(
          id: 'l2_closure_ex1',
          type: AssessmentType.multipleChoice,
          conceptTag: 'closure_lexical_capture',
          learningObjective:
              'Identify which scope supplies a name to a returned function.',
          instructions: 'A function is created inside `makeLabel`, returned, and called later. Where does it look first for an unqualified name used in its body?',
          options: [
            'The lexical scope where it was created.',
            'The scope of whichever function calls it later.',
            'Only the global scope.',
            'A new unrelated scope each time.',
          ],
          correctOptionIndex: 0,
          wrongOptionFeedback: {
            1: 'JavaScript functions use lexical lookup based on where they were written.',
            2: 'Lookup can find local and enclosing bindings before reaching the global scope.',
            3: 'Each call has local parameters, but its outer lookup follows the function’s lexical origin.',
          },
          hints: [
            'The function carries access from its creation site.',
            'The later caller does not replace the function’s outer lexical environment.',
          ],
          explanation: 'A closure uses the lexical scopes where the function was created, then continues outward through that scope chain.',
        ),
        LessonExercise(
          id: 'l2_closure_ex2',
          type: AssessmentType.codeCompletion,
          conceptTag: 'closure_private_state',
          learningObjective:
              'Create a closure that remembers and updates a private value.',
          instructions: 'Write `makeStep(start)` to return a function that adds 2 to its remembered number on each call.',
          starterCode: 'function makeStep(start) {\n  // keep a local number\n  // return a function\n}',
          behavioralTests: [
            BehavioralTestCase(
              description: 'remembers its number across calls',
              assertionScript: 'const step = makeStep(1); return step() === 3 && step() === 5;',
            ),
            BehavioralTestCase(
              description: 'separate closures have separate numbers',
              assertionScript: 'const a = makeStep(0); const b = makeStep(10); return a() === 2 && b() === 12;',
            ),
          ],
          hints: [
            'Store start in a local let binding in makeStep.',
            'Return an inner function that updates the binding and then returns it.',
          ],
          referenceSolution: 'function makeStep(start) {\n  let value = start;\n  return function () {\n    value += 2;\n    return value;\n  };\n}',
          explanation: 'Each call to makeStep creates a separate value binding. Its returned function retains access and updates it on each call.',
        ),
      ],
    ),
  ],
);
