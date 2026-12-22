import '../../domain/curriculum_models.dart';

/// Level 8, Module 1: what a library is, how to load and choose one, and
/// Lodash beside plain JavaScript.
///
/// Book connection: Chapter 14 (adding plug-ins). Browser plug-ins are
/// gone; today code is borrowed as JavaScript libraries, which need
/// versions, licences and care about the supply chain.
final CurriculumModule level8Module1 = CurriculumModule(
  id: 'l8_m1_using_libraries',
  level: CurriculumLevel.level8Frameworks,
  title: 'Module 1: Using Libraries',
  description:
      'Borrow tested code wisely: load it, pin it, and know when not to.',
  lessons: const [
    Lesson(
      id: 'l8_using_libraries',
      contentVersion: 1,
      level: CurriculumLevel.level8Frameworks,
      moduleId: 'l8_m1_using_libraries',
      moduleTitle: 'Module 1: Using Libraries',
      orderIndex: 35,
      title: 'Borrowing Code Wisely: Lodash',
      subtitle: 'What a library is, how a page loads one, and when plain JavaScript is enough',
      estimatedMinutes: 24,
      prerequisiteLessonIds: ['l7_es_modules', 'l1_variables_bindings'],
      analogy: 'A library is a well-stocked toolbox someone else keeps sharp. You can borrow a tool instead of making your own, and it has been used thousands of times, so it is less likely to slip. But you carry the whole box with you, you trust whoever packed it, and sometimes the plain knife in your kitchen drawer, the language’s own features, would have done the job.',
      tokenDefinitions: {
        '_': 'The global variable the Lodash library defines; every Lodash function hangs off it.',
        '_.groupBy': 'Sorts a list into groups by a property, returning an object of arrays.',
        '_.sumBy': 'Adds up one property across a list.',
        '_.get': 'Reads a nested property by a path, with a default when any step is missing.',
        '_.chunk': 'Splits a list into arrays of a given size.',
        '_.cloneDeep':
            'Makes a full copy of an object, nested objects included.',
        '_.isEqual':
            'Compares two values by their contents rather than by identity.',
        '_.VERSION': 'The version of Lodash that is loaded.',
        'structuredClone':
            'A built-in function that makes a deep copy of most values.',
        '?.': 'Optional chaining: stops and gives undefined if the value before it is null or undefined.',
        '??': 'Gives the right-hand value when the left is null or undefined.',
        'reduce':
            'Builds one result by visiting each item of an array in turn.',
        '??=':
            'Assigns only when the variable or property is null or undefined.',
        'vendor/':
            'The folder this app serves its bundled, offline libraries from.',
      },
      keyTerms: {
        'Library': 'Code written by others that you call when you need it.',
        'Dependency': 'A library your project needs in order to work.',
        'Pinned version':
            'One exact version, so the library cannot change underneath you.',
        'Licence': 'The terms for using someone’s code. MIT and ISC allow almost anything if the notice is kept.',
        'Supply chain': 'Everyone whose code ends up in your app, and everyone who could change it.',
      },
      introduction: 'Nobody writes everything themselves. A library is a bundle of tested code you load into your page and call. Lodash, for example, has hundreds of small helpers for lists and objects. This lesson loads Lodash from this app’s offline copy, uses it, then writes the same helpers in plain JavaScript, so you can see what a library actually does and weigh it against the features the language now has built in.',
      problemSolved: 'Rewriting and re-debugging the same helpers in every project, and the opposite mistake: adding a large library to use one function the language already provides.',
      whyJsNeedsIt: 'JavaScript’s standard library was small for many years, so libraries such as Lodash filled the gaps. The language has since caught up in many places, but libraries are still how most code is shared, and every app you work on will depend on some.',
      commonMisunderstandings: [
        'A library is not magic. It is JavaScript like yours, and you can read it or write the parts you need.',
        'Loading a library is not free: every kilobyte is downloaded, read and run before the page is ready.',
        'Newer is not always better. Pin the version you tested, and upgrade on purpose.',
        'Free to download does not mean free of rules. Keep the licence notice, as this app does on its About screen.',
        'Many Lodash helpers now have built-in equivalents: structuredClone, ?. and ??, Array.prototype.flat and more.',
        'A library from a stranger runs with the same power as your own code, so choose well-known, maintained ones.',
      ],
      mentalModel: MentalModelDiagram(
        title: 'Load it, call it, weigh it',
        caption: 'A script tag or an import brings the library in; you call it; you check whether it earns its place.',
        asciiOrSteps: '<script src="vendor/lodash.js">  ─▶  defines _  ─▶  your code calls _.groupBy(...)\n\nweigh it:  size?  maintained?  licence?  built-in alternative?',
        connections: 'Level 7 showed modules and import, the other way to load a library. Level 1 Module 4 introduced arrays and objects, which Lodash works on. Level 9 Module 4 covers why code from others needs the same care as your own.',
        steps: [
          'Load the library before your code: a script tag defines a global; a module is imported.',
          'Call its functions like any other function.',
          'Understand what it does, well enough to write a small version yourself.',
          'Weigh it: download size, upkeep, licence and trust, against the built-in features.',
        ],
      ),
      demoCode: r'''const books = [
  { title: 'The Clockwork Garden', genre: 'fantasy', price: 1250 },
  { title: 'Salt and Lanterns', genre: 'history', price: 899 },
  { title: 'Night Trains to Nowhere', genre: 'fantasy', price: 1099 },
];
const byGenre = _.groupBy(books, 'genre');
console.log(Object.keys(byGenre).join(', '));
console.log(_.sumBy(byGenre.fantasy, 'price'));
console.log(_.get(books, '[1].title'));
console.log(_.get(books, '[9].title', 'none'));
console.log(_.chunk([1, 2, 3, 4, 5], 2).length);
console.log(_.VERSION);''',
      demoLineNotes: [
        CodeLineNote(
          lineLabel: 'Line 1',
          explanation: 'Some made-up books, prices in cents.',
        ),
        CodeLineNote(lineLabel: 'Line 2', explanation: 'A fantasy book.'),
        CodeLineNote(lineLabel: 'Line 3', explanation: 'A history book.'),
        CodeLineNote(lineLabel: 'Line 4', explanation: 'Another fantasy book.'),
        CodeLineNote(lineLabel: 'Line 5', explanation: 'The list ends.'),
        CodeLineNote(
          lineLabel: 'Line 6',
          explanation: '_ was defined by the script tag that loaded Lodash. groupBy sorts the books by genre.',
        ),
        CodeLineNote(
          lineLabel: 'Line 7',
          explanation: 'The groups are properties: fantasy, history.',
        ),
        CodeLineNote(
          lineLabel: 'Line 8',
          explanation: 'Adds the fantasy prices: 1250 + 1099.',
        ),
        CodeLineNote(
          lineLabel: 'Line 9',
          explanation: 'Reads a nested value by a path.',
        ),
        CodeLineNote(
          lineLabel: 'Line 10',
          explanation:
              'There is no book 9, so the default is used instead of an error.',
        ),
        CodeLineNote(
          lineLabel: 'Line 11',
          explanation: 'Five items in twos: [1, 2], [3, 4], [5].',
        ),
        CodeLineNote(
          lineLabel: 'Line 12',
          explanation: 'The exact version this app bundles.',
        ),
      ],
      demoExpectedOutput:
          'fantasy, history\n2349\nSalt and Lanterns\nnone\n3\n4.18.1',
      demoWhyItOccurs: 'The page loaded vendor/lodash.js with a script tag before this code ran, so the global _ exists. Each call is an ordinary function call: groupBy returns an object with one array per genre, sumBy adds a property, get follows a path and falls back to a default, and chunk splits a list.',
      workedExamples: [
        WorkedExample(
          title: 'Write the helper yourself, then compare',
          code: r'''function groupBy(list, key) {
  return list.reduce((groups, item) => {
    (groups[item[key]] ??= []).push(item);
    return groups;
  }, {});
}
const pets = [{ name: 'Rex', kind: 'dog' }, { name: 'Tom', kind: 'cat' }, { name: 'Ada', kind: 'dog' }];
const mine = groupBy(pets, 'kind');
const theirs = _.groupBy(pets, 'kind');
console.log(_.isEqual(mine, theirs));
console.log(mine.dog.map((pet) => pet.name).join(', '));''',
          expectedOutput: 'true\nRex, Ada',
          explanation: 'Five lines of plain JavaScript do what _.groupBy does for this case. Lodash’s version handles more: functions instead of keys, objects instead of arrays, odd inputs. Writing a small version first shows what the library saves you, and whether you need it at all. Newer browsers also have a built-in Object.groupBy.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'A home-made groupBy.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'reduce builds one object, starting from {}.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation:
                  'Creates the group’s array if needed, then adds the item.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'Passes the object to the next step.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'Starts with an empty object.',
            ),
            CodeLineNote(lineLabel: 'Line 6', explanation: 'groupBy ends.'),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation: 'Three pets of two kinds.',
            ),
            CodeLineNote(lineLabel: 'Line 8', explanation: 'Our version.'),
            CodeLineNote(lineLabel: 'Line 9', explanation: 'Lodash’s version.'),
            CodeLineNote(
              lineLabel: 'Line 10',
              explanation: 'isEqual compares contents: they match.',
            ),
            CodeLineNote(
              lineLabel: 'Line 11',
              explanation: 'The dogs, in their original order.',
            ),
          ],
        ),
        WorkedExample(
          title: 'A deep copy, from the library and from the language',
          code: r'''const order = { id: 7, items: [{ name: 'pen', qty: 1 }] };
const shallow = { ...order };
const deep = _.cloneDeep(order);
const builtIn = structuredClone(order);
order.items[0].qty = 5;
console.log(shallow.items[0].qty);
console.log(deep.items[0].qty);
console.log(builtIn.items[0].qty);''',
          expectedOutput: '5\n1\n1',
          explanation: 'Spreading copies only the top level, so shallow still shares the items array with order. _.cloneDeep copies everything, and for years it was the usual answer. Today structuredClone does the same job and is built into browsers and Node.js, so a page that only needs deep copies does not need Lodash at all.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'An object with a nested array.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'Spread: a new outer object, the same inner array.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'Lodash’s full copy.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'The built-in full copy.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'Changes the original, deep inside.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: 'The shallow copy sees it: 5.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation: 'The deep copy does not: 1.',
            ),
            CodeLineNote(
              lineLabel: 'Line 8',
              explanation: 'Neither does the built-in one: 1.',
            ),
          ],
        ),
      ],
      prediction: PredictionPrompt(
        question: 'The order has no address. What do the Lodash line and the plain line print?',
        code: r'''const order = { id: 7, customer: { name: 'Ada' } };
console.log(_.get(order, 'customer.address.city', 'unknown'));
console.log(order.customer.address?.city ?? 'unknown');''',
        options: [
          'unknown then unknown',
          'unknown then TypeError: Cannot read properties of undefined',
          'undefined then unknown',
          'unknown then undefined',
        ],
        correctIndex: 0,
        whyItOccurs: '_.get stops at the first missing step and returns the default. ?. does the same in plain JavaScript: address is undefined, so ?.city gives undefined instead of throwing, and ?? swaps in "unknown". The language now does what _.get was often used for.',
        wrongOptionFeedback: {
          1: 'Without ?. this would throw, but optional chaining stops at the missing address.',
          2: '_.get uses the default when the value is missing, so it never returns undefined here.',
          3: '?? replaces the undefined with "unknown".',
        },
      ),
      experiment: ExperimentPrompt(
        instructions: 'A small catalogue that uses Lodash from the app’s offline copy: the page loads it with a script tag in its HTML. Type in the search box, then compare Lodash with the plain versions the comments suggest.',
        starterHtml: r'''<h1>Catalogue</h1>
<label>Search <input id="q" autocomplete="off"></label>
<div id="groups"></div>
<p id="about" role="status"></p>
<script src="vendor/lodash.js"></script>''',
        starterCss: r'''body { font: 16px sans-serif; padding: 12px; }
input { font: inherit; }
h2 { font-size: 1.1em; margin-bottom: 4px; text-transform: capitalize; }''',
        starterJs: r'''const books = [
  { title: 'The Clockwork Garden', genre: 'fantasy', price: 1250 },
  { title: 'Salt and Lanterns', genre: 'history', price: 899 },
  { title: 'A Map of Small Rivers', genre: 'travel', price: 1500 },
  { title: 'Night Trains to Nowhere', genre: 'fantasy', price: 1099 },
  { title: 'The Patient Lighthouse', genre: 'history', price: 750 },
];
document.querySelector('#about').textContent = `Lodash ${_.VERSION}, loaded from vendor/lodash.js`;

function render(text) {
  const matches = books.filter((book) => book.title.toLowerCase().includes(text.toLowerCase()));
  // Plain alternative: Object.groupBy(matches, (book) => book.genre) in newer browsers.
  const groups = _.groupBy(matches, 'genre');
  const sections = Object.entries(groups).map(([genre, list]) => {
    const section = document.createElement('section');
    const heading = document.createElement('h2');
    heading.textContent = `${genre} (${list.length})`;
    const items = document.createElement('ul');
    for (const book of _.sortBy(list, 'price')) {
      const li = document.createElement('li');
      li.textContent = `${book.title} · ${(book.price / 100).toFixed(2)}`;
      items.append(li);
    }
    section.append(heading, items);
    return section;
  });
  document.querySelector('#groups').replaceChildren(...sections);
}

// Plain alternative: the debounce you wrote in Level 9 Module 3.
const search = _.debounce((text) => {
  console.log('searching for', JSON.stringify(text));
  render(text);
}, 250);
document.querySelector('#q').addEventListener('input', (event) => search(event.target.value));
render('');''',
        thingsToTry: [
          'Type “the” quickly. The Console shows one search after you pause: _.debounce did the waiting.',
          'Replace _.sortBy(list, \'price\') with list.toSorted((a, b) => a.price - b.price). The page looks the same: the language now has this built in.',
          'Remove the script tag from the HTML and run again. The page fails with “_ is not defined”: the library must load before your code.',
          'Type _.VERSION, or console.log(Object.keys(_).length), to see how many helpers one script tag brought in.',
          'Read the licences: Settings, About, Privacy Policy & Licences lists Lodash and the other bundled libraries.',
        ],
      ),
      explanationSummary: 'A library is someone else’s tested code that you load and call. Load it before your code, pin the version, keep its licence, and understand what it does well enough to write a small version. Before adding one, check whether the language already has the feature.',
      underlyingRule: 'A classic script that defines a global, such as _, makes it available to every script that runs after it; a module library is imported instead and creates no global. Either way the library runs with the same permissions as your own code, and its size is paid by every visitor before the page responds.',
      howToApplyElsewhere: 'In real projects, libraries are installed with npm, which records exact versions in a lock file, and a build tool bundles only the parts you import, such as import groupBy from "lodash/groupBy". Prefer small, focused, well-maintained libraries; check the size, licence, last release and open issues; and remove a library when the language catches up.',
      legacyComparison: LegacyComparison(
        bookChapter: 'Chapter 14, Adding Plug-ins',
        legacyCode: r'''<!-- Book-era style (paraphrased) -->
<embed src="tune.mid" autostart="true" hidden="true">
<script>
if (navigator.plugins["LiveAudio"]) {
  document.embeds[0].play(false);
} else {
  alert("Please install the plug-in");
}
</script>''',
        modernCode: r'''<!-- Built into every browser, no plug-in -->
<audio src="tune.mp3" controls></audio>

<!-- Borrowed code is plain JavaScript, a pinned copy -->
<script src="vendor/lodash.js"></script>
<script type="module" src="main.js"></script>''',
        whatChanged: [
          'Plug-ins were separate programs installed on the computer, outside the browser’s safety rules. Browsers have removed them.',
          'Most of what plug-ins did, sound, video, graphics, is now built into the browser.',
          'Borrowed code today is plain JavaScript that runs with the page’s own permissions, no more.',
          'You serve a pinned copy of the library yourself, so it cannot change, or disappear, without you noticing.',
          'Licences and supply-chain risks are part of choosing a library; this app lists its bundled libraries’ licences.',
        ],
      ),
      exercises: [
        LessonExercise(
          id: 'l8_libs_ex1',
          type: AssessmentType.multipleChoice,
          conceptTag: 'library_or_builtin',
          learningObjective: 'Prefer a built-in feature when it does the job.',
          instructions: 'A page only needs to make a deep copy of one settings object, in a modern browser. What is the lightest good choice?',
          options: [
            'structuredClone(settings)',
            'Load all of Lodash and call _.cloneDeep(settings)',
            '{ ...settings }',
            'JSON.parse(JSON.stringify(settings)), which copies every kind of value',
          ],
          correctOptionIndex: 0,
          wrongOptionFeedback: {
            1: 'It works, but adds about 70 KB to download for one feature the browser already has.',
            2: 'Spread makes a shallow copy: nested objects are still shared.',
            3: 'This loses Dates, Maps, undefined values and more, so it does not copy every kind of value.',
          },
          hints: [
            'Which option needs nothing extra downloaded?',
            'Remember the second worked example.',
          ],
          explanation: 'structuredClone is built in and makes a deep copy. A library is worth its size when it saves real work, not for a single feature the platform already has.',
        ),
        LessonExercise(
          id: 'l8_libs_ex2',
          type: AssessmentType.codeCompletion,
          conceptTag: 'use_lodash',
          learningObjective: 'Use library functions to transform data.',
          instructions: 'Lodash is loaded. Complete cheapestByGenre(books): it returns an object with one property per genre, whose value is the title of that genre’s cheapest book. You can use _.groupBy, _.mapValues and _.minBy, or plain JavaScript.',
          starterCode: 'function cheapestByGenre(books) {\n  // group by genre, then keep the title of the cheapest book in each group\n}',
          page: ExercisePage(
            html: '<div id="app"></div>\n<script src="vendor/lodash.js"></script>',
          ),
          behavioralTests: [
            BehavioralTestCase(
              description: 'finds the cheapest title in each genre',
              assertionScript: 'const r = cheapestByGenre([{ title: "A", genre: "x", price: 5 }, { title: "B", genre: "x", price: 3 }, { title: "C", genre: "y", price: 9 }]); return r.x === "B" && r.y === "C";',
            ),
            BehavioralTestCase(
              description: 'no books gives an empty object',
              assertionScript:
                  'return Object.keys(cheapestByGenre([])).length === 0;',
            ),
          ],
          hints: [
            "_.groupBy(books, 'genre') gives { genre: [books] }.",
            "_.mapValues(groups, (list) => _.minBy(list, 'price').title) turns each list into a title.",
          ],
          referenceSolution: "function cheapestByGenre(books) {\n  const groups = _.groupBy(books, 'genre');\n  return _.mapValues(groups, (list) => _.minBy(list, 'price').title);\n}",
          explanation: 'groupBy splits the list, mapValues transforms each group, and minBy picks by price. Three tested helpers replace a loop with a few variables, which is the trade a library offers.',
        ),
        LessonExercise(
          id: 'l8_libs_ex3',
          type: AssessmentType.codeCompletion,
          conceptTag: 'write_your_own_helper',
          learningObjective: 'Write a small version of a library helper.',
          instructions: 'Write chunk(list, size) yourself: it splits list into arrays of at most size items, without changing list. The checks compare your answers with Lodash’s _.chunk.',
          starterCode: 'function chunk(list, size) {\n  // split list into arrays of at most size items\n}',
          page: ExercisePage(
            html: '<div id="app"></div>\n<script src="vendor/lodash.js"></script>',
          ),
          behavioralTests: [
            BehavioralTestCase(
              description: 'matches _.chunk on several lists',
              assertionScript: 'const cases = [[[1, 2, 3, 4, 5], 2], [[1, 2, 3], 3], [[], 4], [["a", "b", "c", "d"], 1]]; return cases.every(([list, size]) => _.isEqual(chunk(list, size), _.chunk(list, size)));',
            ),
            BehavioralTestCase(
              description: 'does not change the original list',
              assertionScript: 'const list = [1, 2, 3]; const result = chunk(list, 2); return Array.isArray(result) && list.length === 3;',
            ),
          ],
          hints: [
            'Loop with i going 0, size, 2 × size, … while i is less than list.length.',
            'list.slice(i, i + size) copies one chunk without changing list.',
          ],
          referenceSolution: 'function chunk(list, size) {\n  const result = [];\n  for (let i = 0; i < list.length; i += size) {\n    result.push(list.slice(i, i + size));\n  }\n  return result;\n}',
          explanation: 'A library helper is usually a few lines of ordinary JavaScript plus care for unusual inputs. Being able to write the small version helps you judge whether a whole library is worth adding.',
        ),
      ],
    ),
  ],
);
