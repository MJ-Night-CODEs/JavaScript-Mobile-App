import '../../domain/curriculum_models.dart';

/// Level 2, Module 4: receiver binding and common invocation forms.
final CurriculumModule level2Module4 = CurriculumModule(
  id: 'l2_m4_this_invocation',
  level: CurriculumLevel.level2Mechanics,
  title: 'Module 4: this and Function Invocation',
  description:
      'See how call sites, strict mode, and invocation tools affect `this`.',
  lessons: const [
    Lesson(
      id: 'l2_this_function_invocation',
      contentVersion: 1,
      level: CurriculumLevel.level2Mechanics,
      moduleId: 'l2_m4_this_invocation',
      moduleTitle: 'Module 4: this and Function Invocation',
      orderIndex: 13,
      title: 'The Call Site Sets this',
      subtitle: 'Keep a method receiver or choose one explicitly',
      estimatedMinutes: 13,
      analogy: 'A normal function is like a tool that gets its current workbench from the person who calls it. Calling it through an object supplies that object; calling it alone supplies no receiver in strict mode. `bind` makes a tool remember one workbench.',
      tokenDefinitions: {
        'this': 'Keyword: refers to the receiver selected by this function call form.',
        'learner': 'Object binding: owns the `say` method in this example.',
        'say()': 'Method call: the member-call syntax supplies learner as the receiver.',
        'detached': 'Binding: stores the function without the original member-call receiver.',
        'call': 'Function method: invokes a function immediately with the first argument as this.',
        'apply': 'Function method: invokes a function immediately with a receiver and an array of arguments.',
        'bind': 'Function method: returns a new function with a fixed receiver (and optional leading arguments).',
        'new': 'Operator: creates an instance and calls a constructor with that new instance as this.',
      },
      keyTerms: {
        'Receiver': 'The object used as `this` for one function call.',
        'Method call':
            'A call written through an object property, such as `item.run()`.',
        'Detached call':
            'Calling a saved function without its original object as receiver.',
        'Strict mode': 'A JavaScript mode that leaves `this` undefined in a plain function call.',
        'Constructor call': 'Calling a constructor with `new`, which creates and initializes an instance.',
      },
      introduction: 'For an ordinary function, `this` is not chosen by where the function was written. The call form matters. `object.method()` supplies object as the receiver. A detached call has no object receiver; in strict mode its `this` is undefined. JavaScript also offers call, apply, bind, and new for explicit invocation patterns.',
      problemSolved: 'This rule explains why a method can work on an object and then fail after being copied into a callback or variable. It also gives clear tools for borrowing a method or fixing its receiver.',
      whyJsNeedsIt: 'Objects group data and methods, and browser APIs often pass functions around. Predicting the receiver helps avoid accidental context loss and makes constructors and reusable functions easier to understand.',
      commonMisunderstandings: [
        'An ordinary function’s `this` comes from its call form, not its definition location.',
        'Saving a method in a variable does not save the original object receiver.',
        'Arrow functions do not create their own `this`; they use the surrounding lexical value.',
        '`bind` returns a new function and does not run the original immediately.',
        'In a constructor call, the new instance is supplied as `this`.',
      ],
      mentalModel: MentalModelDiagram(
        title: 'Read the call syntax before reading this',
        caption:
            'Member call, plain call, and explicit receiver are different.',
        asciiOrSteps: 'object.method() → object receiver; fn() → undefined in strict mode; fn.call(object) → chosen receiver',
        connections: 'Closures from Module 3 remember lexical variables; ordinary `this` follows a separate call-site rule.',
        steps: [
          'Check whether the function is called through an object property.',
          'If it is a plain call in strict mode, its this value is undefined.',
          'Use call or apply to choose a receiver for this invocation, or bind to make a new fixed-receiver function.',
          'Use new for constructor functions; arrow functions inherit this lexically instead.',
        ],
      ),
      demoCode: ''''use strict';
const learner = {
  name: 'Ada',
  say() { return this.name; },
};
const detached = learner.say;
console.log(learner.say());
console.log(detached.call({ name: 'Lin' }));''',
      demoLineNotes: [
        CodeLineNote(
          lineLabel: 'Line 1',
          explanation: 'The directive enables strict mode for this script; a plain function call has undefined for this.',
        ),
        CodeLineNote(
          lineLabel: 'Line 2',
          explanation: '`learner` refers to an object that will own a method.',
        ),
        CodeLineNote(
          lineLabel: 'Line 3',
          explanation: 'The object stores a name property.',
        ),
        CodeLineNote(
          lineLabel: 'Line 4',
          explanation: '`say` is a method. Its ordinary-function this comes from the call form.',
        ),
        CodeLineNote(
          lineLabel: 'Line 5',
          explanation: 'This brace closes the object literal.',
        ),
        CodeLineNote(
          lineLabel: 'Line 6',
          explanation: '`detached` receives the function value, but this assignment does not keep learner as its receiver.',
        ),
        CodeLineNote(
          lineLabel: 'Line 7',
          explanation: 'Member-call syntax supplies learner as this, so the method returns Ada.',
        ),
        CodeLineNote(
          lineLabel: 'Line 8',
          explanation: '`call` invokes the detached function now and supplies a new object as this, so it returns Lin.',
        ),
      ],
      demoExpectedOutput: 'Ada\nLin',
      demoWhyItOccurs: 'The first call is written as learner.say(), so learner is the receiver. The second function is detached, but call explicitly supplies an object for this.',
      workedExamples: [
        WorkedExample(
          title: 'apply passes a list of arguments',
          code: ''''use strict';
function joinPair(left, right) {
  return this.label + ': ' + left + right;
}
const context = { label: 'Pair' };
console.log(joinPair.apply(context, ['A', 'B']));''',
          expectedOutput: 'Pair: AB',
          explanation: 'apply chooses the receiver and takes the function arguments in an array. The function runs immediately.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'Strict mode makes the receiver behavior explicit.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: '`joinPair` declares two ordinary parameters.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'The function reads label from the receiver and combines both arguments.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'The brace closes the function body.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation:
                  '`context` is the object that will be supplied as this.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: '`apply` calls now with context as this and A/B as left/right.',
            ),
          ],
        ),
        WorkedExample(
          title: 'bind makes a reusable receiver',
          code: ''''use strict';
function greet(greeting) {
  return greeting + ', ' + this.name;
}
const person = { name: 'Mina' };
const greetMina = greet.bind(person);
console.log(greetMina('Welcome'));''',
          expectedOutput: 'Welcome, Mina',
          explanation: 'bind returns a new function that uses person as its receiver whenever that new function is called.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'Strict mode prevents a missing receiver from silently becoming a global object.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: '`greet` takes the spoken greeting as an argument.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'It reads the name property from its receiver.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'The brace ends the function body.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: '`person` supplies the name that the method needs.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: '`bind` creates a new function with person fixed as this; it does not call greet yet.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation: 'The bound function receives Welcome and returns the final greeting.',
            ),
          ],
        ),
        WorkedExample(
          title: 'new creates the receiver; an arrow can keep it',
          code: '''function Meter(value) {
  this.value = value;
  this.read = () => this.value;
}
const meter = new Meter(7);
console.log(meter.read());''',
          expectedOutput: '7',
          explanation: '`new` creates the Meter instance and uses it as this during the constructor call. The arrow method captures that surrounding this.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: '`Meter` is used as a constructor with the new operator below.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'During a constructor call, this is the new instance, so the instance gets a value property.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'The arrow does not create its own this; it captures the constructor’s instance.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'The brace ends the constructor function.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: '`new` creates an instance, calls Meter with it as this, and stores the instance.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation:
                  'The arrow returns the instance value, which is displayed.',
            ),
          ],
        ),
      ],
      prediction: PredictionPrompt(
        question: 'What does each call display?',
        code: ''''use strict';
const item = { name: 'Book', read() { return this.name; } };
const read = item.read;
console.log(item.read());
console.log(read.call({ name: 'Map' }));''',
        options: [
          'Book then Book',
          'undefined then Map',
          'Book then Map',
          'ReferenceError both times',
        ],
        correctIndex: 2,
        whyItOccurs: 'The member call uses item as this. The detached function uses the receiver explicitly passed to call.',
        wrongOptionFeedback: {
          0: 'Saving the method does not preserve the item receiver.',
          1: 'The first call is a member call and returns the item name.',
          3: 'Both calls have a receiver: the item object and the object supplied to call.',
        },
      ),
      experiment: ExperimentPrompt(
        instructions: 'Save a method in a variable and call it in strict mode. Then compare call, apply, and bind.',
        starterHtml: '<p>Inspect the receiver chosen by each call form.</p>',
        starterCss: 'body { font-family: sans-serif; padding: 16px; }',
        starterJs: ''''use strict';
const badge = { text: 'Guest', show() { return this.text; } };
const show = badge.show;
console.log(show.call({ text: 'Visitor' }));''',
        thingsToTry: [
          'Replace call with apply and pass the function arguments as an array.',
          'Create a bound function and call it after storing it in a different variable.',
        ],
      ),
      explanationSummary: 'An ordinary function receives this from its invocation form. Member calls use the object, plain strict-mode calls use undefined, call/apply choose one for an immediate call, and bind returns a fixed-receiver function.',
      underlyingRule: 'For ordinary functions, inspect the call expression to find this. Arrow functions instead capture this from their surrounding lexical context. A constructor invoked with new receives the new instance.',
      howToApplyElsewhere: 'When a method is passed as a callback, bind it or wrap it in an arrow that calls it through its object if it needs that object. Prefer explicit factory or class patterns when constructor behavior is intended.',
      exercises: [
        LessonExercise(
          id: 'l2_this_ex1',
          type: AssessmentType.multipleChoice,
          conceptTag: 'this_call_site',
          learningObjective: 'Predict an ordinary function receiver.',
          instructions: 'In strict mode, what is `this` inside an ordinary function called as `work()`?',
          options: [
            'undefined',
            'The global object',
            'The function object',
            'The last object that used work',
          ],
          correctOptionIndex: 0,
          wrongOptionFeedback: {
            1: 'A plain call in strict mode does not substitute the global object.',
            2: 'A function call does not use the function itself as its receiver.',
            3: 'A prior call does not set the receiver for a later plain call.',
          },
          hints: [
            'This is an ordinary function call, not a member call.',
            'Strict mode does not provide a default global receiver.',
          ],
          explanation: 'A plain call to an ordinary function in strict mode gives its this value as undefined.',
        ),
        LessonExercise(
          id: 'l2_this_ex2',
          type: AssessmentType.codeCompletion,
          conceptTag: 'bind_receiver',
          learningObjective: 'Create a callback with a fixed receiver.',
          instructions: 'Complete `makeReader(object)` so it returns a function that reads `object.label` when called later.',
          starterCode: 'function makeReader(object) {\n  function read() { return this.label; }\n  // return a correctly bound function\n}',
          behavioralTests: [
            BehavioralTestCase(
              description: 'bound reader keeps its receiver',
              assertionScript: 'const read = makeReader({label: "page"}); return read() === "page";',
            ),
          ],
          hints: [
            'The returned function will be called without an object before the dot.',
            'Use bind to create a copy of read with object as its receiver.',
          ],
          referenceSolution: 'function makeReader(object) {\n  function read() { return this.label; }\n  return read.bind(object);\n}',
          explanation: 'The bound function keeps object as its receiver even when it is later called as a plain function.',
        ),
      ],
    ),
  ],
);
