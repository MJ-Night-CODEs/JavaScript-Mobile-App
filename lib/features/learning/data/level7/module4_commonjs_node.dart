import '../../domain/curriculum_models.dart';

/// Level 7, Module 4: CommonJS, Node.js built-ins and how they differ from
/// ES modules in the browser.
///
/// Book connection: Chapter 18 (ActiveX), code that only worked in one
/// host. Modernized as the browser and Node.js hosts and their two module
/// systems.
final CurriculumModule level7Module4 = CurriculumModule(
  id: 'l7_m4_commonjs_node',
  level: CurriculumLevel.level7Modules,
  title: 'Module 4: CommonJS & Node.js',
  description:
      'The older module system, the Node.js host, and what runs where.',
  lessons: const [
    Lesson(
      id: 'l7_commonjs_node',
      contentVersion: 1,
      level: CurriculumLevel.level7Modules,
      moduleId: 'l7_m4_commonjs_node',
      moduleTitle: 'Module 4: CommonJS & Node.js',
      orderIndex: 34,
      title: 'Two Module Systems, Two Hosts',
      subtitle: 'require and module.exports, copies versus live bindings, and Node’s built-in modules',
      estimatedMinutes: 24,
      prerequisiteLessonIds: ['l7_module_graph', 'l1_what_is_js'],
      analogy: 'ES modules are a standard plug; CommonJS is an older plug that Node.js still supports. Both carry the same electricity, JavaScript, but they fit different sockets. Node.js has adapters for both. The browser only has the standard socket, and it has none of Node’s appliances, such as the one that reads files from the disk.',
      tokenDefinitions: {
        'require': 'CommonJS’s way to load a module: it runs the file once and returns its module.exports.',
        'module.exports':
            'The value a CommonJS file hands to whoever requires it.',
        'exports':
            'A shortcut that starts as the same object as module.exports.',
        'module': 'An object Node gives each CommonJS file; its exports property is what require returns.',
        'require cache': 'Node’s record of loaded files, so each runs once and later requires get the same value.',
        'node:path':
            'A Node.js built-in module for joining and splitting file paths.',
        'path.join':
            'Joins pieces of a path with the right separator for the system.',
        'path.extname': 'Gives a file name’s extension, such as .jpg.',
        'process': 'A Node.js global with facts about the running program, such as process.version.',
        '.cjs / .mjs': 'File endings that tell Node a file is CommonJS (.cjs) or an ES module (.mjs).',
        '"type": "module"': 'A package.json setting that makes Node treat .js files as ES modules.',
        'host': 'The program that runs JavaScript and adds its own features: a browser, or Node.js.',
        'window': 'The browser’s global object. It does not exist in Node.js.',
      },
      keyTerms: {
        'CommonJS':
            'Node.js’s original module system: require() and module.exports.',
        'ES modules': 'The standard module system with import and export, used by browsers and Node.js.',
        'Built-in module': 'A module that comes with the host, such as node:fs for files in Node.js.',
        'Interop': 'Using one module system from the other, such as importing a CommonJS file in an ES module.',
        'Host API': 'Features the host adds to JavaScript: the DOM in browsers, files and processes in Node.js.',
      },
      introduction: 'Before ES modules existed, Node.js invented its own module system, CommonJS, and millions of packages still use it. It looks different, require() and module.exports, and it behaves differently: it loads files one at a time as each require runs, and it hands over a value, not a live connection. Node.js runs both systems; browsers run only ES modules. This lesson compares them and shows what each host adds to the language.',
      problemSolved: 'Explains errors such as “require is not defined” in the browser and “Cannot use import statement outside a module” in Node.js, why a CommonJS export does not update, and why Node’s file and path tools are not available in the page.',
      whyJsNeedsIt: 'JavaScript runs in many hosts. The language, values, functions, promises and modules, is the same everywhere, but each host adds its own tools. Knowing which parts are the language and which belong to a host tells you what code can run where, and why a library may offer two builds.',
      commonMisunderstandings: [
        'require is not part of JavaScript. It belongs to Node.js, so browsers do not have it.',
        'module.exports = { count } copies count’s value at that moment. It does not stay connected like an ES import.',
        'require runs a file once. Later requires of the same file return the very same object from the cache.',
        'Setting exports = { ... } does nothing useful: it replaces a local shortcut, not module.exports.',
        'Node’s built-in modules, such as node:fs, are not available in the browser, even inside an ES module.',
        'window and document are browser features. In Node.js they are undefined.',
        'Node.js can import CommonJS files from ES modules; the whole module.exports value becomes the default import.',
      ],
      mentalModel: MentalModelDiagram(
        title: 'Same language, different hosts',
        caption: 'The language is shared; each host adds its own tools and its own way of loading files.',
        asciiOrSteps: '            JavaScript (values, functions, promises, import/export)\n             /                                   \\\n   Browser host                            Node.js host\n   + window, document, fetch               + process, node:fs, node:path\n   ES modules only                         ES modules + CommonJS (require)',
        connections: 'Level 1 Module 1 introduced the idea of a host that runs JavaScript. Lessons 1 and 2 of this level showed ES modules; this lesson sets CommonJS beside them. Level 6 showed the browser’s own APIs, the browser host’s tools.',
        steps: [
          'CommonJS wraps each file in a function that receives module, exports and require.',
          'require runs the file the first time, keeps module.exports in a cache, and returns it.',
          'What is returned is a value: later changes to the file’s variables are not seen.',
          'Each host adds its own tools; only the language itself is the same everywhere.',
        ],
      ),
      demoCode: r'''// file: counter.js
let count = 0;
module.exports = {
  count,
  increment() { count += 1; return count; },
};
// file: main.js
const counter = require('./counter.js');
console.log(counter.increment());
console.log(counter.count);
const again = require('./counter.js');
console.log(again === counter);''',
      demoLineNotes: [
        CodeLineNote(
          lineLabel: 'Line 1',
          explanation: 'A CommonJS file, run by Node.js.',
        ),
        CodeLineNote(lineLabel: 'Line 2', explanation: 'A private variable.'),
        CodeLineNote(
          lineLabel: 'Line 3',
          explanation: 'module.exports is what require will return.',
        ),
        CodeLineNote(
          lineLabel: 'Line 4',
          explanation: 'Copies count’s value, 0, into a property.',
        ),
        CodeLineNote(
          lineLabel: 'Line 5',
          explanation: 'A method that changes the private variable.',
        ),
        CodeLineNote(
          lineLabel: 'Line 6',
          explanation: 'The exported object ends.',
        ),
        CodeLineNote(lineLabel: 'Line 7', explanation: 'The file main.js.'),
        CodeLineNote(
          lineLabel: 'Line 8',
          explanation: 'require runs counter.js now and returns its exports.',
        ),
        CodeLineNote(
          lineLabel: 'Line 9',
          explanation: 'The private count becomes 1.',
        ),
        CodeLineNote(
          lineLabel: 'Line 10',
          explanation: 'The property was a copy, so it is still 0.',
        ),
        CodeLineNote(
          lineLabel: 'Line 11',
          explanation: 'A second require of the same file.',
        ),
        CodeLineNote(
          lineLabel: 'Line 12',
          explanation: 'It came from the cache: the very same object.',
        ),
      ],
      demoExpectedOutput: '1\n0\ntrue',
      demoWhyItOccurs: 'module.exports = { count, ... } puts the value 0 into a property when the file runs. increment changes the private variable, not that property, so counter.count stays 0. An ES module export would have been live. require runs counter.js only once and keeps its exports, so the second require returns the same object.',
      workedExamples: [
        WorkedExample(
          title: 'Node.js built-ins, and what is missing',
          code: r'''// file: main.js
const path = require('node:path');
console.log(path.join('notes', '2026', 'todo.txt'));
console.log(path.extname('photo.final.jpg'));
console.log(typeof window, typeof document);
console.log(typeof process.version);''',
          expectedOutput:
              'notes/2026/todo.txt\n.jpg\nundefined undefined\nstring',
          explanation: 'node: modules come with Node.js. path.join puts the right separator between the parts (on Windows it would print backslashes). Node.js has no page, so window and document do not exist; it has process instead. In the browser it is the other way round.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'One file, run by Node.js.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation:
                  'A built-in module; the node: prefix marks it as one.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'Joins the parts with the system’s separator.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'The text after the last dot: .jpg.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'No page in Node.js: both are undefined.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: 'process exists only in Node.js.',
            ),
          ],
        ),
        WorkedExample(
          title: 'An ES module importing a CommonJS file',
          code: r'''// file: legacy.cjs
module.exports = { name: 'legacy', add: (a, b) => a + b };
// file: main.mjs
import legacy from './legacy.cjs';
console.log(legacy.name, legacy.add(2, 3));''',
          expectedOutput: 'legacy 5',
          explanation: 'The .cjs ending tells Node.js the file is CommonJS and .mjs that main.mjs is an ES module. Node.js lets the ES module import the older file: the whole module.exports value arrives as the default import. This is how new code keeps using older packages.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'A CommonJS file, marked by .cjs.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'It exports one object.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'An ES module, marked by .mjs.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'module.exports becomes the default import.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'Uses it like any object.',
            ),
          ],
        ),
      ],
      prediction: PredictionPrompt(
        question: 'main.js changes the object it required, then requires the file again. What prints?',
        code: r'''// file: config.js
module.exports = { theme: 'light' };
// file: main.js
const first = require('./config.js');
first.theme = 'dark';
const second = require('./config.js');
console.log(second.theme);''',
        options: [
          'dark',
          'light',
          'undefined',
          'TypeError: Cannot assign to read only property',
        ],
        correctIndex: 0,
        whyItOccurs: 'config.js runs only once. Both requires return the same cached object, so the change made through first is visible through second.',
        wrongOptionFeedback: {
          1: 'The file does not run again, so the object is not recreated.',
          2: 'theme is set when config.js runs and then changed to dark.',
          3: 'CommonJS exports are ordinary objects; nothing makes them read-only.',
        },
      ),
      experiment: ExperimentPrompt(
        useModules: true,
        instructions: 'This page runs in the browser host. It lists which host features exist here, then runs a tiny CommonJS loader written in plain JavaScript, to show what require does inside Node.js. Open the Console, then try loading a Node.js built-in.',
        starterHtml: r'''<h1>Which host is this?</h1>
<table><tbody id="facts"></tbody></table>
<button id="node" type="button">Try to import node:path</button>
<p id="out" role="status"></p>''',
        starterCss: r'''body { font: 16px sans-serif; padding: 12px; }
td { padding: 4px 12px 4px 0; border-bottom: 1px solid #e5e7eb; }
button { min-height: 44px; font: inherit; }''',
        starterJs: r'''const facts = {
  window: typeof window,
  document: typeof document,
  require: typeof require,
  module: typeof module,
  process: typeof process,
  'import.meta': typeof import.meta,
};
for (const [name, type] of Object.entries(facts)) {
  const row = document.createElement('tr');
  row.append(Object.assign(document.createElement('td'), { textContent: name }));
  row.append(Object.assign(document.createElement('td'), { textContent: type }));
  document.querySelector('#facts').append(row);
}

// A tiny CommonJS loader, the idea behind Node's require.
const sources = {
  greet: (module, exports, require) => {
    console.log('greet runs');
    exports.hello = (name) => `Hello, ${name}`;
  },
  app: (module, exports, require) => {
    const { hello } = require('greet');
    module.exports = hello('browser');
  },
};
const cache = {};
function myRequire(name) {
  if (name in cache) return cache[name];
  const module = { exports: {} };
  sources[name](module, module.exports, myRequire);
  return (cache[name] = module.exports);
}
console.log(myRequire('app'));
console.log(myRequire('greet') === myRequire('greet'));

document.querySelector('#node').addEventListener('click', async () => {
  try {
    await import('node:path');
    document.querySelector('#out').textContent = 'Loaded node:path';
  } catch (error) {
    document.querySelector('#out').textContent = `The browser cannot load it: ${error.name}`;
  }
});''',
        thingsToTry: [
          'Read the table: window and document exist, but require, module and process are undefined. Those belong to Node.js.',
          'Read the Console. “greet runs” appears once, although greet is required twice: the cache at work.',
          'Tap the button. The browser cannot import node:path, because it has no Node.js built-ins.',
          'In the loader, change exports.hello = ... to exports = { hello: ... }. app now fails: replacing exports does not change module.exports.',
          'Move return (cache[name] = ...) so the cache is filled before sources[name] runs. Real Node.js does this so files that require each other do not loop forever.',
        ],
      ),
      explanationSummary: 'CommonJS loads a file when require runs, caches it, and returns its module.exports value; ES modules are linked before running and export live bindings. Node.js runs both; browsers run only ES modules. Each host adds its own tools, such as the DOM in the browser and node:fs in Node.js.',
      underlyingRule: 'Node.js wraps each CommonJS file in a function with the parameters exports, require, module, __filename and __dirname, runs it on the first require, and stores module.exports in require.cache under the file’s full path. ES modules instead go through load, link and evaluate, and their imports are bindings to the exporter’s variables. Host features, such as require, process or window, are provided by the host, not by the language.',
      howToApplyElsewhere: 'Write new code as ES modules; they run in both the browser and Node.js. When you meet require in an example or package, know it is Node.js code. Use node: modules only in code meant for Node.js, and check a library’s documentation for its browser build. To share code between both hosts, keep it free of host features, or pass them in.',
      legacyComparison: LegacyComparison(
        bookChapter:
            'Chapter 18, ActiveX and JavaScript (code for one host only)',
        legacyCode: r'''// Book-era style (paraphrased): Internet Explorer on Windows only
var fso = new ActiveXObject("Scripting.FileSystemObject");
var file = fso.OpenTextFile("C:\\notes.txt", 1);
document.write(file.ReadAll());
file.Close();''',
        modernCode: r'''// In Node.js, where the program may read files:
const { readFile } = require('node:fs/promises');
const text = await readFile('notes.txt', 'utf8');

// In the browser, only a file the user picks:
const [file] = input.files;
output.textContent = await file.text();''',
        whatChanged: [
          'ActiveX let a web page reach the whole computer, which made it a serious security risk; it was removed.',
          'Reading files is now a feature of the Node.js host, used for programs you run yourself, not for web pages.',
          'Web pages can still read a file, but only one the user chooses, through an <input type="file"> or a similar picker.',
          'The same JavaScript language runs in both hosts; what changes is which tools the host provides.',
          'Built-in modules are marked with node:, so it is clear the code only works in Node.js.',
        ],
      ),
      exercises: [
        LessonExercise(
          id: 'l7_cjs_ex1',
          type: AssessmentType.multipleChoice,
          conceptTag: 'browser_vs_node_modules',
          learningObjective: 'Tell which module code runs in the browser.',
          instructions: 'Which line can run in a browser’s ES module, with no build tools?',
          options: [
            "import { join } from './paths.js';",
            "const path = require('node:path');",
            'module.exports = { join };',
            "import fs from 'node:fs';",
          ],
          correctOptionIndex: 0,
          wrongOptionFeedback: {
            1: 'require belongs to Node.js; the browser does not have it.',
            2: 'module.exports is CommonJS. In the browser, module is undefined.',
            3: 'The syntax is fine, but node: built-ins only exist in Node.js.',
          },
          hints: [
            'Which of these are part of the JavaScript language itself?',
            'Browsers support ES modules, loading files by address.',
          ],
          explanation: 'Browsers support ES module syntax, and ./paths.js is a file the page can fetch. require, module.exports and node: built-ins all belong to the Node.js host.',
        ),
        LessonExercise(
          id: 'l7_cjs_ex2',
          type: AssessmentType.codeCompletion,
          conceptTag: 'require_with_cache',
          learningObjective:
              'Build require: run each module once and cache its exports.',
          instructions: 'sources maps module names to functions (module, exports, require), like the wrappers Node.js makes. Complete makeRequire so that require(name) runs a module the first time, with module = { exports: {} }, caches module.exports and returns it. Later calls return the cached value without running the module again.',
          starterCode: 'function makeRequire(sources) {\n  const cache = {};\n  function require(name) {\n    // 1. return cache[name] if it is there\n    // 2. otherwise run sources[name](module, module.exports, require)\n    // 3. remember module.exports in cache and return it\n  }\n  return require;\n}',
          behavioralTests: [
            BehavioralTestCase(
              description: 'returns what the module exports',
              assertionScript: 'const req = makeRequire({ a: (module) => { module.exports = 42; } }); return req("a") === 42;',
            ),
            BehavioralTestCase(
              description: 'runs each module only once',
              assertionScript: 'let runs = 0; const req = makeRequire({ a: (module, exports) => { runs++; exports.n = 1; } }); const x = req("a"); const y = req("a"); return runs === 1 && x === y && x.n === 1;',
            ),
            BehavioralTestCase(
              description: 'modules can require other modules',
              assertionScript: 'const req = makeRequire({ greet: (module, exports) => { exports.hi = (n) => "hi " + n; }, main: (module, exports, require) => { module.exports = require("greet").hi("Ada"); } }); return req("main") === "hi Ada";',
            ),
          ],
          hints: [
            "Check with name in cache, so a module that exports undefined still counts as loaded.",
            'Pass require itself as the third argument, so modules can load other modules.',
          ],
          referenceSolution: 'function makeRequire(sources) {\n  const cache = {};\n  function require(name) {\n    if (name in cache) return cache[name];\n    const module = { exports: {} };\n    sources[name](module, module.exports, require);\n    cache[name] = module.exports;\n    return module.exports;\n  }\n  return require;\n}',
          explanation: 'That is the heart of CommonJS: a wrapper function per file, a module object whose exports property is the result, and a cache so each file runs once. Real Node.js adds the module to the cache before running it, so files that require each other get the part that is ready instead of looping forever.',
        ),
        LessonExercise(
          id: 'l7_cjs_ex3',
          type: AssessmentType.debugging,
          conceptTag: 'exports_vs_module_exports',
          learningObjective: 'Export from CommonJS correctly.',
          instructions: 'loadModule works like Node.js. The math module should export a double function, but math.double is undefined. Fix the module, not loadModule.',
          starterCode: 'function loadModule(factory) {\n  const module = { exports: {} };\n  factory(module, module.exports);\n  return module.exports;\n}\n\nconst math = loadModule((module, exports) => {\n  exports = { double: (n) => n * 2 };\n});',
          behavioralTests: [
            BehavioralTestCase(
              description: 'math.double(4) is 8',
              assertionScript: 'return typeof math.double === "function" && math.double(4) === 8;',
            ),
            BehavioralTestCase(
              description: 'math.double(-1.5) is -3',
              assertionScript: 'return math.double(-1.5) === -3;',
            ),
          ],
          hints: [
            'exports is a parameter that starts out pointing at module.exports. What happens when you give a parameter a new value?',
            'Either add a property, exports.double = ..., or replace module.exports itself.',
          ],
          referenceSolution: 'function loadModule(factory) {\n  const module = { exports: {} };\n  factory(module, module.exports);\n  return module.exports;\n}\n\nconst math = loadModule((module, exports) => {\n  module.exports = { double: (n) => n * 2 };\n});',
          explanation: 'Assigning to exports only changes what the local parameter points at; module.exports, which is what gets returned, is still the empty object. Setting module.exports, or adding properties to the shared exports object, changes what the module hands over.',
        ),
      ],
    ),
  ],
);
