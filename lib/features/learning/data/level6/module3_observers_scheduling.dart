import '../../domain/curriculum_models.dart';

/// Level 6, Module 3: MutationObserver, IntersectionObserver, ResizeObserver
/// and requestAnimationFrame.
///
/// Book connection: Chapters 4–5 and the bookstore project rotate banners
/// with string-based setTimeout and move backgrounds with a 50 ms
/// setInterval. Observers and requestAnimationFrame are the modern,
/// battery-friendly replacements.
final CurriculumModule level6Module3 = CurriculumModule(
  id: 'l6_m3_observers_scheduling',
  level: CurriculumLevel.level6BrowserApis,
  title: 'Module 3: Observers & Animation Timing',
  description: 'Let the browser tell you when the page changes, scrolls into view or resizes.',
  lessons: const [
    Lesson(
      id: 'l6_observers_scheduling',
      contentVersion: 1,
      level: CurriculumLevel.level6BrowserApis,
      moduleId: 'l6_m3_observers_scheduling',
      moduleTitle: 'Module 3: Observers & Animation Timing',
      orderIndex: 29,
      title: 'Watch the Page with Observers',
      subtitle: 'MutationObserver, IntersectionObserver, ResizeObserver and requestAnimationFrame',
      estimatedMinutes: 22,
      analogy: 'Polling with setInterval is like a child asking “are we there yet?” every few seconds. Observers are like asking the driver to tap you on the shoulder when the exit appears. You describe what you care about once, and the browser calls you, in a batch, at a sensible moment.',
      tokenDefinitions: {
        'MutationObserver': 'Reports DOM changes (children, attributes, text) in batches, delivered as a microtask.',
        'observe': 'Starts watching a target with an options object that says which changes matter.',
        'disconnect': 'Stops an observer from receiving more records. Call it when the work is done.',
        'takeRecords': 'Returns pending records immediately and empties the queue without calling the callback.',
        'records':
            'The batch of MutationRecord objects passed to the callback.',
        'childList': 'Observer option for added and removed child nodes.',
        'attributeOldValue': 'Observer option that records the attribute value before each change.',
        'IntersectionObserver': 'Reports when an element enters or leaves the viewport (or another root) by a threshold.',
        'isIntersecting':
            'True when the observed element currently overlaps the root area.',
        'ResizeObserver':
            'Reports changes to an element’s size, not the window’s.',
        'contentRect': 'The observed element’s content box size in CSS pixels.',
        'requestAnimationFrame': 'Runs a callback just before the next repaint, pausing in hidden tabs to save battery.',
        'cancelAnimationFrame': 'Cancels a scheduled animation frame callback.',
        'queueMicrotask':
            'Queues a function as a microtask after the current script.',
      },
      keyTerms: {
        'Observer pattern': 'Register interest once; the producer notifies you when something relevant happens.',
        'Batching': 'Several changes are collected and delivered together in one callback.',
        'Frame':
            'One repaint of the page, about every 16.7 ms on a 60 Hz screen.',
        'Polling': 'Repeatedly checking for a change on a timer, even when nothing changed.',
      },
      introduction: 'Pages change constantly: lists grow, panels resize and content scrolls into view. Older code discovered these changes by polling with timers or by listening to every scroll event. Observers turn the question around: you describe what to watch, and the browser delivers a batch of records at the right time. requestAnimationFrame does the same for animation, syncing your updates with the screen.',
      problemSolved: 'Observers remove wasted work: no timer firing when nothing changed, and no layout reads on every scroll pixel. Lazy loading, infinite lists, responsive components and smooth animation all depend on them.',
      whyJsNeedsIt: 'Phones have limited CPU and battery. A 50 ms interval runs 20 times a second forever, while an observer runs only when something actually happens, and requestAnimationFrame pauses in background tabs.',
      commonMisunderstandings: [
        'MutationObserver callbacks are not synchronous. Several changes are batched and delivered later as a microtask.',
        'A MutationObserver does not see changes made before observe() was called.',
        'Observers keep running until disconnect(). Forgetting it can leak memory and work in long-lived pages.',
        'IntersectionObserver fires once right after observe() with the current state, even if nothing has scrolled yet.',
        'ResizeObserver watches an element’s box, which can change without the window resizing, for example when text is added.',
        'requestAnimationFrame runs once per call. Animate by requesting the next frame from inside the callback.',
        'Animation should respect the prefers-reduced-motion user setting.',
        'Passing a string to setTimeout, as old code did, evaluates code from text, is blocked by strict CSPs, and should never be used.',
      ],
      mentalModel: MentalModelDiagram(
        title: 'Describe once, get notified in batches',
        caption: 'Changes queue up as records; the browser delivers them together at a checkpoint.',
        asciiOrSteps: 'new XObserver(callback) → observe(target, options) → changes happen → records queue → browser delivers batch (microtask / before paint) → disconnect when done',
        connections: 'Level 3 Module 1 explained microtasks; MutationObserver delivery is one. Level 4 Module 3 changed the DOM; now the page can react to those changes without the code that made them.',
        steps: [
          'Create the observer with a callback that receives a list of records or entries.',
          'Call observe with a target and options describing which changes matter.',
          'Changes are collected and delivered together: mutations at the next microtask checkpoint, intersections and resizes around rendering.',
          'Call disconnect (or unobserve) when you no longer need updates.',
        ],
      ),
      demoCode: r'''const list = document.createElement('ul');
document.body.append(list);
const observer = new MutationObserver((records) => {
  console.log('batch of', records.length);
  for (const record of records) console.log(record.type, record.addedNodes.length);
});
observer.observe(list, { childList: true });
list.append(document.createElement('li'));
list.append(document.createElement('li'));
console.log('sync code done');
queueMicrotask(() => console.log('later microtask'));''',
      demoLineNotes: [
        CodeLineNote(
          lineLabel: 'Line 1',
          explanation: 'A list element is created.',
        ),
        CodeLineNote(
          lineLabel: 'Line 2',
          explanation: 'It is attached to the page.',
        ),
        CodeLineNote(
          lineLabel: 'Line 3',
          explanation: 'The observer callback receives an array of records.',
        ),
        CodeLineNote(
          lineLabel: 'Line 4',
          explanation: 'It reports how many changes arrived together.',
        ),
        CodeLineNote(
          lineLabel: 'Line 5',
          explanation: 'Each record names its type and the nodes it added.',
        ),
        CodeLineNote(lineLabel: 'Line 6', explanation: 'The callback ends.'),
        CodeLineNote(
          lineLabel: 'Line 7',
          explanation:
              'Only child additions and removals on the list are watched.',
        ),
        CodeLineNote(
          lineLabel: 'Line 8',
          explanation:
              'The first change queues a record and schedules delivery.',
        ),
        CodeLineNote(
          lineLabel: 'Line 9',
          explanation: 'The second change joins the same pending batch.',
        ),
        CodeLineNote(
          lineLabel: 'Line 10',
          explanation: 'Synchronous code finishes before any callback runs.',
        ),
        CodeLineNote(
          lineLabel: 'Line 11',
          explanation: 'This microtask was queued after the observer’s delivery, so it runs last.',
        ),
      ],
      demoExpectedOutput: 'sync code done\nbatch of 2\nchildList 1\nchildList 1\nlater microtask',
      demoWhyItOccurs: 'Mutations are recorded synchronously but delivered later. The first change schedules one delivery microtask; the second joins its batch. The current script finishes, then microtasks run in order: the observer’s batch, then the later queueMicrotask callback.',
      workedExamples: [
        WorkedExample(
          title: 'See old values of a changing attribute',
          code: r'''const box = document.createElement('div');
box.dataset.state = 'idle';
const mo = new MutationObserver((records) => {
  console.log(records.map((r) => r.oldValue).join(' → '), '| now:', box.dataset.state);
  mo.disconnect();
});
mo.observe(box, { attributes: true, attributeOldValue: true, attributeFilter: ['data-state'] });
box.dataset.state = 'loading';
box.dataset.state = 'done';
box.title = 'not watched';''',
          expectedOutput: 'idle → loading | now: done',
          explanation: 'Each record remembers the value before its change, while reading the element shows the final value. attributeFilter keeps the unrelated title change out of the batch.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'A detached element is enough to observe.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'The starting state is idle.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'The callback receives every record in the batch.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation:
                  'Old values are listed and compared with the current value.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'The observer stops after one batch.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: 'The callback ends.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation: 'Only data-state changes are watched, with old values recorded.',
            ),
            CodeLineNote(
              lineLabel: 'Line 8',
              explanation: 'First change: idle becomes loading.',
            ),
            CodeLineNote(
              lineLabel: 'Line 9',
              explanation: 'Second change: loading becomes done.',
            ),
            CodeLineNote(
              lineLabel: 'Line 10',
              explanation: 'This attribute is filtered out.',
            ),
          ],
        ),
        WorkedExample(
          title: 'React when an element changes size',
          code: r'''const panel = document.createElement('div');
panel.style.width = '120px';
document.body.append(panel);
const ro = new ResizeObserver((entries) => {
  console.log(Math.round(entries[0].contentRect.width));
});
ro.observe(panel);
setTimeout(() => { panel.style.width = '200px'; }, 50);
setTimeout(() => ro.disconnect(), 300);''',
          expectedOutput: '120\n200',
          explanation: 'ResizeObserver reports the initial size once observation starts, then again when the element’s box changes. It watches the element, not the window, so components can adapt to the space they are given.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'A panel element is created.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'It starts 120 CSS pixels wide.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'It must be in the page to have a size.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'The callback receives size entries.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'The content box width is printed.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: 'The callback ends.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation: 'Observation starts and reports 120.',
            ),
            CodeLineNote(
              lineLabel: 'Line 8',
              explanation: 'Later the width changes and 200 is reported.',
            ),
            CodeLineNote(
              lineLabel: 'Line 9',
              explanation: 'The observer is cleaned up.',
            ),
          ],
        ),
      ],
      prediction: PredictionPrompt(
        question:
            'An attribute changes twice before any callback runs. What prints?',
        code: r'''const el = document.createElement('p');
new MutationObserver(() => console.log('B')).observe(el, { attributes: true });
el.id = 'x';
el.id = 'y';
console.log('A');''',
        options: ['B, B, A', 'B, A', 'A, B', 'A, B, B'],
        correctIndex: 2,
        whyItOccurs: 'Both changes are recorded into one pending batch. The synchronous console.log("A") runs first, then the observer callback runs once as a microtask with two records, printing B once.',
        wrongOptionFeedback: {
          0: 'MutationObserver callbacks never run synchronously in the middle of your script.',
          1: 'The callback runs after the current script, so A prints before B.',
          3: 'The two changes are batched into a single callback call.',
        },
      ),
      experiment: ExperimentPrompt(
        instructions: 'A bookstore shelf that lazy-loads covers as you scroll, logs every shelf change, adapts to its own width, and has a reduced-motion-aware banner animation. Scroll inside the shelf, add books, resize the shelf and toggle the banner.',
        starterHtml: r'''<p id="banner" aria-hidden="true">📚 New arrivals this week 📚</p>
<button id="animate" type="button">Start banner</button>
<button id="add" type="button">Add a book</button>
<button id="wider" type="button">Toggle shelf width</button>
<p id="stats" role="status"></p>
<div id="shelf"></div>
<h2>Shelf change log</h2>
<ol id="log"></ol>''',
        starterCss: r'''body { font: 16px sans-serif; padding: 12px; overflow-x: hidden; }
button { min-height: 44px; margin: 4px 4px 4px 0; font: inherit; }
#banner { white-space: nowrap; will-change: transform; }
#shelf { height: 220px; overflow-y: auto; border: 2px solid #6b7280; width: 90%; transition: width .3s; }
#shelf.narrow { width: 55%; }
.book { margin: 8px; padding: 18px 8px; background: #e5e7eb; color: #111827; border-radius: 6px; }
.book.seen { background: #fde68a; }
#shelf.compact .book { padding: 6px 8px; font-size: 14px; }''',
        starterJs: r'''const $ = (selector) => document.querySelector(selector);
const shelf = $('#shelf');
let seen = 0;

// 1. IntersectionObserver: "load" a cover the first time it becomes visible.
const io = new IntersectionObserver((entries) => {
  for (const entry of entries) {
    if (!entry.isIntersecting) continue;
    entry.target.classList.add('seen');
    entry.target.textContent += ' — cover loaded';
    io.unobserve(entry.target); // load once, then stop watching it
    seen += 1;
  }
  $('#stats').textContent = `Covers loaded: ${seen} of ${shelf.children.length}`;
}, { root: shelf, threshold: 0.6 });

// 2. MutationObserver: log changes made by any code, in batches.
const mo = new MutationObserver((records) => {
  const added = records.reduce((sum, r) => sum + r.addedNodes.length, 0);
  const item = document.createElement('li');
  item.textContent = `${records.length} record(s), ${added} book(s) added`;
  $('#log').prepend(item);
});
mo.observe(shelf, { childList: true });

// 3. ResizeObserver: switch layout based on the shelf's own width.
const ro = new ResizeObserver(([entry]) => {
  shelf.classList.toggle('compact', entry.contentRect.width < 260);
});
ro.observe(shelf);

let count = 0;
function addBook() {
  count += 1;
  const book = document.createElement('div');
  book.className = 'book';
  book.textContent = `Book ${count}`;
  shelf.append(book);
  io.observe(book);
}
for (let i = 0; i < 12; i++) addBook(); // one batch of 12 records
$('#add').addEventListener('click', addBook);
$('#wider').addEventListener('click', () => shelf.classList.toggle('narrow'));

// 4. requestAnimationFrame banner that respects reduced motion.
const reduceMotion = matchMedia('(prefers-reduced-motion: reduce)').matches;
let frameId = null;
let start = 0;
function frame(time) {
  if (!start) start = time;
  const x = ((time - start) / 20) % 300;
  $('#banner').style.transform = `translateX(${x - 100}px)`;
  frameId = requestAnimationFrame(frame);
}
$('#animate').addEventListener('click', () => {
  if (reduceMotion) {
    $('#animate').textContent = 'Animation off (reduced motion setting)';
    return;
  }
  if (frameId === null) {
    start = 0;
    frameId = requestAnimationFrame(frame);
    $('#animate').textContent = 'Stop banner';
  } else {
    cancelAnimationFrame(frameId);
    frameId = null;
    $('#animate').textContent = 'Start banner';
  }
});
console.log('Observers ready. Reduced motion:', reduceMotion);''',
        thingsToTry: [
          'Scroll the shelf slowly. Each book turns yellow only once it is mostly visible, which is how lazy-loaded images work.',
          'The log’s first line shows 12 additions delivered as one batch. Tap Add a book and compare the batch sizes.',
          'Toggle the shelf width. ResizeObserver switches to the compact layout from the shelf’s own width, without any window resize event.',
          'Start the banner and compare it with the book’s 50 ms setInterval approach: requestAnimationFrame matches the screen’s refresh and pauses when the page is hidden.',
        ],
      ),
      explanationSummary: 'Observers replace polling. MutationObserver batches DOM changes into a microtask, IntersectionObserver reports visibility against a root, ResizeObserver reports an element’s size, and requestAnimationFrame schedules visual updates right before the next paint.',
      underlyingRule: 'An observer queues records while changes happen and delivers them together: MutationObserver at the next microtask checkpoint, IntersectionObserver and ResizeObserver as part of the rendering steps. Each observer continues until disconnect() or unobserve() is called. requestAnimationFrame callbacks run once per frame before paint and are throttled in hidden pages.',
      howToApplyElsewhere: 'Lazy-load images and analytics with IntersectionObserver. Build components that adapt to their container with ResizeObserver. Use MutationObserver for tooling or for reacting to third-party DOM changes. Animate with requestAnimationFrame or CSS, and respect reduced motion.',
      legacyComparison: LegacyComparison(
        bookChapter:
            'Chapters 4–5, image and background effects (bookstore project)',
        legacyCode: r'''// Book-era style (paraphrased)
var banners = new Array("a.gif", "b.gif", "c.gif");
var current = 0;
function rotate() {
  current = (current + 1) % banners.length;
  document.images["Banner"].src = banners[current];
  setTimeout("rotate()", 3000);   // code as a string
}
var offset = 0;
setInterval("scrollBg()", 50);    // 20 times a second, forever
function scrollBg() {
  offset++;
  document.body.style.backgroundPosition = "0 " + offset;
}''',
        modernCode: r'''// Today
const banner = document.querySelector('#banner');
const reduce = matchMedia('(prefers-reduced-motion: reduce)').matches;
let index = 0;
const timer = reduce ? null : setInterval(() => {
  index = (index + 1) % sources.length;
  banner.src = sources[index];       // function, not a string
}, 3000);

function step(time) {                // smooth, paused when hidden
  bg.style.transform = `translateY(${(time / 50) % 50}px)`;
  requestAnimationFrame(step);
}
if (!reduce) requestAnimationFrame(step);

new IntersectionObserver(([entry]) => {   // only load when visible
  if (entry.isIntersecting) img.src = img.dataset.src;
}).observe(img);''',
        whatChanged: [
          'setTimeout("rotate()") evaluates a string as code. It is slow, unsafe, and blocked by strict Content Security Policies such as this lab’s. Always pass a function.',
          'A 50 ms setInterval wakes the CPU 20 times a second even when the tab is hidden. requestAnimationFrame matches the screen refresh and pauses in background tabs.',
          'Animating transform instead of backgroundPosition lets the browser move pixels on the GPU without redoing layout.',
          'Moving content can make some people dizzy. Checking prefers-reduced-motion is now an accessibility expectation.',
          'Loading every banner image up front wastes data. IntersectionObserver or loading="lazy" loads images only when they will be seen.',
          'document.images["Name"] relies on the old name attribute. querySelector with an id is the current, explicit way to find an element.',
        ],
      ),
      exercises: [
        LessonExercise(
          id: 'l6_observers_ex1',
          type: AssessmentType.multipleChoice,
          conceptTag: 'choose_observer',
          learningObjective: 'Pick the right observer for a task.',
          instructions: 'You want product images to load only when they are about to scroll into view. What should you use?',
          options: [
            'IntersectionObserver on each image',
            'A scroll listener that calls getBoundingClientRect on every image',
            'MutationObserver on document.body',
            'setInterval checking window.scrollY every 50 ms',
          ],
          correctOptionIndex: 0,
          wrongOptionFeedback: {
            1: 'This works, but it measures layout on every scroll event, which is expensive on phones.',
            2: 'MutationObserver reports DOM changes, not visibility.',
            3: 'Polling wastes battery and still needs layout measurements.',
          },
          hints: [
            'Which observer is about visibility?',
            'Its name describes an element intersecting the viewport.',
          ],
          explanation: 'IntersectionObserver lets the browser compute visibility efficiently and calls you only when an image crosses the threshold.',
        ),
        LessonExercise(
          id: 'l6_observers_ex2',
          type: AssessmentType.codeCompletion,
          conceptTag: 'mutation_observer_setup',
          learningObjective: 'Create and return a configured MutationObserver.',
          instructions: 'Complete watchChildren(target, onCount). It must create a MutationObserver that calls onCount(target.children.length) whenever children are added or removed, start observing target, and return the observer.',
          starterCode: 'function watchChildren(target, onCount) {\n  // create, observe childList, return the observer\n}',
          behavioralTests: [
            BehavioralTestCase(
              description: 'returns an observer watching child changes',
              assertionScript: 'const t=document.createElement("div");const obs=watchChildren(t,()=>{});t.append(document.createElement("span"));const recs=obs.takeRecords();obs.disconnect();return obs instanceof MutationObserver&&recs.length===1&&recs[0].type==="childList";',
            ),
            BehavioralTestCase(
              description: 'ignores attribute-only changes',
              assertionScript: 'const t=document.createElement("div");const obs=watchChildren(t,()=>{});t.id="changed";const recs=obs.takeRecords();obs.disconnect();return recs.length===0;',
            ),
          ],
          hints: [
            'new MutationObserver(() => onCount(target.children.length)) creates the observer.',
            'Call observer.observe(target, { childList: true }) and then return observer.',
          ],
          referenceSolution: 'function watchChildren(target, onCount) {\n  const observer = new MutationObserver(() => {\n    onCount(target.children.length);\n  });\n  observer.observe(target, { childList: true });\n  return observer;\n}',
          explanation: 'The observer is configured for childList only, so attribute changes do not produce records. Returning it lets the caller disconnect later.',
        ),
      ],
    ),
  ],
);
