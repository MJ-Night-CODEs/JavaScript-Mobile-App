import '../../domain/curriculum_models.dart';

/// Level 7, Module 2: the module graph, evaluation once, live bindings and
/// circular imports.
///
/// Book connection: Chapter 15 (objects), whose shared global objects held
/// state for the whole page. Modernized with module state and live
/// bindings.
final CurriculumModule level7Module2 = CurriculumModule(
  id: 'l7_m2_module_graph',
  level: CurriculumLevel.level7Modules,
  title: 'Module 2: The Module Graph',
  description: 'How modules load, in what order, and why they run only once.',
  lessons: const [
    Lesson(
      id: 'l7_module_graph',
      contentVersion: 1,
      level: CurriculumLevel.level7Modules,
      moduleId: 'l7_m2_module_graph',
      moduleTitle: 'Module 2: The Module Graph',
      orderIndex: 32,
      title: 'Loaded Once, Shared by All',
      subtitle: 'The module graph, evaluation order, live bindings and circular imports',
      estimatedMinutes: 24,
      prerequisiteLessonIds: ['l7_es_modules'],
      analogy: 'Think of a family tree drawn the other way round: each file points to the files it needs. Before anyone starts work, the browser walks the whole tree. Then it starts at the leaves, the files that need nothing, and works back to the top, so every file’s helpers are ready before it runs. A file that several others need is still visited once, like a relative who appears on several branches but is only one person.',
      tokenDefinitions: {
        'import': 'Declares a dependency on another module; it is processed before any code runs.',
        "import './a.js'": 'Imports a file only for what it does when it runs, without taking any names.',
        'export let': 'Exports a variable the exporting file may still change; importers see the changes.',
        'module graph':
            'All the files reachable by following imports from the entry file.',
        'evaluation': 'Running a module’s top-level code, which happens once.',
        'module map': 'The engine’s record of every loaded module by its full address, so each is created once.',
        'live binding': 'An import that always reads the exporting variable’s current value.',
        'TDZ': 'Temporal dead zone: a let or const exists but cannot be read before its line runs.',
        'ReferenceError':
            'Thrown when code reads a name that does not exist yet or at all.',
        'push': 'Adds an item to the end of an array, changing that array.',
        'join': 'Turns an array into text with a separator between items.',
        'circular import': 'Two or more files that import each other, directly or through others.',
        'hoisting': 'Imports are processed before the file’s other code, wherever they are written.',
      },
      keyTerms: {
        'Module graph':
            'The files reachable from the entry file by following imports.',
        'Evaluated once': 'However many files import a module, its top-level code runs a single time.',
        'Depth-first order':
            'A module runs after all the modules it imports have run.',
        'Live binding': 'Importers see later changes to an exported variable.',
        'Circular import': 'Files that import each other; one of them must run before the other is ready.',
      },
      introduction: 'Lesson 1 split code into files. This lesson looks at what the engine does with them. It first follows every import to build a map of all the files, called the module graph. Then it runs them, dependencies first, each one exactly once. Every file that imports a module shares that single copy, and imports stay connected to the exporter’s variables, so changes show up everywhere.',
      problemSolved: 'Explains three things that surprise people: code in a shared file runs only once, imports are processed before the file’s own code even if written later, and two files that import each other can find a value is not ready yet.',
      whyJsNeedsIt: 'Apps share state, such as a cart, settings or the signed-in user, between many files. Because a module runs once and every importer sees the same variables, a module is a natural home for that shared state. Knowing the order modules run in explains start-up bugs.',
      commonMisunderstandings: [
        'Importing a file from three places does not run it three times. It runs once, and all three share it.',
        'Imports do not run where they are written. They are processed first, before any other line of the file.',
        'Imports are not copies. Reading an imported variable gives its current value in the exporting file.',
        'Read-only does not mean frozen: the exporter can still change the variable, and importers see the new value.',
        'Circular imports are allowed, but a file that runs first cannot read the other’s let and const values yet.',
        'The module that runs first is the deepest dependency, not the entry file.',
      ],
      mentalModel: MentalModelDiagram(
        title: 'Follow the imports, then run from the bottom up',
        caption: 'Build the graph, link the names, then evaluate each module once, dependencies first.',
        asciiOrSteps: '        main.js\n        /     \\\n     a.js    b.js\n        \\     /\n        log.js   ← runs first, once\nrun order: log.js → a.js → b.js → main.js',
        connections: 'Level 2 Module 1 showed that a script is parsed before it runs. Modules take this further: the whole graph is parsed and linked first. Level 2 Module 2’s temporal dead zone explains the circular-import error.',
        steps: [
          'Load: starting at the entry file, fetch every imported file, following imports until none are left.',
          'Link: connect each import to the exporting file’s variable; missing exports are reported now.',
          'Evaluate: run each module once, after every module it imports has run.',
          'Share: every importer reads the same, live variables.',
        ],
      ),
      demoCode: r'''// file: log.js
console.log('log.js runs');
export const entries = [];
// file: a.js
import { entries } from './log.js';
entries.push('a');
// file: b.js
import { entries } from './log.js';
entries.push('b');
// file: main.js
import './a.js';
import './b.js';
import { entries } from './log.js';
console.log(entries.join(', '));''',
      demoLineNotes: [
        CodeLineNote(
          lineLabel: 'Line 1',
          explanation: 'The shared file, log.js.',
        ),
        CodeLineNote(
          lineLabel: 'Line 2',
          explanation:
              'Top-level code: shows when, and how often, the file runs.',
        ),
        CodeLineNote(
          lineLabel: 'Line 3',
          explanation: 'One array, exported to whoever imports it.',
        ),
        CodeLineNote(lineLabel: 'Line 4', explanation: 'The file a.js.'),
        CodeLineNote(
          lineLabel: 'Line 5',
          explanation: 'a.js imports the array.',
        ),
        CodeLineNote(lineLabel: 'Line 6', explanation: 'And adds to it.'),
        CodeLineNote(lineLabel: 'Line 7', explanation: 'The file b.js.'),
        CodeLineNote(
          lineLabel: 'Line 8',
          explanation: 'b.js imports the same file.',
        ),
        CodeLineNote(lineLabel: 'Line 9', explanation: 'And adds to it too.'),
        CodeLineNote(
          lineLabel: 'Line 10',
          explanation: 'The entry file, main.js.',
        ),
        CodeLineNote(
          lineLabel: 'Line 11',
          explanation: 'Runs a.js for its effect; no names are taken.',
        ),
        CodeLineNote(
          lineLabel: 'Line 12',
          explanation: 'Runs b.js the same way.',
        ),
        CodeLineNote(
          lineLabel: 'Line 13',
          explanation: 'main.js imports the array as well: a third importer.',
        ),
        CodeLineNote(
          lineLabel: 'Line 14',
          explanation: 'One array, filled by both files: a, b.',
        ),
      ],
      demoExpectedOutput: 'log.js runs\na, b',
      demoWhyItOccurs: 'Three files import log.js, but the engine keeps one module per address, so log.js runs once and prints its line once. a.js runs before b.js because main.js imports it first, and both push into the very same array, which main.js then reads.',
      workedExamples: [
        WorkedExample(
          title: 'Imports run first, dependencies before importers',
          code: r'''// file: first.js
console.log('first');
// file: second.js
import './first.js';
console.log('second');
// file: main.js
console.log('main body');
import './second.js';
import './first.js';''',
          expectedOutput: 'first\nsecond\nmain body',
          explanation: 'main.js’s imports are processed before its own code, although they are written after the console.log. second.js needs first.js, so first.js runs first. main.js then imports first.js again, but it has already run, so nothing more happens. Only then does main.js’s body run.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'The file first.js.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'Prints when it runs.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'The file second.js.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'second.js depends on first.js.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'Prints when it runs.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: 'The entry file, main.js.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation: 'Written first, but runs last: imports are handled before the body.',
            ),
            CodeLineNote(
              lineLabel: 'Line 8',
              explanation: 'Loads second.js, which loads first.js.',
            ),
            CodeLineNote(
              lineLabel: 'Line 9',
              explanation: 'first.js already ran, so it does not run again.',
            ),
          ],
        ),
        WorkedExample(
          title: 'Circular imports and values that are not ready yet',
          code: r'''// file: a.js
import { b } from './b.js';
export const a = 'A';
console.log('a sees', b);
// file: b.js
import { a } from './a.js';
export const b = 'B';
export function readA() { return a; }
try { console.log(a); } catch (error) { console.log('b cannot read a yet:', error.name); }
// file: main.js
import { a } from './a.js';
import { readA } from './b.js';
console.log('later', readA());''',
          expectedOutput:
              'b cannot read a yet: ReferenceError\na sees B\nlater A',
          explanation: 'main.js imports a.js, which imports b.js, which imports a.js again. a.js is already being loaded, so the engine does not start it twice; b.js runs first. When b.js reads a, the line const a = \'A\' has not run yet, so a is in its temporal dead zone and reading it throws. Then a.js runs and can read b. Later, once both have run, readA() reads a without trouble. Functions are fine in cycles because they read values when they are called.',
          lineNotes: [
            CodeLineNote(lineLabel: 'Line 1', explanation: 'The file a.js.'),
            CodeLineNote(lineLabel: 'Line 2', explanation: 'a.js needs b.js.'),
            CodeLineNote(lineLabel: 'Line 3', explanation: 'Its own export.'),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation:
                  'By the time a.js runs, b.js has run, so b is ready.',
            ),
            CodeLineNote(lineLabel: 'Line 5', explanation: 'The file b.js.'),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: 'b.js needs a.js too: a cycle.',
            ),
            CodeLineNote(lineLabel: 'Line 7', explanation: 'Its own export.'),
            CodeLineNote(
              lineLabel: 'Line 8',
              explanation: 'A function that reads a later, when called.',
            ),
            CodeLineNote(
              lineLabel: 'Line 9',
              explanation: 'Reading a now fails: a.js has not run yet.',
            ),
            CodeLineNote(
              lineLabel: 'Line 10',
              explanation: 'The entry file, main.js.',
            ),
            CodeLineNote(
              lineLabel: 'Line 11',
              explanation: 'Starts the chain at a.js.',
            ),
            CodeLineNote(
              lineLabel: 'Line 12',
              explanation: 'Takes the function from b.js.',
            ),
            CodeLineNote(
              lineLabel: 'Line 13',
              explanation: 'Now everything has run, so a is ready.',
            ),
          ],
        ),
      ],
      prediction: PredictionPrompt(
        question:
            'main.js copies score into before, then calls win(). What prints?',
        code: r'''// file: score.js
export let score = 0;
export function win() { score += 10; }
// file: main.js
import { score, win } from './score.js';
const before = score;
win();
console.log(before, score);''',
        options: [
          '0 10',
          '0 0',
          '10 10',
          'TypeError: Assignment to constant variable.',
        ],
        correctIndex: 0,
        whyItOccurs: 'before is an ordinary copy of the value at that moment: 0. score is a live binding to score.js’s variable, so after win() adds 10, reading score gives 10. win changes its own variable, which is allowed; only importers may not assign to it.',
        wrongOptionFeedback: {
          1: 'An import is not a copy. It reads score.js’s variable, which win() changed.',
          2: 'before was copied before win() ran, so it keeps 0.',
          3: 'score.js may change its own variable. Only an assignment written in main.js would throw.',
        },
      ),
      experiment: ExperimentPrompt(
        useModules: true,
        instructions: 'Two parts of the page, a badge and a panel, are separate files that both import store.js. Each file prints a line when it runs. Tap the buttons, then read the Console and change the files.',
        starterHtml: r'''<h1>One store, two views</h1>
<p>Badge: <strong id="badge">0</strong></p>
<p id="panel" role="status"></p>
<button id="like" type="button">Like</button>
<button id="reset" type="button">Reset</button>''',
        starterCss: r'''body { font: 16px sans-serif; padding: 12px; }
button { min-height: 44px; margin-right: 8px; font: inherit; }
#badge { background: #0f5c45; color: #fff; padding: 2px 10px; border-radius: 12px; }''',
        starterJs: r'''import './badge.js';
import './panel.js';
import { like, reset, likes } from './store.js';

console.log('main.js runs; likes is', likes);
document.querySelector('#like').addEventListener('click', () => {
  like();
  console.log('main.js reads likes:', likes);
});
document.querySelector('#reset').addEventListener('click', reset);''',
        extraFiles: {
          'store.js': r'''console.log('store.js runs');
export let likes = 0;
const listeners = [];
export function onChange(listener) {
  listeners.push(listener);
  listener(likes);
}
export function like() {
  likes += 1;
  listeners.forEach((listener) => listener(likes));
}
export function reset() {
  likes = 0;
  listeners.forEach((listener) => listener(likes));
}''',
          'badge.js': r'''import { onChange } from './store.js';
console.log('badge.js runs');
onChange((likes) => {
  document.querySelector('#badge').textContent = likes;
});''',
          'panel.js': r'''import { onChange } from './store.js';
console.log('panel.js runs');
onChange((likes) => {
  document.querySelector('#panel').textContent =
    likes === 0 ? 'No likes yet' : `Liked ${likes} times`;
});''',
        },
        thingsToTry: [
          'Count the lines in the Console: store.js runs once, before badge.js and panel.js, although three files import it.',
          'Tap Like. Both views update, and main.js reads the new value of likes without importing it again: a live binding.',
          'Swap the first two lines of main.js. panel.js now runs before badge.js: import order decides the run order.',
          'In panel.js, add import \'./badge.js\'; at the top. badge.js still runs only once.',
          'In main.js, add likes = 5; after the imports. It throws a TypeError: only store.js may change likes, through like() and reset().',
        ],
      ),
      explanationSummary: 'The engine builds the module graph by following imports, links every import to its export, then runs each module once, after the modules it depends on. Importers share the one module, and their imports read its current values.',
      underlyingRule: 'Each module is identified by its resolved address, such as http://127.0.0.1/…/store.js. The engine keeps a map from address to module record, so a second import of the same address reuses the record instead of creating a new one. Evaluation is depth-first: a module’s dependencies are evaluated before its own body. In a cycle, the module reached second runs first, and any let or const of the other file is still in its temporal dead zone.',
      howToApplyElsewhere: 'Use a module as the single home for shared state, and change that state only through the functions it exports, as store.js does. Avoid circular imports, or make sure the files only read each other’s values inside functions that are called later. Keep top-level code in modules small: it runs during start-up, before the page is ready to use.',
      legacyComparison: LegacyComparison(
        bookChapter:
            'Chapter 15, Objects in JavaScript (shared global objects)',
        legacyCode: r'''// Book-era style (paraphrased)
var Shop = window.Shop || {};
Shop.likes = 0;
Shop.like = function () {
  Shop.likes++;
};
// any script on the page can also do:
Shop.likes = -100;''',
        modernCode: r'''// store.js: the only place likes can change
export let likes = 0;
export function like() {
  likes += 1;
}

// any other file
import { likes, like } from './store.js';''',
        whatChanged: [
          'The shared object was global, so any script could change or even replace it. A module variable can only be changed by the module itself.',
          'Pages needed tricks such as window.Shop || {} so that loading a file twice did not wipe the data. Modules run once by design.',
          'Which file created the object first depended on script order in the HTML. The module graph puts dependencies first automatically.',
          'Live bindings mean importers read the current value without any extra code.',
          'Tools can follow imports to see which files use the store, which was impossible with a global object.',
        ],
      ),
      exercises: [
        LessonExercise(
          id: 'l7_graph_ex1',
          type: AssessmentType.multipleChoice,
          conceptTag: 'evaluate_once',
          learningObjective: 'Know how often a shared module runs.',
          instructions: 'store.js is imported by main.js, badge.js and panel.js. How many times does the code at the top level of store.js run?',
          options: [
            'Once, and all three files share its variables',
            'Three times, one private copy for each importer',
            'Every time one of its functions is called',
            'Four times: once for each import and once on its own',
          ],
          correctOptionIndex: 0,
          wrongOptionFeedback: {
            1: 'The engine keeps one module per address, so importers share it.',
            2: 'Calling a function runs only that function, not the whole file.',
            3: 'A module never runs on its own; it runs once, the first time it is needed.',
          },
          hints: [
            'Remember the demo’s log.js line.',
            'The engine remembers every module by its address.',
          ],
          explanation: 'A module is evaluated once. Every later import of the same address gets the same module, which is why a module can hold state shared by the whole app.',
        ),
        LessonExercise(
          id: 'l7_graph_ex2',
          type: AssessmentType.debugging,
          conceptTag: 'live_binding',
          learningObjective: 'Read an exported variable’s current value.',
          instructions: 'ticksAfter(n) should call tick() n times and return how many ticks clock.js has counted. It always returns 0. Fix it.',
          starterCode: "import { ticks, tick } from './clock.js';\n\nconst current = ticks;\n\nfunction ticksAfter(n) {\n  for (let i = 0; i < n; i++) tick();\n  return current;\n}",
          page: ExercisePage(
            useModules: true,
            files: {
              'clock.js': 'export let ticks = 0;\nexport function tick() {\n  ticks += 1;\n}',
            },
          ),
          behavioralTests: [
            BehavioralTestCase(
              description: 'ticksAfter(3) is 3',
              assertionScript: 'return ticksAfter(3) === 3;',
            ),
            BehavioralTestCase(
              description: 'it returns the count as it is now',
              assertionScript: 'const before = ticks; return ticksAfter(2) === before + 2 && ticksAfter(0) === before + 2;',
            ),
          ],
          hints: [
            'current was copied once, when main.js started. Does it ever change?',
            'The import ticks is live: read it at the moment you need it.',
          ],
          referenceSolution: "import { ticks, tick } from './clock.js';\n\nfunction ticksAfter(n) {\n  for (let i = 0; i < n; i++) tick();\n  return ticks;\n}",
          explanation: 'const current = ticks copied the value 0 when the file ran. The import itself is a live binding, so returning ticks reads clock.js’s variable after the ticks have happened.',
        ),
        LessonExercise(
          id: 'l7_graph_ex3',
          type: AssessmentType.codeCompletion,
          conceptTag: 'module_level_cache',
          learningObjective: 'Keep one shared copy in a top-level variable.',
          instructions: 'loadSettings() is slow. Complete getSettings() so it calls loadSettings() only the first time, keeps the result in a top-level variable, and returns that same object every time after.',
          starterCode: "let loads = 0;\nfunction loadSettings() {\n  loads += 1;\n  return { theme: 'dark', fontSize: 16 };\n}\n\nfunction getSettings() {\n  // call loadSettings only the first time\n}",
          behavioralTests: [
            BehavioralTestCase(
              description: 'returns the same settings object every time',
              assertionScript: "const a = getSettings(); const b = getSettings(); return a === b && a.theme === 'dark';",
            ),
            BehavioralTestCase(
              description: 'loads the settings only once',
              assertionScript:
                  'getSettings(); getSettings(); return loads === 1;',
            ),
          ],
          hints: [
            'Declare let settings; outside the function, so it is kept between calls.',
            'Inside, load only if settings is still undefined, then return it.',
          ],
          referenceSolution: "let loads = 0;\nfunction loadSettings() {\n  loads += 1;\n  return { theme: 'dark', fontSize: 16 };\n}\n\nlet settings;\nfunction getSettings() {\n  if (settings === undefined) settings = loadSettings();\n  return settings;\n}",
          explanation: 'A top-level variable lives as long as its file. In a module that file runs once, so every importer of getSettings shares one settings object, loaded on first use.',
        ),
      ],
    ),
  ],
);
