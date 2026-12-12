import '../../domain/curriculum_models.dart';

/// Level 2, Module 2: lexical scope, declaration behavior, and the TDZ.
final CurriculumModule level2Module2 = CurriculumModule(
  id: 'l2_m2_bindings_scope_hoisting',
  level: CurriculumLevel.level2Mechanics,
  title: 'Module 2: Bindings, Scope & Hoisting',
  description:
      'Trace where names are visible and when declarations can be used.',
  lessons: const [
    Lesson(
      id: 'l2_bindings_scope_hoisting',
      contentVersion: 1,
      level: CurriculumLevel.level2Mechanics,
      moduleId: 'l2_m2_bindings_scope_hoisting',
      moduleTitle: 'Module 2: Bindings, Scope & Hoisting',
      orderIndex: 11,
      title: 'Where a Name Can Be Used',
      subtitle: 'Follow scope boundaries and declaration timing',
      estimatedMinutes: 13,
      analogy: 'Think of scopes as rooms. A function can use names in its own room and look out into the rooms around it. It cannot look into a sibling room. Some names are reserved when the room is prepared, but `let` and `const` cannot be used until execution reaches their declaration.',
      tokenDefinitions: {
        'var': 'Keyword: declares a function-scoped binding that starts as undefined before its assignment runs.',
        'let': 'Keyword: declares a block-scoped binding that cannot be read before its declaration runs.',
        'const': 'Keyword: declares a block-scoped binding that must be initialized at declaration.',
        'function': 'Keyword: creates a function declaration that can be called before its textual position.',
        'score': 'Parameter: local to each call of `report`.',
        'status': 'Block-scoped binding: available inside the braces where it is declared.',
        'note': 'Function-scoped binding: declared with var, so it is available throughout `report`.',
      },
      keyTerms: {
        'Scope': 'The part of a program where a binding name can be accessed.',
        'Lexical scope':
            'Scope determined by where declarations and functions are written.',
        'Scope chain': 'The outward lookup path from the current scope to its enclosing scopes.',
        'Hoisting': 'A convenient name for declaration setup before statements execute; it does not mean every binding can already be read.',
        'Temporal dead zone': 'The time from entering a block until its let/const declaration executes; reading the binding then throws.',
      },
      introduction: 'A binding name has a region where it can be used. JavaScript uses braces and function boundaries to create different regions. When code asks for a name, lookup starts in the current region and moves outward. Declarations also have different setup rules, so the position of a line matters.',
      problemSolved: 'Scope explains why one variable is visible in one function but not another. Declaration timing explains why a `var` read may produce undefined while an early `let` read throws a ReferenceError.',
      whyJsNeedsIt: 'Small scopes keep temporary names from leaking across a program. Understanding setup and lookup also makes bugs like accidental globals, shadowed names, and early reads easier to diagnose.',
      commonMisunderstandings: [
        'Hoisting does not move source lines or mean every declaration is initialized at the top.',
        '`var` is function-scoped, not block-scoped; `let` and `const` are block-scoped.',
        'A let/const name exists in its block before its declaration runs, but reading it in that period throws.',
        'A const binding cannot be reassigned, though an object stored in it may still be mutated.',
      ],
      mentalModel: MentalModelDiagram(
        title: 'Look nearby, then outward',
        caption: 'A name belongs to a scope and follows its declaration rules.',
        asciiOrSteps: 'inner block → function → outer script; declaration kind controls visibility and readiness',
        connections: 'Function parameters and local variables from the previous module live in function scope.',
        steps: [
          'Find the braces or function that contain a declaration.',
          'Start name lookup in the current block or function.',
          'If the name is not there, continue through enclosing lexical scopes.',
          'Check whether the declaration has initialized before reading it.',
        ],
      ),
      demoCode: '''console.log(readCount());
var count = 3;
function readCount() {
  return count;
}
function report(score) {
  if (score > 0) {
    let status = 'ready';
    var note = 'checked';
    console.log(status, note);
  }
  console.log(note);
}
report(1);''',
      demoLineNotes: [
        CodeLineNote(
          lineLabel: 'Line 1',
          explanation: '`readCount` is callable here because its function declaration is initialized during declaration setup; it returns the current `count` value, which is undefined.',
        ),
        CodeLineNote(
          lineLabel: 'Line 2',
          explanation: 'This assignment gives the function-scoped `count` binding the number 3.',
        ),
        CodeLineNote(
          lineLabel: 'Line 3',
          explanation: '`readCount` is declared in the outer script scope.',
        ),
        CodeLineNote(
          lineLabel: 'Line 4',
          explanation:
              '`return` reads `count` from the enclosing script scope.',
        ),
        CodeLineNote(
          lineLabel: 'Line 5',
          explanation: 'This brace closes `readCount`.',
        ),
        CodeLineNote(
          lineLabel: 'Line 6',
          explanation:
              '`score` is a parameter binding local to each call of `report`.',
        ),
        CodeLineNote(
          lineLabel: 'Line 7',
          explanation:
              'The block runs because the argument 1 is greater than zero.',
        ),
        CodeLineNote(
          lineLabel: 'Line 8',
          explanation: '`status` is visible only inside this if block.',
        ),
        CodeLineNote(
          lineLabel: 'Line 9',
          explanation:
              '`note` uses var, so its scope is the whole `report` function.',
        ),
        CodeLineNote(
          lineLabel: 'Line 10',
          explanation: 'Both names are in scope inside this block, so the log displays ready and checked.',
        ),
        CodeLineNote(
          lineLabel: 'Line 11',
          explanation: 'This brace ends the if block; `status` is no longer visible below it.',
        ),
        CodeLineNote(
          lineLabel: 'Line 12',
          explanation: '`note` remains visible because var is function-scoped.',
        ),
        CodeLineNote(
          lineLabel: 'Line 13',
          explanation: 'This brace ends the function body.',
        ),
        CodeLineNote(
          lineLabel: 'Line 14',
          explanation: 'This call passes 1 into the local parameter `score`.',
        ),
      ],
      demoExpectedOutput: 'undefined\nready checked\nchecked',
      demoWhyItOccurs: 'The function declaration can be called before its line, but the var assignment has not happened yet, so count is undefined. Later, the if block creates a block-scoped status and a function-scoped note. After the block, only note is still available.',
      workedExamples: [
        WorkedExample(
          title: 'A block has its own let binding',
          code: '''let mood = 'calm';
{
  let mood = 'focused';
  console.log(mood);
}
console.log(mood);''',
          expectedOutput: 'focused\ncalm',
          explanation: 'The inner block declares a separate binding with the same name. It shadows the outer name only inside its braces.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation:
                  'The outer script scope gets a binding named `mood`.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'A new nested block begins.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'This block creates a different local `mood` that shadows the outer one.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation:
                  'Lookup finds the closest binding, so this displays focused.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'The nested block ends and its local binding is out of scope.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation:
                  'Lookup now finds the outer binding, so this displays calm.',
            ),
          ],
        ),
        WorkedExample(
          title: 'A let binding is not ready early',
          code: '''try {
  console.log(mode);
  let mode = 'quiet';
} catch (error) {
  console.log(error.name);
}
console.log('after');''',
          expectedOutput: 'ReferenceError\nafter',
          explanation: 'The block knows about `mode` from its start, so lookup does not fall through to an outer binding. But initialization has not run yet, so the early read throws and catch handles it.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation:
                  '`try` begins a block that contains a risky early read.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'The read happens before the let declaration initializes `mode`, so a ReferenceError is thrown.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'Execution never reaches this initialization during this run.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: '`catch` receives the thrown error.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'The error name is logged as ReferenceError.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: 'The catch block ends; handling the error lets the script continue.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation:
                  'This later statement still runs and displays after.',
            ),
          ],
        ),
      ],
      prediction: PredictionPrompt(
        question: 'What does the first log display?',
        code: '''console.log(amount);
var amount = 6;
console.log(amount);''',
        options: [
          '6 then 6',
          'undefined then 6',
          'ReferenceError then 6',
          'undefined then undefined',
        ],
        correctIndex: 1,
        whyItOccurs: 'The var binding exists with the value undefined before the assignment statement runs. The second log happens after that assignment.',
        wrongOptionFeedback: {
          0: 'The first log runs before the assignment to 6.',
          2: 'A var binding can be read before its assignment; it has the value undefined.',
          3: 'The assignment executes before the second log.',
        },
      ),
      experiment: ExperimentPrompt(
        instructions: 'Move the log before or after each declaration. Try var, let, and const separately; catch early-read errors so the rest of the experiment can continue.',
        starterHtml: '<p>Compare visibility with initialization timing.</p>',
        starterCss: 'body { font-family: sans-serif; padding: 16px; }',
        starterJs: '''function inspect() {
  console.log(value);
  var value = 'inside';
}
inspect();''',
        thingsToTry: [
          'Replace var with let, run it, and read the error. Then move the log below the let line.',
          'Put let inside an if block and try to log it after the closing brace.',
        ],
      ),
      explanationSummary: 'Scope sets where names can be read. Lookup starts locally and moves outward. Declaration setup and initialization are separate moments, and var, let, const, and function declarations follow different rules.',
      underlyingRule: 'var bindings are function-scoped and initialized to undefined during setup. let/const bindings are block-scoped and remain uninitialized until their declaration runs. Function declarations can be called before their source position.',
      howToApplyElsewhere: 'When a name seems surprising, mark the braces that contain it, find the nearest declaration, follow outward lookup, and check whether execution has reached its initialization line.',
      exercises: [
        LessonExercise(
          id: 'l2_scope_ex1',
          type: AssessmentType.multipleChoice,
          conceptTag: 'temporal_dead_zone',
          learningObjective: 'Explain an early read of a block-scoped binding.',
          instructions: 'Why does reading a let binding before its declaration throw instead of finding an outer binding with the same name?',
          options: [
            'The inner binding is in scope but not initialized yet.',
            'The outer binding is deleted when a block starts.',
            'let declarations are function-scoped.',
            'The JavaScript engine skips the whole block.',
          ],
          correctOptionIndex: 0,
          wrongOptionFeedback: {
            1: 'The outer binding remains; the inner declaration shadows it in its block.',
            2: 'let is block-scoped.',
            3: 'The engine enters the block and throws when the early read happens.',
          },
          hints: [
            'Separate being in scope from having an initialized value.',
            'The inner name shadows the outer name as soon as its block is entered.',
          ],
          explanation: 'The inner let binding is known in the block but cannot be read until its declaration executes. That interval is the temporal dead zone.',
        ),
        LessonExercise(
          id: 'l2_scope_ex2',
          type: AssessmentType.codeCompletion,
          conceptTag: 'lexical_scope_lookup',
          learningObjective:
              'Return a value from a nested function using an outer binding.',
          instructions: 'Complete `makeMessage()` so it returns the outer `greeting` followed by `" learner"`.',
          starterCode: 'const greeting = "Hello";\nfunction makeMessage() {\n  // return a message\n}',
          behavioralTests: [
            BehavioralTestCase(
              description: 'reads a name from the outer scope',
              assertionScript: 'return makeMessage() === "Hello learner";',
            ),
          ],
          hints: [
            'The function can look outward to the script scope.',
            'Return a string that combines greeting with the word learner.',
          ],
          referenceSolution: 'const greeting = "Hello";\nfunction makeMessage() {\n  return `\${greeting} learner`;\n}',
          explanation: 'Lexical lookup finds greeting in the enclosing script scope when the function runs.',
        ),
      ],
    ),
  ],
);
