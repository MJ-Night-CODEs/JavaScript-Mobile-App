import '../../domain/curriculum_models.dart';

/// Level 7, Module 3: dynamic import(), lazy loading, failures and
/// import.meta.
///
/// Book connection: Chapter 2 (adding scripts to a page), where extra
/// scripts were added by writing script tags. Modernized with import().
final CurriculumModule level7Module3 = CurriculumModule(
  id: 'l7_m3_dynamic_import',
  level: CurriculumLevel.level7Modules,
  title: 'Module 3: Loading on Demand',
  description:
      'Load code only when it is needed, and cope when it cannot load.',
  lessons: const [
    Lesson(
      id: 'l7_dynamic_import',
      contentVersion: 1,
      level: CurriculumLevel.level7Modules,
      moduleId: 'l7_m3_dynamic_import',
      moduleTitle: 'Module 3: Loading on Demand',
      orderIndex: 33,
      title: 'Load It When You Need It',
      subtitle: 'import() returns a promise, loads once, can choose a file at run time and can fail',
      estimatedMinutes: 22,
      prerequisiteLessonIds: ['l7_module_graph', 'l3_async_await_data_loading'],
      analogy: 'A static import is packing your suitcase before the trip: everything you listed comes with you, whether you use it or not. import() is buying something on the way when you find you need it. It takes a moment, the shop might be shut, but you only carry what you actually use, and once you have bought it you keep it.',
      tokenDefinitions: {
        'import()': 'Loads a module while the program runs and returns a promise for it.',
        'await': 'Waits for a promise inside an async function, or at the top level of a module.',
        'async':
            'Marks a function that can use await and always returns a promise.',
        'namespace object': 'What import() resolves to: an object with one property per export.',
        'default': 'The namespace property holding the default export.',
        'top-level await':
            'await used directly in a module, outside any function.',
        'try': 'Runs code that might throw, or whose awaited promise might reject.',
        'catch': 'Handles the error, for example a module that failed to load.',
        'import.meta': 'An object with facts about the current module.',
        'import.meta.url': 'The full address of the current module file.',
        'URL':
            'Builds an address, for example one relative to import.meta.url.',
        'template literal': 'A string in backticks that can contain \${...}, used here to build a file name.',
        'lazy loading': 'Loading code or data only when it is first needed.',
      },
      keyTerms: {
        'Dynamic import': 'import(specifier): loads a module at run time and returns a promise for its namespace.',
        'Static import': 'An import statement at the top of a file, loaded before the file runs.',
        'Code splitting': 'Dividing an app into parts that load separately, so the first screen loads faster.',
        'Fallback': 'What the page does instead when something cannot load.',
      },
      introduction: 'Static imports load everything before a file runs. That is right for code the page always needs, but wasteful for a report screen most people never open. import() loads a module while the program is running, for example when a button is pressed. It returns a promise, so you await it; it loads each file once; it can build the file name at run time; and, like any loading, it can fail, so you plan a fallback.',
      problemSolved: 'Slow first loads caused by code that is rarely used, choosing between files that cannot be known in advance (one per language, say), and keeping the page working when an optional part cannot be loaded.',
      whyJsNeedsIt: 'On phones, every kilobyte of JavaScript costs time to download, read and run before the page responds. Loading rarely used features on demand keeps start-up fast. Frameworks and build tools use import() to split apps into parts automatically.',
      commonMisunderstandings: [
        'import() does not return the module straight away. It returns a promise; you need await or then.',
        'Calling import() again for the same file does not load or run it again; you get the same module.',
        'import() is not a function you can pass around. It is special syntax that only looks like a call.',
        'A failed import() does not crash the page if you catch it. Plan what to show instead.',
        'Static import statements cannot be inside if or a function; import() can be used anywhere.',
        'Building names with a template literal works, but only files that really exist will load.',
      ],
      mentalModel: MentalModelDiagram(
        title: 'A promise for a module',
        caption: 'import() starts loading, the code goes on, and await picks up the module when it is ready.',
        asciiOrSteps: "click ─▶ import('./report.js') ─▶ promise\n                      │ load, link, run report.js (first time only)\n                      ▼\n               namespace { default, summary }\n   already loaded? ─▶ same namespace at once",
        connections: 'Level 3 Modules 3 and 4 taught promises and async/await; import() is one more promise. Lesson 2 of this level showed that each module runs once, which is why the second import() is instant.',
        steps: [
          'import() starts loading the file and returns a promise right away.',
          'The rest of the code keeps running while the file loads.',
          'The promise resolves to the module’s namespace, after the module and its imports have run.',
          'Later calls for the same file resolve to the same namespace without loading it again; a missing file rejects.',
        ],
      ),
      demoCode: r'''// file: report.js
console.log('report.js loads');
export function summary(count) {
  return `${count} books read`;
}
export default 'Reading report';
// file: main.js
console.log('page ready');
async function openReport() {
  const report = await import('./report.js');
  console.log(report.default, '-', report.summary(3));
}
await openReport();
await openReport();''',
      demoLineNotes: [
        CodeLineNote(
          lineLabel: 'Line 1',
          explanation: 'An optional feature in its own file.',
        ),
        CodeLineNote(
          lineLabel: 'Line 2',
          explanation: 'Shows when the file is loaded and run.',
        ),
        CodeLineNote(lineLabel: 'Line 3', explanation: 'A named export.'),
        CodeLineNote(
          lineLabel: 'Line 4',
          explanation: 'Builds the summary text.',
        ),
        CodeLineNote(lineLabel: 'Line 5', explanation: 'summary ends.'),
        CodeLineNote(lineLabel: 'Line 6', explanation: 'A default export.'),
        CodeLineNote(
          lineLabel: 'Line 7',
          explanation: 'The entry file, main.js.',
        ),
        CodeLineNote(
          lineLabel: 'Line 8',
          explanation: 'Runs first: report.js has not been loaded at all yet.',
        ),
        CodeLineNote(
          lineLabel: 'Line 9',
          explanation: 'What a button would do when pressed.',
        ),
        CodeLineNote(
          lineLabel: 'Line 10',
          explanation: 'Loads report.js and waits for its namespace object.',
        ),
        CodeLineNote(
          lineLabel: 'Line 11',
          explanation:
              'Uses the default export and a named one from the namespace.',
        ),
        CodeLineNote(lineLabel: 'Line 12', explanation: 'openReport ends.'),
        CodeLineNote(
          lineLabel: 'Line 13',
          explanation: 'Top-level await: modules may wait outside functions.',
        ),
        CodeLineNote(
          lineLabel: 'Line 14',
          explanation: 'A second time: the module is already loaded, so it does not run again.',
        ),
      ],
      demoExpectedOutput: 'page ready\nreport.js loads\nReading report - 3 books read\nReading report - 3 books read',
      demoWhyItOccurs: 'main.js starts without report.js, so page ready prints first. The first import() loads and runs report.js, which prints its line, then resolves to its namespace. The second import() finds the module already loaded and resolves to the same namespace, so report.js does not print again.',
      workedExamples: [
        WorkedExample(
          title: 'Choose the file while the program runs',
          code: r'''// file: lang-en.js
export const greeting = 'Hello';
// file: lang-fr.js
export const greeting = 'Bonjour';
// file: main.js
async function greet(lang) {
  const { greeting } = await import(`./lang-${lang}.js`);
  return greeting;
}
console.log(await greet('fr'));
console.log(await greet('en'));''',
          expectedOutput: 'Bonjour\nHello',
          explanation: 'A static import must name its file in plain text, at the top of the file. import() accepts any string, so the file can depend on the learner’s language, settings or what they tapped. Each language file loads only if it is asked for. Destructuring takes the one export needed from the namespace.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'One file per language.',
            ),
            CodeLineNote(lineLabel: 'Line 2', explanation: 'The English text.'),
            CodeLineNote(lineLabel: 'Line 3', explanation: 'The French file.'),
            CodeLineNote(lineLabel: 'Line 4', explanation: 'The French text.'),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'The entry file, main.js.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: 'greet is async because it waits for a file.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation: 'The file name is built at run time, then greeting is taken from the namespace.',
            ),
            CodeLineNote(lineLabel: 'Line 8', explanation: 'Returns the text.'),
            CodeLineNote(lineLabel: 'Line 9', explanation: 'greet ends.'),
            CodeLineNote(
              lineLabel: 'Line 10',
              explanation: 'Loads lang-fr.js: Bonjour.',
            ),
            CodeLineNote(
              lineLabel: 'Line 11',
              explanation: 'Loads lang-en.js: Hello.',
            ),
          ],
        ),
        WorkedExample(
          title: 'Plan for a file that cannot load',
          code: r'''// file: main.js
async function loadChart() {
  try {
    await import('./chart-view.js');
    return 'chart';
  } catch {
    return 'table';
  }
}
console.log('showing', await loadChart());''',
          expectedOutput: 'showing table',
          explanation: 'chart-view.js does not exist, so the promise rejects, and await turns that into an exception that catch handles. The page shows a simpler table instead of breaking. On a real site the same thing happens when the phone goes offline or a new version of the site has replaced the old files.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'Only one file this time.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'Tries to load an optional chart.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'Loading might fail.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'This file is missing, so the promise rejects.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'Never reached here.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation:
                  'catch without a name: the error itself is not needed.',
            ),
            CodeLineNote(lineLabel: 'Line 7', explanation: 'The fallback.'),
            CodeLineNote(lineLabel: 'Line 8', explanation: 'catch ends.'),
            CodeLineNote(lineLabel: 'Line 9', explanation: 'loadChart ends.'),
            CodeLineNote(
              lineLabel: 'Line 10',
              explanation: 'Prints which view the page uses.',
            ),
          ],
        ),
      ],
      prediction: PredictionPrompt(
        question: 'main.js starts an import() but only awaits it later. In what order do the lines print?',
        code: r'''// file: extra.js
console.log('extra');
// file: main.js
console.log('one');
const loading = import('./extra.js');
console.log('two');
await loading;
console.log('three');''',
        options: [
          'one then two then extra then three',
          'one then extra then two then three',
          'extra then one then two then three',
          'one then two then three then extra',
        ],
        correctIndex: 0,
        whyItOccurs: 'import() only starts loading and returns a promise; the code carries on and prints two. extra.js runs once it has loaded, which is before the promise resolves. await loading waits for that, so three prints last.',
        wrongOptionFeedback: {
          1: 'import() never runs the file before returning. It returns a promise first.',
          2: 'Only static imports run before the file’s own code. This one is dynamic.',
          3: 'await waits until extra.js has run, so three cannot come before it.',
        },
      ),
      experiment: ExperimentPrompt(
        useModules: true,
        instructions: 'The statistics code lives in stats.js and is only loaded when you ask for it. Open the Console before you tap anything, then tap the buttons in order.',
        starterHtml: r'''<h1>Reading log</h1>
<p>Pages read this week: 12, 30, 18, 25, 9</p>
<button id="stats" type="button">Show statistics</button>
<button id="broken" type="button">Show chart</button>
<p id="out" role="status">Statistics are not loaded yet.</p>''',
        starterCss: r'''body { font: 16px sans-serif; padding: 12px; }
button { min-height: 44px; margin: 4px 8px 4px 0; font: inherit; }''',
        starterJs: r'''const pages = [12, 30, 18, 25, 9];
const out = document.querySelector('#out');
console.log('main.js is', import.meta.url.split('/').pop());

document.querySelector('#stats').addEventListener('click', async () => {
  out.textContent = 'Loading…';
  const stats = await import('./stats.js');
  out.textContent = `Average ${stats.average(pages)} pages, best day ${stats.best(pages)}.`;
});

document.querySelector('#broken').addEventListener('click', async () => {
  try {
    const chart = await import('./chart.js');
    chart.draw(pages);
  } catch (error) {
    console.log('could not load the chart:', error.name);
    out.textContent = 'The chart is not available, so here are the numbers: ' + pages.join(', ');
  }
});''',
        extraFiles: {
          'stats.js': r'''console.log('stats.js loaded and run');
export function average(numbers) {
  return Math.round(numbers.reduce((a, b) => a + b, 0) / numbers.length);
}
export function best(numbers) {
  return Math.max(...numbers);
}''',
        },
        thingsToTry: [
          'Before tapping, the Console shows only main.js’s line: stats.js has not been loaded.',
          'Tap Show statistics twice. “stats.js loaded and run” appears once: the second import() reuses the module.',
          'Tap Show chart. chart.js does not exist, the catch block runs, and the page shows the numbers instead.',
          'Add a file called chart.js with export function draw(pages) { console.log(\'drawing\', pages.length, \'days\'); } and tap Show chart again.',
          'Change const stats = await import(...) to const stats = import(...) and tap. stats is now a promise, so stats.average is not a function.',
        ],
      ),
      explanationSummary: 'import(specifier) loads a module while the program runs and returns a promise for its namespace object. It loads and runs each file once, accepts names built at run time, and rejects when the file cannot be loaded, so wrap it in try and catch and offer a fallback.',
      underlyingRule: 'import() goes through the same load, link and evaluate steps as a static import, using the same module map, so an already loaded module is returned at once. Because it is asynchronous, the importing code continues while loading happens; the promise resolves after the module and its dependencies have been evaluated, or rejects if fetching, parsing or running any of them fails.',
      howToApplyElsewhere: 'Load rarely used screens, large libraries and per-language text with import() when they are first needed. Show a loading state while waiting, and always handle the rejection. import.meta.url lets a module find files next to itself: new URL(\'./data.json\', import.meta.url).',
      legacyComparison: LegacyComparison(
        bookChapter: 'Chapter 2, JavaScript Primer (adding scripts to a page)',
        legacyCode: r'''// Book-era style (paraphrased)
function showStats() {
  var script = document.createElement('script');
  script.src = 'stats.js'; // defines a global average()
  document.body.appendChild(script);
  setTimeout(function () {
    alert(average(pages)); // hope it has loaded by now
  }, 1000);
}''',
        modernCode: r'''async function showStats() {
  try {
    const { average } = await import('./stats.js');
    out.textContent = average(pages);
  } catch {
    out.textContent = 'Statistics are not available.';
  }
}''',
        whatChanged: [
          'Guessing with a timer replaced knowing: the promise resolves exactly when the module is ready.',
          'The loaded code no longer has to create globals; the namespace object hands over exactly its exports.',
          'A file that fails to load rejects the promise, so the page can show a fallback instead of a script error.',
          'Adding the same script tag twice ran the file twice. import() runs each module once.',
          'Build tools understand import() and can split an app into parts automatically.',
        ],
      ),
      exercises: [
        LessonExercise(
          id: 'l7_dynamic_ex1',
          type: AssessmentType.multipleChoice,
          conceptTag: 'import_returns_promise',
          learningObjective: 'Know what import() gives back.',
          instructions:
              "What does const result = import('./report.js') put in result?",
          options: [
            'A promise that resolves to the module’s namespace object',
            'The module’s default export, straight away',
            'undefined, because import() only runs the file',
            'The text of report.js',
          ],
          correctOptionIndex: 0,
          wrongOptionFeedback: {
            1: 'Loading takes time, so import() cannot return the module straight away.',
            2: 'It does run the file, but it also hands back the module through a promise.',
            3: 'The engine loads and runs the file; you get its exports, not its source code.',
          },
          hints: [
            'Loading a file takes time. How does JavaScript represent a value that arrives later?',
            'What did the demo use before import(...)?',
          ],
          explanation: 'import() returns a promise. When it resolves, its value is the namespace object, with one property per export and default for the default export.',
        ),
        LessonExercise(
          id: 'l7_dynamic_ex2',
          type: AssessmentType.codeCompletion,
          conceptTag: 'import_with_fallback',
          learningObjective: 'Load a file chosen at run time, with a fallback.',
          instructions: "Complete greet(lang). It loads ./lang-<lang>.js and returns its greeting export. If that file cannot be loaded, it loads ./lang-en.js instead. greet('fr') resolves to 'Bonjour' and greet('xx') to 'Hello'.",
          starterCode: "async function greet(lang) {\n  // load ./lang-<lang>.js and return its greeting\n  // if that fails, use ./lang-en.js instead\n}",
          page: ExercisePage(
            useModules: true,
            files: {
              'lang-en.js': "export const greeting = 'Hello';",
              'lang-fr.js': "export const greeting = 'Bonjour';",
            },
          ),
          behavioralTests: [
            BehavioralTestCase(
              description: "greet('fr') is 'Bonjour'",
              assertionScript: "return (await greet('fr')) === 'Bonjour';",
            ),
            BehavioralTestCase(
              description: "greet('en') is 'Hello'",
              assertionScript: "return (await greet('en')) === 'Hello';",
            ),
            BehavioralTestCase(
              description: 'an unknown language falls back to English',
              assertionScript: "return (await greet('xx')) === 'Hello';",
            ),
          ],
          hints: [
            'Build the name with a template literal: `./lang-\${lang}.js`.',
            'Put the first import() in try, and the English one in catch.',
          ],
          referenceSolution: "async function greet(lang) {\n  try {\n    const { greeting } = await import(`./lang-\${lang}.js`);\n    return greeting;\n  } catch {\n    const { greeting } = await import('./lang-en.js');\n    return greeting;\n  }\n}",
          explanation: 'import() takes any string, so the file can be chosen while the program runs. A missing file rejects the promise; await turns that into an exception, and catch loads the English file instead.',
        ),
        LessonExercise(
          id: 'l7_dynamic_ex3',
          type: AssessmentType.debugging,
          conceptTag: 'await_import',
          learningObjective: 'Wait for the module before using it.',
          instructions: "title() should resolve to the main export of titles.js, 'Welcome'. It resolves to undefined. Fix it.",
          starterCode: "async function title() {\n  const titles = import('./titles.js');\n  return titles.main;\n}",
          page: ExercisePage(
            useModules: true,
            files: {'titles.js': "export const main = 'Welcome';"},
          ),
          behavioralTests: [
            BehavioralTestCase(
              description: "title() resolves to 'Welcome'",
              assertionScript: "return (await title()) === 'Welcome';",
            ),
            BehavioralTestCase(
              description: 'it works when called twice at once',
              assertionScript: "const [a, b] = await Promise.all([title(), title()]); return a === 'Welcome' && b === 'Welcome';",
            ),
          ],
          hints: [
            'What kind of value does import() return?',
            'A promise has no property called main. Wait for it first.',
          ],
          referenceSolution: "async function title() {\n  const titles = await import('./titles.js');\n  return titles.main;\n}",
          explanation: 'Without await, titles is a promise, and promises have no main property. With await, titles is the namespace object, whose main property is the export.',
        ),
      ],
    ),
  ],
);
