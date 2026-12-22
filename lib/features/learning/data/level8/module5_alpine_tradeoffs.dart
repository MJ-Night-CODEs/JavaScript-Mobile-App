import '../../domain/curriculum_models.dart';

/// Level 8, Module 5: a small framework, Alpine.js, beside plain
/// JavaScript, and how to choose.
///
/// Book connection: Chapter 10 (dynamic menus), built from inline event
/// handlers that changed styles directly. Modernized with state that the
/// page follows, using Alpine's CSP build so no code runs from strings.
final CurriculumModule level8Module5 = CurriculumModule(
  id: 'l8_m5_alpine_tradeoffs',
  level: CurriculumLevel.level8Frameworks,
  title: 'Module 5: Frameworks & Trade-offs',
  description: 'Describe the page from state with Alpine.js, and know when plain JavaScript is better.',
  lessons: const [
    Lesson(
      id: 'l8_alpine_tradeoffs',
      contentVersion: 1,
      level: CurriculumLevel.level8Frameworks,
      moduleId: 'l8_m5_alpine_tradeoffs',
      moduleTitle: 'Module 5: Frameworks & Trade-offs',
      orderIndex: 39,
      title: 'Frameworks and Plain JavaScript',
      subtitle: 'Alpine.js: state, attributes that follow it, batched updates, and choosing what to use',
      estimatedMinutes: 26,
      prerequisiteLessonIds: [
        'l8_using_libraries',
        'l5_event_basics',
        'l3_event_loop_scheduling',
      ],
      analogy: 'With plain JavaScript you are the stage manager: when the story changes, you run around moving every prop yourself. With a framework you write the script, “the lamp is on when it is night”, and a crew watches the story and moves the props for you. The crew saves work and forgets nothing, but you have to learn how they work, and they come to every show, even a tiny one.',
      tokenDefinitions: {
        'Alpine': 'The object Alpine.js provides: Alpine.data, Alpine.start and more.',
        'x-data': 'Makes an element a component and names the data it uses.',
        'Alpine.data': 'Registers a named component: a function returning its data and methods.',
        'Alpine.start':
            'Scans the page and brings every x-data component to life.',
        'x-text': 'Keeps an element’s text equal to an expression.',
        '@click': 'Short for x-on:click: runs a method or expression on click.',
        'x-model': 'Keeps an input and a data property in step, both ways.',
        'x-for': 'Repeats a <template> once per item of a list.',
        'x-show': 'Shows or hides an element depending on an expression.',
        ':aria-label':
            'Short for x-bind: sets an attribute from an expression.',
        'Alpine.nextTick':
            'Waits until Alpine has applied pending changes to the page.',
        'alpine:init': 'An event fired just before Alpine starts, the place to register components.',
        'this': 'Inside a component’s methods, the component’s reactive data.',
        'reactive':
            'Data that the framework watches, so changing it updates the page.',
        'CSP build': 'A version of Alpine that never runs code from strings, so strict security rules allow it.',
      },
      keyTerms: {
        'Framework': 'Code that calls your code: you describe what you want, it decides when to act.',
        'Declarative':
            'Describing what the page should show for the current state.',
        'Imperative':
            'Writing each step that changes the page, as plain DOM code does.',
        'State': 'The data a page is drawn from, such as a count or a list.',
        'Inversion of control': 'With a framework, it calls your code; with a library, you call it.',
      },
      introduction: 'In Level 4 you changed the page step by step: find the element, set its text, add a listener, remember to update everything that depends on the data. A framework turns that around. You keep your data in one place and describe, in the HTML, which parts follow which data; when the data changes, the framework updates the page. Alpine.js is one of the smallest frameworks, about 45 KB, and works straight in the page. This lesson builds the same thing with and without it, then weighs the two.',
      problemSolved: 'Forgetting to update one part of the page when data changes, long code that keeps the DOM and the data in step by hand, and choosing a tool by fashion rather than by need.',
      whyJsNeedsIt: 'Most web apps today are built with frameworks: React, Vue, Svelte, Angular, or small ones such as Alpine. They differ in size and style, but the core idea, the page follows the state, is the same. Knowing what it does for you, and what it costs, helps you learn any of them and choose wisely.',
      commonMisunderstandings: [
        'A framework does not replace JavaScript. Your data and methods are ordinary JavaScript; the framework calls them.',
        'Changing data does not update the page instantly. Alpine batches changes and applies them a moment later, after a microtask.',
        'Attributes such as @click are not inline event handlers; Alpine reads them and adds real listeners.',
        'This app uses Alpine’s CSP build, which parses expressions itself instead of using eval, so the sandbox’s security rules allow it.',
        'Bigger frameworks are not always better. For one counter, plain JavaScript is smaller, faster and has nothing to learn.',
        'Frameworks need upkeep: new versions, changed APIs, and a learning curve for everyone who works on the code.',
        'Plain JavaScript is not old-fashioned. Many fast, well-made sites use no framework at all.',
      ],
      mentalModel: MentalModelDiagram(
        title: 'The page follows the state',
        caption: 'Your code changes data; the framework notices and updates every part that depends on it.',
        asciiOrSteps: 'plain JavaScript:  click → change data → YOU update each element\nframework:         click → change data → Alpine updates each element that uses it\n\n<span x-text="count">  ◀── follows ── count  ◀── changed by ── increment()',
        connections: 'Level 5 added listeners by hand; @click does it for you. Level 3’s microtasks explain why the page updates just after the data changes. Level 9 Module 4 explains why a framework must not run code from strings.',
        steps: [
          'Keep the data and the methods that change it in one component.',
          'Mark which elements follow which data, with x-text, x-show, x-for and x-model.',
          'Events run methods; methods only change data.',
          'Alpine notices the changes and updates the page in one batch.',
        ],
      ),
      demoCode: r'''import Alpine from './vendor/alpine.esm.js';
document.body.insertAdjacentHTML('beforeend', `
  <div x-data="counter">
    <button type="button" @click="increment">Add</button>
    <span x-text="count"></span>
  </div>`);
Alpine.data('counter', () => ({
  count: 0,
  increment() { this.count++; },
}));
Alpine.start();
const span = document.querySelector('span');
console.log(span.textContent);
document.querySelector('button').click();
await Alpine.nextTick();
console.log(span.textContent);''',
      demoLineNotes: [
        CodeLineNote(
          lineLabel: 'Line 1',
          explanation:
              'Imports Alpine’s module build from the app’s offline copy.',
        ),
        CodeLineNote(
          lineLabel: 'Line 2',
          explanation:
              'Adds some fixed markup, written here so the demo is one file.',
        ),
        CodeLineNote(
          lineLabel: 'Line 3',
          explanation: 'x-data makes this div a component named counter.',
        ),
        CodeLineNote(
          lineLabel: 'Line 4',
          explanation: '@click calls increment; no listener code is written.',
        ),
        CodeLineNote(
          lineLabel: 'Line 5',
          explanation: 'x-text keeps the span’s text equal to count.',
        ),
        CodeLineNote(lineLabel: 'Line 6', explanation: 'The markup ends.'),
        CodeLineNote(
          lineLabel: 'Line 7',
          explanation: 'Registers the component’s data and methods.',
        ),
        CodeLineNote(lineLabel: 'Line 8', explanation: 'The state.'),
        CodeLineNote(
          lineLabel: 'Line 9',
          explanation: 'A method only changes data; it never touches the page.',
        ),
        CodeLineNote(lineLabel: 'Line 10', explanation: 'The component ends.'),
        CodeLineNote(
          lineLabel: 'Line 11',
          explanation: 'Alpine reads the attributes and connects everything.',
        ),
        CodeLineNote(
          lineLabel: 'Line 12',
          explanation: 'The span Alpine is filling in.',
        ),
        CodeLineNote(
          lineLabel: 'Line 13',
          explanation: 'Alpine already wrote 0.',
        ),
        CodeLineNote(
          lineLabel: 'Line 14',
          explanation: 'A click, as a person would make.',
        ),
        CodeLineNote(
          lineLabel: 'Line 15',
          explanation: 'Waits for Alpine to apply the change to the page.',
        ),
        CodeLineNote(
          lineLabel: 'Line 16',
          explanation: 'The page followed the data: 1.',
        ),
      ],
      demoExpectedOutput: '0\n1',
      demoWhyItOccurs: 'Alpine.start found the x-data element, created the counter data, attached a click listener for @click and wrote count into the span. The click ran increment, which only changed count. Alpine noticed and updated the span on its next tick.',
      workedExamples: [
        WorkedExample(
          title: 'The same counter in plain JavaScript',
          code: r'''document.body.insertAdjacentHTML('beforeend', `
  <div id="counter">
    <button type="button">Add</button>
    <span>0</span>
  </div>`);
const state = { count: 0 };
const span = document.querySelector('#counter span');
function render() {
  span.textContent = state.count;
}
document.querySelector('#counter button').addEventListener('click', () => {
  state.count++;
  render();
});
document.querySelector('#counter button').click();
console.log(span.textContent);''',
          expectedOutput: '1',
          explanation: 'No framework, no download, and the update is immediate. The cost is that you find the elements, add the listener and call render yourself. For one counter that is nothing. For a page with dozens of values shown in many places, keeping every render call right is where frameworks earn their place.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'The same markup, without Alpine attributes.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'A plain container.',
            ),
            CodeLineNote(lineLabel: 'Line 3', explanation: 'The button.'),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'The text, written by hand at first.',
            ),
            CodeLineNote(lineLabel: 'Line 5', explanation: 'The markup ends.'),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: 'The state, in a plain object.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation: 'Finds the element to update.',
            ),
            CodeLineNote(
              lineLabel: 'Line 8',
              explanation: 'One function makes the page match the state.',
            ),
            CodeLineNote(lineLabel: 'Line 9', explanation: 'Writes the count.'),
            CodeLineNote(lineLabel: 'Line 10', explanation: 'render ends.'),
            CodeLineNote(
              lineLabel: 'Line 11',
              explanation: 'The listener, added by hand.',
            ),
            CodeLineNote(
              lineLabel: 'Line 12',
              explanation: 'Changes the state…',
            ),
            CodeLineNote(
              lineLabel: 'Line 13',
              explanation: '…and must remember to update the page.',
            ),
            CodeLineNote(
              lineLabel: 'Line 14',
              explanation: 'The listener ends.',
            ),
            CodeLineNote(lineLabel: 'Line 15', explanation: 'A click.'),
            CodeLineNote(
              lineLabel: 'Line 16',
              explanation: 'Already 1: plain DOM updates happen at once.',
            ),
          ],
        ),
        WorkedExample(
          title: 'Two-way binding and lists',
          code: r'''import Alpine from './vendor/alpine.esm.js';
document.body.insertAdjacentHTML('beforeend', `
  <div x-data="todos">
    <input x-model="draft" aria-label="New task">
    <button type="button" @click="add">Add</button>
    <ul><template x-for="item in items" :key="item"><li x-text="item"></li></template></ul>
  </div>`);
Alpine.data('todos', () => ({
  draft: '',
  items: ['Read Level 8'],
  add() { if (this.draft) this.items.push(this.draft); this.draft = ''; },
}));
Alpine.start();
const input = document.querySelector('input');
input.value = 'Build a chart';
input.dispatchEvent(new Event('input'));
document.querySelector('button').click();
await Alpine.nextTick();
console.log(document.querySelectorAll('li').length, input.value === '');''',
          expectedOutput: '2 true',
          explanation: 'x-model connects the input and draft in both directions: typing updates draft, and setting draft to "" empties the box. x-for repeats the template once per item and adds or removes list items as the array changes, like D3’s join. add never touches the DOM.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'Alpine’s module build.',
            ),
            CodeLineNote(lineLabel: 'Line 2', explanation: 'The markup.'),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'A component named todos.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'The input and draft stay in step.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'Calls add on click.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation:
                  'One <li> per item; :key tells Alpine which is which.',
            ),
            CodeLineNote(lineLabel: 'Line 7', explanation: 'The markup ends.'),
            CodeLineNote(
              lineLabel: 'Line 8',
              explanation: 'Registers the component.',
            ),
            CodeLineNote(
              lineLabel: 'Line 9',
              explanation: 'What is being typed.',
            ),
            CodeLineNote(
              lineLabel: 'Line 10',
              explanation: 'The list, with one item.',
            ),
            CodeLineNote(
              lineLabel: 'Line 11',
              explanation: 'Adds the draft and clears it: data only.',
            ),
            CodeLineNote(
              lineLabel: 'Line 12',
              explanation: 'The component ends.',
            ),
            CodeLineNote(lineLabel: 'Line 13', explanation: 'Starts Alpine.'),
            CodeLineNote(lineLabel: 'Line 14', explanation: 'The text box.'),
            CodeLineNote(lineLabel: 'Line 15', explanation: 'Types into it…'),
            CodeLineNote(
              lineLabel: 'Line 16',
              explanation: '…and sends the input event a person would.',
            ),
            CodeLineNote(lineLabel: 'Line 17', explanation: 'Taps Add.'),
            CodeLineNote(
              lineLabel: 'Line 18',
              explanation: 'Waits for the page to catch up.',
            ),
            CodeLineNote(
              lineLabel: 'Line 19',
              explanation: 'Two items, and the box was emptied through draft.',
            ),
          ],
        ),
      ],
      prediction: PredictionPrompt(
        question: 'The data changes from Hi to Bye. What does the span say right away, and after nextTick?',
        code: r'''import Alpine from './vendor/alpine.esm.js';
document.body.insertAdjacentHTML('beforeend', '<p x-data="note"><span x-text="text"></span></p>');
Alpine.data('note', () => ({ text: 'Hi' }));
Alpine.start();
const span = document.querySelector('span');
Alpine.$data(document.querySelector('p')).text = 'Bye';
console.log(span.textContent);
await Alpine.nextTick();
console.log(span.textContent);''',
        options: ['Hi then Bye', 'Bye then Bye', 'Hi then Hi', 'Bye then Hi'],
        correctIndex: 0,
        whyItOccurs: 'Alpine does not update the page the instant data changes. It queues the update and runs it in a microtask, so several changes in a row cause one update. Straight after the change the span still says Hi; once Alpine’s queued work has run, it says Bye.',
        wrongOptionFeedback: {
          1: 'Plain DOM code updates at once, but Alpine batches its updates for a moment later.',
          2: 'The change is applied, just not straight away; nextTick waits for it.',
          3: 'The page moves towards the data, never back.',
        },
      ),
      experiment: ExperimentPrompt(
        useModules: true,
        instructions: 'A reading list built with Alpine.js, from the app’s offline copy of its CSP build. The HTML says what follows which data; main.js only holds data and methods. Add and remove books, then change the attributes.',
        starterHtml: r'''<h1>Reading list</h1>
<div x-data="readingList">
  <form @submit.prevent="add">
    <label>Title <input x-model="draft" autocomplete="off"></label>
    <button type="submit">Add</button>
  </form>
  <p role="status" x-text="summary"></p>
  <p x-show="books.length === 0">Nothing to read yet.</p>
  <ul>
    <template x-for="book in books" :key="book.id">
      <li>
        <span x-text="book.title"></span>
        <button type="button" @click="remove(book.id)" :aria-label="'Remove ' + book.title">✕</button>
      </li>
    </template>
  </ul>
</div>''',
        starterCss: r'''body { font: 16px sans-serif; padding: 12px; }
input, button { font: inherit; min-height: 44px; }
li { margin: 4px 0; }
li button { min-width: 44px; margin-left: 8px; }''',
        starterJs: r'''import Alpine from './vendor/alpine.esm.js';

Alpine.data('readingList', () => ({
  draft: '',
  nextId: 3,
  books: [
    { id: 1, title: 'The Clockwork Garden' },
    { id: 2, title: 'Salt and Lanterns' },
  ],
  get summary() {
    return `${this.books.length} book${this.books.length === 1 ? '' : 's'} to read`;
  },
  add() {
    const title = this.draft.trim();
    if (!title) return;
    this.books.push({ id: this.nextId++, title });
    this.draft = '';
  },
  remove(id) {
    this.books = this.books.filter((book) => book.id !== id);
  },
}));

Alpine.start();
console.log('Alpine', Alpine.version, 'started');''',
        thingsToTry: [
          'Add a book and remove one. The summary, the list and the “nothing to read” line all follow books, yet no method touches the page.',
          'Remove every book. x-show reveals the message; nothing in main.js mentions it.',
          'Add <p x-text="draft.toUpperCase()"></p> inside the component and type. It follows draft as you type.',
          'Write the same reading list in plain JavaScript in a new file. Count the lines that keep the page in step by hand.',
          'Add an attribute onclick="alert(1)" to the Add button. The sandbox blocks it: inline handlers are code in strings. Alpine’s @click is not.',
        ],
      ),
      explanationSummary: 'A framework calls your code: you keep state and methods in components and describe, with attributes, which parts of the page follow which state. Alpine.js watches the state and updates the page in a batch after each change. Plain JavaScript does the same work by hand, with nothing to download or learn. Choose by the size of the job.',
      underlyingRule: 'Alpine wraps each component’s data in a reactive proxy. While an x-text or x-show expression runs, Alpine records which properties it reads; when one of them is later set, the expression is queued and re-run in a microtask, so many changes cause one update. Its CSP build evaluates expressions with its own small parser instead of new Function, which is why strict security policies allow it.',
      howToApplyElsewhere: 'For a small page or one widget, plain JavaScript with a single render function is often best. When many parts of a page depend on the same changing data, a framework saves bugs: Alpine for adding behaviour to existing pages, bigger ones such as Vue, React or Svelte for whole applications built with tools. Whatever you choose, keep state in one place and change it only through clear methods.',
      legacyComparison: LegacyComparison(
        bookChapter: 'Chapter 10, Creating Dynamic Menus',
        legacyCode: r'''<!-- Book-era style (paraphrased) -->
<a href="#" onmouseover="document.getElementById('menu')
     .style.visibility = 'visible'"
   onmouseout="document.getElementById('menu')
     .style.visibility = 'hidden'">Books</a>
<div id="menu" style="visibility: hidden"> ... </div>''',
        modernCode: r'''<div x-data="{ open: false }">
  <button type="button" @click="open = !open"
          :aria-expanded="open">Books</button>
  <ul x-show="open"> ... </ul>
</div>
<script defer src="vendor/alpine.js"></script>''',
        whatChanged: [
          'Inline handlers are JavaScript inside strings, which strict security rules block. Alpine’s CSP build reads its attributes without running strings as code.',
          'The menu’s state, open, lives in one place, and the page follows it, instead of styles being flipped by hand in many places.',
          'A button that opens on tap works with touch, keyboards and screen readers; hover-only menus did not.',
          'aria-expanded tells assistive technology whether the menu is open, and Alpine keeps it correct.',
          'The same idea scales from a menu to a whole app, which is why frameworks are now so common.',
        ],
      ),
      exercises: [
        LessonExercise(
          id: 'l8_alpine_ex1',
          type: AssessmentType.multipleChoice,
          conceptTag: 'framework_vs_library',
          learningObjective: 'Tell a framework from a library.',
          instructions:
              'What makes Alpine.js a framework, while Lodash is a library?',
          options: [
            'Alpine calls your code: you describe the page and supply methods, and it decides when to run them and update the page',
            'Alpine is bigger than Lodash',
            'Alpine can only be used with a build tool',
            'Alpine replaces JavaScript with HTML attributes',
          ],
          correctOptionIndex: 0,
          wrongOptionFeedback: {
            1: 'Size is not the difference; Alpine and Lodash are about the same size.',
            2: 'This app loads Alpine with a plain script tag or import, no build tool.',
            3: 'Your data and methods are still JavaScript; the attributes only connect them to the page.',
          },
          hints: [
            'With Lodash, who decides when _.groupBy runs?',
            'With Alpine, who decides when increment runs and when the span is updated?',
          ],
          explanation: 'You call a library’s functions when you choose. A framework is in charge of the flow: it calls your methods on events and updates the page itself. That is called inversion of control.',
        ),
        LessonExercise(
          id: 'l8_alpine_ex2',
          type: AssessmentType.codeCompletion,
          conceptTag: 'alpine_component',
          learningObjective: 'Write an Alpine component’s data and methods.',
          instructions: 'The page (shown below) loads Alpine with defer and uses a component named tally. Complete it: count starts at 0, add() adds one, reset() goes back to 0. Register it in the alpine:init listener, as the starter does.',
          starterCode: "document.addEventListener('alpine:init', () => {\n  Alpine.data('tally', () => ({\n    // count, add() and reset()\n  }));\n});",
          page: ExercisePage(
            html: '<div x-data="tally">\n  <button id="add" type="button" @click="add">Add</button>\n  <button id="reset" type="button" @click="reset">Reset</button>\n  <output x-text="count"></output>\n</div>\n<script defer src="vendor/alpine.js"></script>',
          ),
          behavioralTests: [
            BehavioralTestCase(
              description: 'the tally starts at 0',
              assertionScript: "await new Promise((ready) => document.readyState === 'loading' ? document.addEventListener('DOMContentLoaded', ready) : ready()); await Alpine.nextTick(); return document.querySelector('output').textContent === '0';",
            ),
            BehavioralTestCase(
              description: 'Add counts up',
              assertionScript: "await Alpine.nextTick(); document.querySelector('#add').click(); document.querySelector('#add').click(); await Alpine.nextTick(); return document.querySelector('output').textContent === '2';",
            ),
            BehavioralTestCase(
              description: 'Reset goes back to 0',
              assertionScript: "document.querySelector('#reset').click(); await Alpine.nextTick(); return document.querySelector('output').textContent === '0';",
            ),
          ],
          hints: [
            'The object needs a count property and two methods.',
            'Inside a method, this is the component’s data: this.count++.',
          ],
          referenceSolution: "document.addEventListener('alpine:init', () => {\n  Alpine.data('tally', () => ({\n    count: 0,\n    add() {\n      this.count++;\n    },\n    reset() {\n      this.count = 0;\n    },\n  }));\n});",
          explanation: 'Your code only describes data and how it changes. Alpine connected @click to add and reset, and x-text to count. Because the script tag uses defer, your code runs first and registers tally in time for alpine:init.',
        ),
        LessonExercise(
          id: 'l8_alpine_ex3',
          type: AssessmentType.codeCompletion,
          conceptTag: 'plain_js_equivalent',
          learningObjective: 'Build the same component without a framework.',
          instructions: 'The same tally, with no framework (the page is shown below). Complete setUpTally(root): keep a count, listen to #add and #reset, and update the output each time.',
          starterCode: "function setUpTally(root) {\n  const output = root.querySelector('output');\n  // keep a count, update output.textContent, and listen to #add and #reset\n}\nsetUpTally(document.querySelector('#tally'));",
          page: ExercisePage(
            html: '<div id="tally">\n  <button id="add" type="button">Add</button>\n  <button id="reset" type="button">Reset</button>\n  <output>0</output>\n</div>',
          ),
          behavioralTests: [
            BehavioralTestCase(
              description: 'Add counts up',
              assertionScript: "const add = document.querySelector('#add'); add.click(); add.click(); return document.querySelector('output').textContent === '2';",
            ),
            BehavioralTestCase(
              description: 'Reset goes back to 0',
              assertionScript: "document.querySelector('#reset').click(); return document.querySelector('output').textContent === '0';",
            ),
          ],
          hints: [
            'One render function that writes count into output keeps things in one place.',
            'Each listener changes count, then calls render.',
          ],
          referenceSolution: "function setUpTally(root) {\n  const output = root.querySelector('output');\n  let count = 0;\n  const render = () => {\n    output.textContent = count;\n  };\n  root.querySelector('#add').addEventListener('click', () => {\n    count++;\n    render();\n  });\n  root.querySelector('#reset').addEventListener('click', () => {\n    count = 0;\n    render();\n  });\n  render();\n}\nsetUpTally(document.querySelector('#tally'));",
          explanation: 'About the same amount of code, no download, and updates are immediate. Here plain JavaScript is the better choice. As the number of things that depend on count grows, the framework version stays the same size while render grows.',
        ),
      ],
    ),
  ],
);
