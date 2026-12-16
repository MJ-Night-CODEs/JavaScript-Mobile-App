import '../../domain/curriculum_models.dart';

/// Level 1, Module 1: How JavaScript Works, Runs, and Structures Code.
final CurriculumModule level1Module1 = CurriculumModule(
  id: 'l1_m1_runtime_syntax',
  level: CurriculumLevel.level1Foundations,
  title: 'Module 1: Runtime, HTML/CSS/JS & Syntax',
  description: 'What JavaScript is, where engines run it (browser vs Node.js), and how expressions, statements, and syntax rules work.',
  lessons: [
    Lesson(
      id: 'l1_what_is_js',
      contentVersion: 3,
      level: CurriculumLevel.level1Foundations,
      moduleId: 'l1_m1_runtime_syntax',
      moduleTitle: 'Module 1: Runtime, HTML/CSS/JS & Syntax',
      orderIndex: 1,
      title: 'What JavaScript Is & Where It Runs',
      subtitle: 'Engines, Browser vs Node.js, and HTML + CSS + JS together',
      estimatedMinutes: 8,
      analogy: 'Think of JavaScript as a recipe and the engine as a cook. The recipe describes steps; the host is the kitchen that supplies tools. A browser kitchen has a webpage and DOM tools, while a Node.js kitchen has server and file tools.',
      tokenDefinitions: const {
        'const': 'Keyword: declares a binding that cannot be reassigned. The object held by a const binding can still be changed.',
        'language': 'Variable name created by this lesson. It is the binding that stores the text value.',
        'host': 'Variable name created by this lesson. It stores which host the feature check detected.',
        'typeof': 'Unary operator: returns a string describing a value’s type; it can safely check an undeclared global name.',
        'document': 'Browser host global: represents the current HTML document. Node.js does not provide it by default.',
        'console': 'Host-provided object used to write diagnostic messages.',
        'log': 'Method on console that writes values to the host console.',
        '!==': 'Strict inequality operator: true when the two values are not the same value and type.',
      },
      keyTerms: const {
        'JavaScript Engine': 'A program (like V8 in Android WebView/Chrome or Node.js) that parses and executes JavaScript code.',
        'Host Environment': 'The surrounding platform (Browser or Node.js) that provides extra APIs such as `document` or `fs`.',
        'DOM': 'Document Object Model—the live tree of objects a browser builds from HTML so JavaScript can inspect and update the page.',
      },
      introduction: 'JavaScript is a programming language whose engine can run in several places. The language itself can calculate with numbers and strings, create functions and objects, and make decisions. A host environment surrounds the engine and supplies extra tools. A browser provides a page and its DOM; Node.js provides server and operating-system APIs. The same core JavaScript can run in either place, but code that asks for `document` needs a browser-like host.',
      problemSolved: 'Before JavaScript, web pages were static documents: every small interaction required reloading a full page from a server. JavaScript lets code run directly on the user’s device to respond instantly to clicks, validate input, and update HTML.',
      whyJsNeedsIt: 'Separating the language rules from host APIs lets JavaScript work on phones, in desktop browsers, and on servers. The engine reads and runs the language; the host decides which outside capabilities are available.',
      commonMisunderstandings: const [
        'JavaScript is NOT related to Java—they have different type systems, memory models, and runtimes.',
        '`console.log` and `document.querySelector` are host APIs provided by the runtime, not part of pure ECMAScript syntax.',
        'Node.js does not include `document` or `window` by default because it has no browser page. A package can add a simulated DOM, but that is an extra host capability.',
      ],
      mentalModel: const MentalModelDiagram(
        title: 'Core Language vs Host Environment',
        caption: 'Your JS code runs inside an engine (V8), which receives extra capabilities from the host.',
        asciiOrSteps: '''
+-------------------------------------------------------+
| Host Environment                                      |
|  Browser WebView: window, document, fetch, events     |
|  Node.js Server:  process, fs, path, http             |
|   +-----------------------------------------------+   |
|   | JS Engine (V8):                               |   |
|   |  ECMAScript Core (let, const, functions,      |   |
|   |  arrays, objects, Promises, arithmetic)       |   |
|   +-----------------------------------------------+   |
+-------------------------------------------------------+''',
        connections: 'In Module 4 and Level 6 you will see how the Browser host exposes `document` and `fetch`, while Level 7 compares Browser ES Modules with Node.js CommonJS.',
        steps: [
          'Your source contains JavaScript language rules, such as const bindings, strings, and arithmetic.',
          'A JavaScript engine parses the source and evaluates its expressions and statements.',
          'The host supplies extra objects: a browser supplies document; Node.js supplies process and server APIs.',
          'Your code can use only the capabilities provided in the current host.',
        ],
      ),
      demoCode: '''
const language = 'JavaScript';
const host = typeof document !== 'undefined' ? 'Browser' : 'Non-browser';
console.log('Language:', language);
console.log('Host:', host);
console.log('2 + 3 =', 2 + 3);''',
      demoLineNotes: const [
        CodeLineNote(
          lineLabel: 'Line 1',
          explanation: '`const` is a keyword; `language` is the variable name; `=` assigns the string value. The quotes mark a string literal.',
        ),
        CodeLineNote(
          lineLabel: 'Line 2',
          explanation: '`typeof` safely checks the possibly absent `document` global. The conditional operator chooses `Browser` when it exists and `Non-browser` otherwise; `host` is the variable created here.',
        ),
        CodeLineNote(
          lineLabel: 'Lines 3–5',
          explanation: '`console` is supplied by the host; `log` is its method. Each call evaluates its arguments and writes a line. The final expression adds 2 and 3 before it is logged.',
        ),
      ],
      demoExpectedOutput: '''
Language: JavaScript
Host: Browser
2 + 3 = 5''',
      demoWhyItOccurs: 'In the app’s browser WebView, the browser host defines `document`, so the condition is true and the output is `Browser`. In Node.js, it would instead print `Host: Non-browser`. The engine evaluates each expression before passing its value to `console.log`.',
      workedExamples: const [
        WorkedExample(
          title: 'Core JavaScript works in either host',
          code: "const total = 2 + 3;\nconsole.log(total);",
          expectedOutput: '5',
          explanation: 'Numbers, addition, a const binding, and console output are available in common JavaScript hosts. The console object is provided by the host; the arithmetic and binding follow the language.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: '`const` declares the variable `total`; `2 + 3` is an expression that produces 5.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: '`console.log` asks the host console to display the current value of `total`.',
            ),
          ],
        ),
        WorkedExample(
          title: 'Check whether a browser page exists',
          code: "console.log(typeof document);",
          expectedOutput: 'In a browser: object\nIn Node.js: undefined',
          explanation: '`typeof` returns the string `undefined` for a name that has not been declared. In a browser, document exists and typeof reports `object`. The result depends on the host, so both outputs are valid in their stated environment.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: '`typeof document` is computed first; `console.log` then prints the resulting type string.',
            ),
          ],
        ),
      ],
      prediction: const PredictionPrompt(
        question: 'What do you expect JavaScript to log when checking `typeof window` inside Node.js (where no browser page exists)?',
        code: '''
const hasWindow = typeof window !== 'undefined';
console.log(typeof window, hasWindow);''',
        options: [
          'Throws a ReferenceError because window does not exist',
          '"undefined" false',
          '"object" true',
          '"null" false',
        ],
        correctIndex: 1,
        whyItOccurs: 'Unlike reading `window` directly, `typeof window` is specially guarded by ECMAScript to return the string `"undefined"` for undeclared globals instead of throwing.',
        wrongOptionFeedback: {
          0: 'Reading `window` directly throws ReferenceError in Node.js, but `typeof` is safe on undeclared identifiers.',
          2: '`window` only exists in browser environments, not in Node.js.',
          3: '`typeof` never returns `"null"`; for an undeclared identifier it returns `"undefined"`.',
        },
      ),
      experiment: const ExperimentPrompt(
        instructions: 'Run HTML, CSS, and JavaScript together in the sandbox. Try changing the button text or removing the CSS rule to see each layer’s distinct job.',
        starterHtml: '''
<main class="box">
  <h2 id="title">Static HTML</h2>
  <button id="btn">Activate JS</button>
</main>''',
        starterCss: '''
.box { padding: 16px; border: 2px solid #2563eb; border-radius: 10px; }
button { padding: 8px 14px; }''',
        starterJs: '''
const title = document.querySelector('#title');
const btn = document.querySelector('#btn');
console.log('Initial title:', title.textContent);
btn.addEventListener('click', () => {
  title.textContent = 'Updated by JavaScript!';
  console.log('Button clicked -> DOM updated');
});''',
        thingsToTry: [
          'Delete the CSS and re-run: notice HTML structure and JS behavior still work, only visual styling disappears.',
          'Change `#title` to `#missing` in JS and watch what error occurs when `.textContent` is accessed on `null`.',
        ],
      ),
      explanationSummary: 'HTML provides structure, CSS provides presentation, and JavaScript provides behavior by calling APIs exposed by its host environment.',
      underlyingRule: 'ECMAScript defines core computation and guards `typeof <undeclared>` to evaluate to `"undefined"`; host environments inject globals like `document` and `console`.',
      legacyComparison: LegacyComparison(
        bookChapter: 'Chapters 1–2, HTML and JavaScript primers',
        legacyCode: r'''<!-- Book-era style (paraphrased) -->
<HEAD>
<SCRIPT LANGUAGE="JavaScript">
<!-- hide script from old browsers
document.write("Hello, visitor!");
// end hiding -->
</SCRIPT>
</HEAD>''',
        modernCode: r'''<!-- Today -->
<head>
  <script type="module" src="main.js"></script>
</head>
<body>
  <p id="greeting"></p>
</body>

// main.js (modules are deferred: the page is parsed first)
document.querySelector('#greeting').textContent = 'Hello, visitor!';''',
        whatChanged: [
          'The LANGUAGE attribute is obsolete. JavaScript is the default, and type="module" opts into modern modules.',
          'The <!-- hide from old browsers --> trick protected browsers from 1995 that could not run scripts. No current browser needs it.',
          'document.write inserts markup while the page is still loading and can wipe the whole page if called later. Updating a specific element with textContent is predictable and safe.',
          'Scripts in the head used to block page rendering. Module scripts (or defer) run after the HTML is parsed, so the element they need already exists.',
        ],
      ),
      howToApplyElsewhere: 'When writing reusable utility modules, keep pure logic independent of `document` so it can run anywhere, and isolate DOM calls at the edges.',
      exercises: const [
        LessonExercise(
          id: 'l1_what_is_js_ex1',
          type: AssessmentType.multipleChoice,
          conceptTag: 'host_environment',
          learningObjective: 'Distinguish core JavaScript capabilities from browser host APIs.',
          instructions: 'Which feature comes from the Browser host environment rather than core ECMAScript?',
          options: [
            'Array.prototype.map',
            'document.querySelector',
            'const and let bindings',
            'Math.max',
          ],
          correctOptionIndex: 1,
          wrongOptionFeedback: {
            0: '`Array.prototype.map` is built into core ECMAScript and works in both browsers and Node.js.',
            2: '`const` and `let` are core JavaScript language syntax.',
            3: '`Math` is a built-in ECMAScript object available in every JS runtime.',
          },
          hints: [
            'Ask yourself: does this feature require a visual web page?',
            'Node.js runs JavaScript on servers without HTML pages.',
          ],
          explanation: '`document` is part of the Browser DOM API, provided by the browser host environment rather than core ECMAScript.',
        ),
        LessonExercise(
          id: 'l1_what_is_js_ex2',
          type: AssessmentType.codeCompletion,
          conceptTag: 'first_program',
          learningObjective:
              'Write a function returning a greeting string using core JS.',
          instructions: 'Write a function `greet(name)` that returns `"Hello, <name>!"` (for example, `greet("Ada")` returns `"Hello, Ada!"`).',
          starterCode: '''
function greet(name) {
  // Return the greeting string
}''',
          behavioralTests: [
            BehavioralTestCase(
              description: 'greet("Ada") returns "Hello, Ada!"',
              assertionScript: 'const res = greet("Ada"); return { passed: res === "Hello, Ada!", detail: "Got: " + JSON.stringify(res) };',
            ),
            BehavioralTestCase(
              description: 'greet("JS") returns "Hello, JS!"',
              assertionScript: 'const res = greet("JS"); return { passed: res === "Hello, JS!", detail: "Got: " + JSON.stringify(res) };',
            ),
          ],
          hints: [
            'Use `return` inside `greet`—`console.log` only prints and returns `undefined`.',
            'You can return `"Hello, " + name + "!"` or `` `Hello, \${name}!` ``.',
          ],
          referenceSolution: '''
function greet(name) {
  return `Hello, \${name}!`;
}''',
          explanation: 'Functions send values back to callers with `return`. Logging with `console.log` writes to the console but returns `undefined`.',
        ),
        LessonExercise(
          id: 'l1_what_is_js_ex3',
          type: AssessmentType.conceptExplanation,
          conceptTag: 'browser_vs_node',
          learningObjective: 'Explain in your own words why Node.js cannot manipulate a webpage DOM directly.',
          instructions: 'In 2–3 sentences, explain why `document.getElementById("app")` works in a browser WebView but throws `ReferenceError` in Node.js.',
          referenceSolution: 'Core JavaScript does not include `document`; the browser host creates the DOM from HTML and attaches `document` to the global environment. Node.js is a server/CLI host without an HTML page or DOM engine, so `document` is never defined there.',
          selfCheckCriteria: [
            'I distinguished core JavaScript (ECMAScript) from the host environment.',
            'I explained that `document` is provided by the browser DOM, not Node.js.',
          ],
        ),
      ],
    ),
    Lesson(
      id: 'l1_syntax_statements',
      contentVersion: 2,
      level: CurriculumLevel.level1Foundations,
      moduleId: 'l1_m1_runtime_syntax',
      moduleTitle: 'Module 1: Runtime, HTML/CSS/JS & Syntax',
      orderIndex: 2,
      title: 'Statements, Expressions & Errors',
      subtitle: 'How JS parses statements vs expressions, comments & syntax vs runtime errors',
      estimatedMinutes: 8,
      analogy: 'A syntax check is like checking a whole play script before opening night: a broken sentence can stop the performance before it begins. A runtime error is like a prop breaking during the performance: earlier scenes may already have happened.',
      tokenDefinitions: const {
        'const': 'Keyword: declares a binding that cannot be reassigned.',
        'price': 'Variable name created by this code; it holds the result of the addition.',
        'console': 'Host-provided object for diagnostic output.',
        'log': 'Method on console that writes values to the console.',
        'return': 'Keyword that ends a function call and sends a value back to its caller.',
        '+': 'Addition operator here: it evaluates the numbers and produces their sum.',
        'typeof':
            'Operator that evaluates to a string naming the type of a value.',
      },
      prerequisiteLessonIds: const ['l1_what_is_js'],
      keyTerms: const {
        'Expression': 'A piece of code that evaluates to a value (e.g. `2 + 3`, `x * 10`, `fn()`).',
        'Statement': 'A unit of instruction that performs an action (e.g. `let x = 5;`, `if (...) {}`, `return x;`).',
        'SyntaxError':
            'Caught during parsing BEFORE any line of the file executes.',
        'Runtime Error': 'Occurs while executing valid syntax (e.g. ReferenceError or TypeError).',
      },
      introduction: 'JavaScript source has grammar, just like a written sentence has rules. Before a script starts, the engine parses it: it checks the grammar and prepares a structure it can execute. During execution, statements do work and expressions produce values. For example, `2 + 3` produces 5, while `console.log(5)` is an instruction to display that value. A syntax mistake prevents that script from starting; a runtime error happens after valid code has begun running.',
      problemSolved: 'Distinguishing parsing from execution helps you debug immediately: a SyntaxError means the file never even started running, whereas a Runtime Error happened at a specific execution step.',
      whyJsNeedsIt: 'The distinction lets JavaScript combine small value-producing pieces inside larger instructions. Expressions fit where a value is needed, such as an assignment or template placeholder; statements organize actions and control flow.',
      commonMisunderstandings: const [
        'Thinking a file with a parse-time SyntaxError will run earlier lines first. For a script parsed as one unit, a syntax failure means its statements do not start executing.',
        'Putting a line break immediately after `return`: automatic semicolon insertion can make the function return `undefined` before reaching the next line.',
      ],
      mentalModel: const MentalModelDiagram(
        title: 'Two-Phase Script Processing',
        caption: 'Parsing happens before execution—SyntaxErrors halt Phase 1.',
        asciiOrSteps: '''
Source Code
   |
   v
[1. Parse & Compile] ---> SyntaxError? ---> STOP! Nothing runs.
   | (valid syntax)
   v
[2. Execute Statements] -> Runtime Error? -> Stops at failing line.''',
        connections: 'In Level 2 (Internal Mechanics), you will dive deeper into how Phase 1 also sets up variable scopes and hoisting.',
        steps: [
          'The engine reads the source and checks that its tokens fit JavaScript grammar.',
          'If parsing finds invalid syntax, the script cannot begin executing.',
          'If parsing succeeds, statements run in order and expressions are evaluated when needed.',
          'A runtime error can stop execution at the failing operation after earlier statements already ran.',
        ],
      ),
      demoCode: '''
// Single-line comment: ignored by the engine
/* Multi-line comment */
const price = 10 + 5; // `10 + 5` is an expression; the whole line is a statement
console.log('Price:', price);
// Expression inside template literal:
console.log(`Double: \${price * 2}`);''',
      demoLineNotes: const [
        CodeLineNote(
          lineLabel: 'Line 1',
          explanation: 'The `//` marker starts a single-line comment. The engine ignores its text as an instruction.',
        ),
        CodeLineNote(
          lineLabel: 'Line 2',
          explanation: 'The `/* ... */` markers enclose a block comment, also ignored as executable code.',
        ),
        CodeLineNote(
          lineLabel: 'Line 3',
          explanation: '`const` is a keyword, `price` is the variable name, and `10 + 5` is an expression producing 15. The declaration statement stores that value.',
        ),
        CodeLineNote(
          lineLabel: 'Line 4',
          explanation: '`console.log` is a host-provided output method. It prints the label and current value of `price`.',
        ),
        CodeLineNote(
          lineLabel: 'Line 5',
          explanation: 'This comment labels the next line for the reader; it does not change what the engine does.',
        ),
        CodeLineNote(
          lineLabel: 'Line 6',
          explanation: 'The comment on line 5 is not executed. On line 6, the template literal is a string; `\${price * 2}` evaluates the multiplication expression and inserts 30 before `console.log` prints it.',
        ),
      ],
      demoExpectedOutput: '''
Price: 15
Double: 30''',
      demoWhyItOccurs: 'It prints the current price, then doubles it. Parsing succeeds, and the statements run from top to bottom.',
      workedExamples: const [
        WorkedExample(
          title: 'An expression produces a value',
          code: "const result = (4 + 2) * 3;\nconsole.log(result);",
          expectedOutput: '18',
          explanation: 'The inner addition produces 6, then multiplication produces 18. The first line is a declaration statement containing an expression; the second is a call expression used as an instruction.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: '`(4 + 2) * 3` evaluates to 18, then the declaration stores it in the variable `result`.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: '`console.log(result)` displays the value. `console` is supplied by the host; `log` is its method.',
            ),
          ],
        ),
        WorkedExample(
          title: 'Valid syntax can still fail while running',
          code: "console.log('First');\nconsole.log(typeof missingName);",
          expectedOutput: 'First\nundefined',
          explanation: '`typeof` safely checks an undeclared identifier. Remove typeof and the second line throws a ReferenceError after First has already been logged. That is a runtime error, because parsing accepted the code.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation:
                  'A valid call expression runs first and displays First.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: '`typeof missingName` evaluates to the string `undefined` without reading the absent variable normally.',
            ),
          ],
        ),
      ],
      prediction: const PredictionPrompt(
        question: 'What do you expect JavaScript to log when line 1 is valid, but line 2 has an unclosed parenthesis (`console.log("hi"`), causing a SyntaxError?',
        code: '''
console.log('Line 1 ran');
console.log('Unclosed' ''',
        options: [
          'Logs "Line 1 ran", then throws SyntaxError on line 2',
          'Nothing is logged; SyntaxError is thrown before line 1 executes',
          'Logs "Line 1 ran" and ignores line 2',
          'Logs "Unclosed"',
        ],
        correctIndex: 1,
        whyItOccurs: 'The JavaScript engine parses the entire script before executing line 1. Because line 2 fails parsing, execution never starts.',
        wrongOptionFeedback: {
          0: 'That is how a *runtime* error (like ReferenceError) behaves, not a SyntaxError.',
          2: 'JavaScript never silently skips invalid syntax.',
          3: 'Missing closing parenthesis prevents the script from parsing.',
        },
      ),
      experiment: const ExperimentPrompt(
        instructions: 'Test ASI and parsing in the sandbox: observe why `return` followed by a newline fails, then fix it by placing `{` on the same line.',
        starterHtml: '<p id="out">Check console output.</p>',
        starterCss: 'body { font-family: sans-serif; padding: 12px; }',
        starterJs: '''
function makeUser() {
  return
  {
    name: 'Ada'
  };
}
console.log('makeUser() returned:', makeUser());''',
        thingsToTry: [
          'Move `{` onto the same line as `return {` and observe the output change from `undefined` to `{ name: "Ada" }`.',
          'Add an intentional syntax typo on the last line and notice line 1 stops running too.',
        ],
      ),
      explanationSummary: 'Expressions produce values; statements perform actions. SyntaxErrors abort parsing before execution starts; Runtime errors occur mid-execution.',
      underlyingRule: 'ECMAScript Automatic Semicolon Insertion (ASI) treats `return` as a restricted production: a newline right after `return` inserts a semicolon, returning `undefined`.',
      howToApplyElsewhere: 'Always place opening `{` on the same line as `return`, and end statements consistently with `;` to prevent subtle ASI bugs.',
      exercises: const [
        LessonExercise(
          id: 'l1_syntax_ex1',
          type: AssessmentType.findTheError,
          conceptTag: 'asi_return',
          learningObjective: 'Identify an Automatic Semicolon Insertion bug in a return statement.',
          instructions: 'Why does `getPoint()` return `undefined` instead of `{ x: 3, y: 4 }`?',
          codeSnippet: '''
function getPoint() {
  return
  { x: 3, y: 4 };
}''',
          options: [
            'Objects cannot be returned from functions without `new`.',
            'ASI inserts a semicolon right after `return` because of the newline.',
            'Semicolon is missing after `getPoint()`.',
            '`x` and `y` must be declared with `let`.',
          ],
          correctOptionIndex: 1,
          wrongOptionFeedback: {
            0: 'Functions routinely return plain object literals `{ ... }`.',
            2: 'Function declarations do not take a semicolon after `{ ... }`.',
            3: 'Object property keys (`x: 3`) are not variable declarations.',
          },
          hints: [
            'Look at the line break directly after the `return` keyword.',
            'JavaScript automatically ends a `return` statement if nothing follows it on the same line.',
          ],
          explanation: 'Because `return` is followed immediately by a newline, ASI inserts a semicolon: `return;`, returning `undefined`.',
        ),
        LessonExercise(
          id: 'l1_syntax_ex2',
          type: AssessmentType.predictOutput,
          conceptTag: 'syntax_vs_runtime',
          learningObjective: 'Distinguish runtime error execution from parse-time SyntaxError.',
          instructions: 'What happens when this valid-syntax script executes?',
          codeSnippet: '''
console.log('Start');
console.log(notDeclared);
console.log('End');''',
          options: [
            'Nothing logs because `notDeclared` is an error.',
            'Logs "Start", then throws ReferenceError and never logs "End".',
            'Logs "Start", "undefined", "End".',
            'Logs "Start" and "End".',
          ],
          correctOptionIndex: 1,
          wrongOptionFeedback: {
            0: 'Reading an undeclared variable is a Runtime ReferenceError, not a SyntaxError, so line 1 runs first.',
            2: 'Reading an undeclared identifier throws ReferenceError rather than evaluating to `undefined`.',
            3: 'Uncaught runtime exceptions halt execution unless caught by `try/catch`.',
          },
          hints: [
            'Is `console.log(notDeclared);` valid JavaScript syntax?',
            'Valid syntax passes Phase 1 parsing and fails only when Phase 2 reaches line 2.',
          ],
          explanation: 'The syntax is valid, so Phase 2 starts executing: line 1 logs `"Start"`, line 2 throws `ReferenceError: notDeclared is not defined`, and execution halts before line 3.',
        ),
      ],
    ),
  ],
);
