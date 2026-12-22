import '../../domain/curriculum_models.dart';

/// Level 7, Module 1: ES modules, import and export.
///
/// Book connection: Chapter 2 (JavaScript primer), which loads several
/// external .js files with <script src> and shares everything through
/// global variables. Modernized with ES modules.
final CurriculumModule level7Module1 = CurriculumModule(
  id: 'l7_m1_es_modules',
  level: CurriculumLevel.level7Modules,
  title: 'Module 1: ES Modules',
  description:
      'Split code into files that say what they share and what they need.',
  lessons: const [
    Lesson(
      id: 'l7_es_modules',
      contentVersion: 1,
      level: CurriculumLevel.level7Modules,
      moduleId: 'l7_m1_es_modules',
      moduleTitle: 'Module 1: ES Modules',
      orderIndex: 31,
      title: 'One File, One Job: ES Modules',
      subtitle: 'export what other files may use, import what you need, keep the rest private',
      estimatedMinutes: 22,
      prerequisiteLessonIds: ['l2_bindings_scope_hoisting'],
      analogy: 'A module is a shop with a counter. Everything behind the counter belongs to the shop. The things on the counter are its exports: other shops can ask for them by name. A file that imports is a customer with a shopping list: it names the shop and the exact things it needs, and it can look at them but not swap them for something else.',
      tokenDefinitions: {
        'export': 'Marks a name in this file that other files may import.',
        'import': 'Brings named exports from another file into this one.',
        'from': 'Names the file to import from, called the module specifier.',
        'default': 'The one main export of a file, imported without braces.',
        'as': 'Gives an imported or exported name a different local name.',
        '* as': 'Imports every export of a file as one object, the module namespace.',
        'type="module"': 'Tells the browser a script is an ES module rather than a classic script.',
        'module scope':
            'The top-level scope of a module file. Names there are not global.',
        'specifier': 'The text after from, such as ./prices.js. Relative ones start with ./ or ../.',
        'strict mode': 'The stricter rules all modules follow, for example no accidental globals.',
        'Math.round': 'Rounds a number to the nearest whole number.',
        'typeof': 'Gives a value’s type as text, and "undefined" for an unknown name instead of an error.',
        'TypeError': 'The error thrown when a value is used in a way its type does not allow, such as assigning to an import.',
        'this':
            'At the top level of a module, this is undefined, not the window.',
      },
      keyTerms: {
        'Module': 'A JavaScript file with its own scope that shares only what it exports.',
        'Named export': 'An export with a name, imported with braces: import { VAT } from ...',
        'Default export': 'The single main export of a file, imported with any name and no braces.',
        'Module namespace': 'The object you get from import * as name: one property per export.',
        'Live, read-only binding': 'An import reads the exporting file’s variable itself, but cannot assign to it.',
      },
      introduction: 'Real programs are too big for one file. Splitting them is easy; the hard part is sharing. Old pages shared everything through global variables, so any file could break any other. ES modules fix that: each file is private by default, it exports the few names other files may use, and it imports exactly what it needs from named files. The browser reads those imports, loads the files in the right order and runs each one once.',
      problemSolved: 'Name clashes between files, scripts that only work in one particular order, and not knowing which file a function came from. With modules every name used in a file is either declared there or imported from a named file, so you can always find where it lives.',
      whyJsNeedsIt: 'JavaScript grew from small page scripts into whole applications. It had no way to split code into files until 2015, so people used global variables and naming tricks. ES modules are now the standard in browsers and in Node.js, and every modern tool, library and framework is built on them.',
      commonMisunderstandings: [
        'Importing a file does not share all its variables. Only exported names can be imported; the rest stay private.',
        'Top-level names in a module are not global. They do not appear on window, and other files cannot see them.',
        'Imports cannot be reassigned. They are read-only views of the exporting file’s variables, though an imported object can still be changed.',
        'A default export is not a named export called “default” that you use with braces; you import it without braces and choose any name.',
        'The ./ in "./prices.js" matters. Without it, the browser treats the name as a package and refuses to load it.',
        'Module scripts do not run immediately where they appear. Like defer, they run after the page has been read.',
        'Modules do not load from file:// pages. They need a web server, which this app’s sandbox provides.',
      ],
      mentalModel: MentalModelDiagram(
        title: 'Files that share on purpose',
        caption: 'The browser follows the imports, links the names, then runs each file once.',
        asciiOrSteps: 'main.js ──import { VAT, withVat }──▶ prices.js\n   │                                   VAT, withVat: exported\n   │                                   note: private\n   └── runs after prices.js has run',
        connections: 'Level 2 Module 2 showed that each function has its own scope. A module gives a whole file its own scope in the same way. Level 9 Module 4 showed the sandbox’s security rules, which is why every module here is a separate file loaded from the app, never inline code.',
        steps: [
          'Each file is a module with its own top-level scope.',
          'export marks the few names other files may use.',
          'import names a file and the exports it needs; the browser loads and links every file before running any.',
          'Each module runs once, top to bottom. Its imports are read-only views of the other file’s variables.',
        ],
      ),
      demoCode: r'''// file: prices.js
export const VAT = 0.18;
export function withVat(amount) {
  return Math.round(amount * (1 + VAT));
}
const note = 'only inside prices.js';
// file: main.js
import { VAT, withVat } from './prices.js';
console.log('VAT is', VAT);
console.log(withVat(1000));
console.log(typeof note);''',
      demoLineNotes: [
        CodeLineNote(
          lineLabel: 'Line 1',
          explanation: 'The first file, prices.js. In the sandbox each file is a real, separate file.',
        ),
        CodeLineNote(
          lineLabel: 'Line 2',
          explanation: 'A named export: other files may import VAT.',
        ),
        CodeLineNote(
          lineLabel: 'Line 3',
          explanation: 'Functions can be exported the same way.',
        ),
        CodeLineNote(
          lineLabel: 'Line 4',
          explanation: 'It uses VAT from its own file and rounds the result.',
        ),
        CodeLineNote(lineLabel: 'Line 5', explanation: 'withVat ends.'),
        CodeLineNote(
          lineLabel: 'Line 6',
          explanation: 'Not exported, so it stays private to prices.js.',
        ),
        CodeLineNote(
          lineLabel: 'Line 7',
          explanation: 'The second file, main.js, the one the page loads.',
        ),
        CodeLineNote(
          lineLabel: 'Line 8',
          explanation:
              'Imports two names, in braces, from the file next to it.',
        ),
        CodeLineNote(
          lineLabel: 'Line 9',
          explanation: 'The imported constant: prints VAT is 0.18.',
        ),
        CodeLineNote(
          lineLabel: 'Line 10',
          explanation: '1000 plus 18% is 1180.',
        ),
        CodeLineNote(
          lineLabel: 'Line 11',
          explanation: 'note was never exported, so main.js cannot see it; typeof gives "undefined".',
        ),
      ],
      demoExpectedOutput: 'VAT is 0.18\n1180\nundefined',
      demoWhyItOccurs: 'Before main.js runs, the browser reads its import, loads prices.js, runs it, and connects the names VAT and withVat. main.js can then use exactly those two names. note lives in prices.js’s own top-level scope; it was not exported, so for main.js it does not exist.',
      workedExamples: [
        WorkedExample(
          title: 'Default exports, renaming and namespaces',
          code: r'''// file: greet.js
export default function greet(name) {
  return `Hello, ${name}`;
}
export const LANGS = ['en', 'fr'];
// file: main.js
import sayHello, { LANGS as languages } from './greet.js';
import * as greetModule from './greet.js';
console.log(sayHello('Ada'));
console.log(languages.length);
console.log(greetModule.default === sayHello);''',
          expectedOutput: 'Hello, Ada\n2\ntrue',
          explanation: 'A file can have one default export and any number of named ones. The default is imported without braces, under any name you choose. as renames a named import. import * as collects every export into one object, where the default export appears as a property called default. Both imports point to the same, single module.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'The file greet.js.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'The default export: the file’s main thing.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'A template literal fills in the name.',
            ),
            CodeLineNote(lineLabel: 'Line 4', explanation: 'greet ends.'),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'A named export beside the default one.',
            ),
            CodeLineNote(lineLabel: 'Line 6', explanation: 'The file main.js.'),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation: 'The default import, named sayHello here, then LANGS renamed to languages.',
            ),
            CodeLineNote(
              lineLabel: 'Line 8',
              explanation: 'Every export of greet.js as one namespace object.',
            ),
            CodeLineNote(
              lineLabel: 'Line 9',
              explanation: 'Calls the default export: Hello, Ada.',
            ),
            CodeLineNote(
              lineLabel: 'Line 10',
              explanation: 'The renamed array has two items.',
            ),
            CodeLineNote(
              lineLabel: 'Line 11',
              explanation:
                  'The namespace’s default property is the very same function.',
            ),
          ],
        ),
        WorkedExample(
          title: 'Modules are strict, and imports are read-only',
          code: r'''// file: config.js
export let theme = 'light';
// file: main.js
import { theme } from './config.js';
console.log(this);
try {
  theme = 'dark';
} catch (error) {
  console.log(error.name);
}
console.log(theme);''',
          expectedOutput: 'undefined\nTypeError\nlight',
          explanation: 'Module code always runs in strict mode, so top-level this is undefined instead of the global window object. An import is a read-only view of the exporting file’s variable: assigning to it throws a TypeError, even though config.js declared it with let. Only config.js itself may change theme, for example through an exported function.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'The file config.js.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'A let export: config.js may change it.',
            ),
            CodeLineNote(lineLabel: 'Line 3', explanation: 'The file main.js.'),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'Imports the binding theme.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'In a module, top-level this is undefined.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: 'Tries something that should fail.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation: 'Assigning to an import is not allowed.',
            ),
            CodeLineNote(
              lineLabel: 'Line 8',
              explanation: 'The error is caught here.',
            ),
            CodeLineNote(
              lineLabel: 'Line 9',
              explanation: 'Its name is TypeError.',
            ),
            CodeLineNote(lineLabel: 'Line 10', explanation: 'catch ends.'),
            CodeLineNote(
              lineLabel: 'Line 11',
              explanation: 'theme is unchanged: light.',
            ),
          ],
        ),
      ],
      prediction: PredictionPrompt(
        question: 'counter.js keeps count to itself. What does main.js print?',
        code: r'''// file: counter.js
let count = 0;
export function next() { count += 1; return count; }
// file: main.js
import { next } from './counter.js';
next();
console.log(next(), typeof count);''',
        options: [
          '2 undefined',
          '1 undefined',
          '2 2',
          'ReferenceError: count is not defined',
        ],
        correctIndex: 0,
        whyItOccurs: 'next is exported, so main.js can call it; it is called twice, so the second call returns 2. count is not exported, so main.js cannot see it at all. typeof is the one operator that does not throw for an unknown name: it gives "undefined".',
        wrongOptionFeedback: {
          1: 'next runs twice: once on its own line and once inside console.log.',
          2: 'count lives only in counter.js. main.js never imported it.',
          3: 'Using an unknown name directly would throw, but typeof returns "undefined" instead.',
        },
      ),
      experiment: ExperimentPrompt(
        useModules: true,
        instructions: 'A small shopping list built from three files: main.js imports from cart.js and format.js. Tap Add notebook, then open the Console. Change the files and see which mistakes stop everything before a single line runs.',
        starterHtml: r'''<h1>Shopping list</h1>
<ul id="items"></ul>
<p id="total" role="status"></p>
<button id="add" type="button">Add notebook</button>''',
        starterCss: r'''body { font: 16px sans-serif; padding: 12px; }
button { min-height: 44px; font: inherit; }''',
        starterJs: r'''import { addItem, items, total } from './cart.js';
import formatPrice from './format.js';

const list = document.querySelector('#items');
const totalText = document.querySelector('#total');

function render() {
  list.replaceChildren(...items.map((item) => {
    const li = document.createElement('li');
    li.textContent = `${item.name} · ${formatPrice(item.price)}`;
    return li;
  }));
  totalText.textContent = `Total: ${formatPrice(total())}`;
}

document.querySelector('#add').addEventListener('click', () => {
  addItem({ name: 'Notebook', price: 1500 });
  render();
});
render();
console.log('addItem in main.js:', typeof addItem);
console.log('window.addItem:', typeof window.addItem);''',
        extraFiles: {
          'cart.js': r'''export const items = [];
export function addItem(item) {
  items.push(item);
}
export function total() {
  return items.reduce((sum, item) => sum + item.price, 0);
}
// Not exported: no other file can use it.
const secretDiscount = 0.1;''',
          'format.js': r'''export default function formatPrice(amount) {
  return `${amount.toLocaleString('en-US')} RWF`;
}''',
        },
        thingsToTry: [
          'Read the Console: addItem is a function inside main.js, but window.addItem is undefined. Modules do not create global variables.',
          'Add console.log(secretDiscount) to main.js. It throws a ReferenceError: cart.js never exported it.',
          'In cart.js, delete the word export before function total. The page shows nothing at all and reports that cart.js does not provide an export named total: imports are checked before any code runs.',
          'Change ./format.js to ./formats.js in main.js. The file cannot be found, so again nothing runs.',
          'Add items = [] to main.js. It throws a TypeError, because imports are read-only. Yet items.push(...) works: the binding is read-only, the array is not.',
        ],
      ),
      explanationSummary: 'A module is a file with its own scope. export lists what it shares, import names a file and exactly what is needed from it. The browser loads and links every imported file before running any of them, runs each once, and gives importers read-only views of the exported variables.',
      underlyingRule: 'Module code is parsed first. Its import and export statements are read without running anything, so the engine can build the whole graph of files, find every exported name, and report a missing file or export before any code runs. Then each module is evaluated once, dependencies first, in strict mode, with its own top-level scope.',
      howToApplyElsewhere: 'Put one job in each file: data, formatting, page updates. Export as little as possible; a small export list is easier to change later. Prefer named exports, which tools can check and rename for you. In HTML, load only the entry file with <script type="module" src="main.js">; it imports the rest.',
      legacyComparison: LegacyComparison(
        bookChapter: 'Chapter 2, JavaScript Primer (external script files)',
        legacyCode: r'''<!-- Book-era style (paraphrased) -->
<script src="prices.js"></script>
  <!-- var VAT = 0.18; function withVat(a) { ... } -->
<script src="cart.js"></script>
  <!-- var total = 0; uses VAT from prices.js -->
<script src="main.js"></script>
  <!-- everything is global; order matters -->''',
        modernCode: r'''<script type="module" src="main.js"></script>

// main.js
import { withVat } from './prices.js';
import { addItem, total } from './cart.js';
// Only what each file exports is shared.''',
        whatChanged: [
          'Every classic script shared one global scope, so two files using the same name silently overwrote each other. A module’s top-level names stay private.',
          'Classic scripts relied on their order in the HTML. Imports state each file’s dependencies, and the browser loads them in the right order.',
          'Module scripts are deferred: they run after the page has been read, so there is no need to put them at the end of the body.',
          'Modules always use strict mode, so mistakes such as assigning to an undeclared name throw an error instead of creating a global.',
          'A missing file or export is reported before any code runs, instead of failing halfway through with half the page set up.',
        ],
      ),
      exercises: [
        LessonExercise(
          id: 'l7_modules_ex1',
          type: AssessmentType.multipleChoice,
          conceptTag: 'module_scope',
          learningObjective: 'Know what an import can and cannot see.',
          instructions: 'cart.js declares const secretDiscount = 0.1 at the top level but does not export it. main.js imports from cart.js. What can main.js do with secretDiscount?',
          options: [
            'Nothing: it is private to cart.js',
            'Read it as window.secretDiscount',
            'Read it as cart.secretDiscount after import * as cart from "./cart.js"',
            'Use it directly, because importing a file shares all of its variables',
          ],
          correctOptionIndex: 0,
          wrongOptionFeedback: {
            1: 'Top-level names in a module never become properties of window.',
            2: 'A namespace object only has the exports. secretDiscount is not one.',
            3: 'Only exported names can be imported. Everything else stays in its file.',
          },
          hints: [
            'What does the export keyword decide?',
            'A module’s top level is like the inside of a function: private unless it is handed out.',
          ],
          explanation: 'A module shares only what it exports. secretDiscount stays in cart.js’s own scope; to share it, cart.js would have to export it.',
        ),
        LessonExercise(
          id: 'l7_modules_ex2',
          type: AssessmentType.codeCompletion,
          conceptTag: 'named_import',
          learningObjective: 'Import a named export and use it.',
          instructions: 'money.js is already written. Import format from ./money.js, then complete total(prices) so it adds the numbers and returns the sum formatted by format. total([500, 1000]) returns "1500 RWF".',
          starterCode: "// 1. import format from './money.js'\n\nfunction total(prices) {\n  // 2. add up the prices and return format(sum)\n}",
          page: ExercisePage(
            useModules: true,
            files: {
              'money.js': "export const CURRENCY = 'RWF';\nexport function format(amount) {\n  return `\${amount} \${CURRENCY}`;\n}",
            },
          ),
          behavioralTests: [
            BehavioralTestCase(
              description: 'total([500, 1000]) is "1500 RWF"',
              assertionScript: "return total([500, 1000]) === '1500 RWF';",
            ),
            BehavioralTestCase(
              description: 'an empty list is "0 RWF"',
              assertionScript: "return total([]) === '0 RWF';",
            ),
            BehavioralTestCase(
              description: 'format is imported from money.js',
              assertionScript: "return typeof format === 'function' && format(1) === '1 RWF';",
            ),
          ],
          hints: [
            "The import goes at the top: import { format } from './money.js';",
            'prices.reduce((sum, price) => sum + price, 0) adds the numbers, starting from 0.',
          ],
          referenceSolution: "import { format } from './money.js';\n\nfunction total(prices) {\n  const sum = prices.reduce((a, b) => a + b, 0);\n  return format(sum);\n}",
          explanation: 'format is a named export, so it is imported in braces with exactly its exported name. main.js never needed CURRENCY: format uses it inside money.js.',
        ),
        LessonExercise(
          id: 'l7_modules_ex3',
          type: AssessmentType.debugging,
          conceptTag: 'default_vs_named',
          learningObjective: 'Tell a default export from a named one.',
          instructions: 'Nothing runs: the page reports that shapes.js does not provide an export named area. Read shapes.js, then fix the import so describe(2, 3) returns "6 m²".',
          starterCode: "import { area, UNIT } from './shapes.js';\n\nfunction describe(width, height) {\n  return `\${area(width, height)} \${UNIT}`;\n}",
          page: ExercisePage(
            useModules: true,
            files: {
              'shapes.js': "export default function area(width, height) {\n  return width * height;\n}\nexport const UNIT = 'm²';",
            },
          ),
          behavioralTests: [
            BehavioralTestCase(
              description: 'describe(2, 3) is "6 m²"',
              assertionScript: "return describe(2, 3) === '6 m²';",
            ),
            BehavioralTestCase(
              description: 'describe(10, 0.5) is "5 m²"',
              assertionScript: "return describe(10, 0.5) === '5 m²';",
            ),
          ],
          hints: [
            'area is exported with export default. How is a default export imported?',
            'A default import has no braces and comes first: import area, { UNIT } from ...',
          ],
          referenceSolution: "import area, { UNIT } from './shapes.js';\n\nfunction describe(width, height) {\n  return `\${area(width, height)} \${UNIT}`;\n}",
          explanation: 'area is the default export, so it is imported without braces; UNIT is named, so it stays in braces. Because imports are checked before anything runs, one wrong name stops the whole file, which is why the page showed nothing.',
        ),
      ],
    ),
  ],
);
