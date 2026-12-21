import '../../domain/curriculum_models.dart';

/// Level 9, Module 3: performance and memory.
///
/// Book connection: Chapter 4 (image effects on every mouse event) and
/// Chapter 16 (tips and tricks). Modernized with measuring first,
/// debouncing, throttling, bounded caches and removing listeners.
final CurriculumModule level9Module3 = CurriculumModule(
  id: 'l9_m3_performance_memory',
  level: CurriculumLevel.level9Advanced,
  title: 'Module 3: Performance & Memory',
  description:
      'Do less work, less often, and let go of what you no longer need.',
  lessons: const [
    Lesson(
      id: 'l9_performance_memory',
      contentVersion: 1,
      level: CurriculumLevel.level9Advanced,
      moduleId: 'l9_m3_performance_memory',
      moduleTitle: 'Module 3: Performance & Memory',
      orderIndex: 33,
      title: 'Do Less Work, Hold Less Memory',
      subtitle: 'Measure first; debounce, throttle, cache with a limit, and remove listeners',
      estimatedMinutes: 24,
      prerequisiteLessonIds: ['l3_timers_callbacks', 'l5_event_basics'],
      analogy: 'A waiter who runs to the kitchen after every word a customer says is busy but slow. Debouncing is waiting until the customer has finished ordering. Throttling is checking on a table at most once every few minutes, however often they wave. A memory leak is a cloakroom that never gives coats back: each coat is small, but one day there is no room left.',
      tokenDefinitions: {
        'debounce': 'Waits until calls stop for a set time, then runs once with the last arguments.',
        'throttle':
            'Runs at most once per time window, however often it is called.',
        'setTimeout':
            'Schedules a function to run after a delay and returns a timer id.',
        'clearTimeout':
            'Cancels a timer created with setTimeout, using its id.',
        'Date.now': 'Returns the current time in milliseconds.',
        'performance.now': 'High-resolution time in milliseconds, made for measuring how long code takes.',
        'Map': 'A key-value collection that remembers insertion order; useful as a cache.',
        'WeakMap': 'A map whose object keys do not keep those objects alive once nothing else uses them.',
        'delete': 'Map method that removes one entry.',
        'size': 'Map property giving the number of entries.',
        'addEventListener':
            'Registers a function to run on an event. It stays until removed.',
        'removeEventListener':
            'Removes a listener; it must be passed the very same function.',
        'EventTarget': 'Built-in object that can receive listeners and dispatch events, like page elements.',
        'dispatchEvent': 'Sends an event to a target so its listeners run.',
        'requestAnimationFrame': 'Runs a function just before the next screen paint; the right place for visual updates.',
      },
      keyTerms: {
        'Debounce': 'Run once after activity stops, such as searching when typing pauses.',
        'Throttle':
            'Run at most once per time window, such as updating on scroll.',
        'Memory leak': 'Memory that stays in use because something still refers to data the app no longer needs.',
        'Cache': 'Saved results reused instead of recalculating; it needs a limit or it grows forever.',
        'Profiling': 'Measuring where time and memory go before deciding what to change.',
      },
      introduction: 'Fast pages are mostly pages that avoid needless work. Typing, scrolling and resizing fire dozens of events per second; reacting to every one wastes time and battery. Memory works the same way: anything still referenced, such as a listener nobody removed or a cache with no limit, is kept forever. This lesson shows how to measure, how to do less work less often, and how to let go.',
      problemSolved: 'Search boxes that send a request for every key, scroll handlers that make the page stutter, and apps that get slower the longer they stay open. Each has a small, standard fix.',
      whyJsNeedsIt: 'JavaScript in the page shares one main thread with input and drawing, as Level 3 showed. Every millisecond spent in a handler is a millisecond the page cannot respond, and phones are several times slower than laptops.',
      commonMisunderstandings: [
        'Guessing what is slow is usually wrong. Measure with performance.now or the browser’s performance tools first.',
        'Debounce and throttle are different: debounce waits for a pause, throttle runs regularly during activity.',
        'removeEventListener needs the very same function. Passing a new arrow function with the same code removes nothing.',
        'Removing an element from the page does not free it if an array, a Map or a listener still refers to it.',
        'A cache without a limit is a memory leak with a nicer name.',
        'JavaScript frees memory automatically, but only for values nothing refers to any more.',
        'Faster code is rarely about clever tricks; it is about running less code, less often.',
      ],
      mentalModel: MentalModelDiagram(
        title: 'Less often, less work, let go',
        caption: 'Measure, then cut how often work runs, how much it does, and what it keeps.',
        asciiOrSteps: 'measure → too often? debounce / throttle → too much? cache with a limit → kept too long? remove listeners, clear references',
        connections: 'Level 3 Module 2 introduced timers, which debounce is built from. Level 5 Module 1 added listeners, which must be removed to be freed. Level 6 Module 3 used observers instead of scroll handlers, another way to run less often.',
        steps: [
          'Measure where the time goes before changing anything.',
          'Run work less often: debounce for pauses, throttle for steady activity.',
          'Do less work per run: cache results, and give the cache a limit.',
          'Let go: remove listeners and references when a part of the page is closed.',
        ],
      ),
      demoCode: r'''function debounce(fn, wait) {
  let timer;
  return (...args) => {
    clearTimeout(timer);
    timer = setTimeout(() => fn(...args), wait);
  };
}
const search = debounce((text) => console.log('search for', text), 50);
search('j');
search('ja');
search('jav');
setTimeout(() => search('java'), 100);
console.log('keys pressed so far: 3');
console.log('searches so far: 0');''',
      demoLineNotes: [
        CodeLineNote(
          lineLabel: 'Line 1',
          explanation: 'debounce wraps a function and a waiting time.',
        ),
        CodeLineNote(
          lineLabel: 'Line 2',
          explanation:
              'The pending timer is remembered between calls (a closure).',
        ),
        CodeLineNote(
          lineLabel: 'Line 3',
          explanation:
              'The returned function is what the page calls on every key.',
        ),
        CodeLineNote(
          lineLabel: 'Line 4',
          explanation: 'Each call cancels the previous pending run.',
        ),
        CodeLineNote(
          lineLabel: 'Line 5',
          explanation: 'And schedules a new one after the wait.',
        ),
        CodeLineNote(
          lineLabel: 'Line 6',
          explanation: 'The returned function ends.',
        ),
        CodeLineNote(lineLabel: 'Line 7', explanation: 'debounce ends.'),
        CodeLineNote(
          lineLabel: 'Line 8',
          explanation: 'A search that runs only after typing pauses for 50 ms.',
        ),
        CodeLineNote(lineLabel: 'Line 9', explanation: 'First key.'),
        CodeLineNote(
          lineLabel: 'Line 10',
          explanation: 'Second key cancels the first.',
        ),
        CodeLineNote(
          lineLabel: 'Line 11',
          explanation: 'Third key cancels the second.',
        ),
        CodeLineNote(
          lineLabel: 'Line 12',
          explanation: 'A fourth key after a pause.',
        ),
        CodeLineNote(
          lineLabel: 'Line 13',
          explanation: 'Runs immediately: the timers have not fired yet.',
        ),
        CodeLineNote(
          lineLabel: 'Line 14',
          explanation: 'No search has run yet.',
        ),
      ],
      demoExpectedOutput: 'keys pressed so far: 3\nsearches so far: 0\nsearch for jav\nsearch for java',
      demoWhyItOccurs: 'Three quick calls each cancel the one before, so only the last of the burst (“jav”) runs, 50 ms after typing paused. The later call is its own burst and runs once too. Four key presses cost two searches instead of four.',
      workedExamples: [
        WorkedExample(
          title: 'Throttle a scroll handler, tested with a fake clock',
          code: r'''function throttle(fn, wait, now = Date.now) {
  let last = -Infinity;
  return (...args) => {
    const time = now();
    if (time - last >= wait) { last = time; fn(...args); }
  };
}
let fakeTime = 0;
const onScroll = throttle((y) => console.log('update at', y), 100, () => fakeTime);
for (const y of [0, 30, 90, 120, 200, 260]) { fakeTime = y; onScroll(y); }''',
          expectedOutput: 'update at 0\nupdate at 120\nupdate at 260',
          explanation: 'Six scroll events produce three updates, at least 100 ms apart. Passing the clock in as now means the test controls time exactly, instead of waiting for real milliseconds; this is how timing code is tested.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation:
                  'The clock is a parameter, defaulting to the real one.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'The last time fn ran; -Infinity lets the first call through.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'The function the page calls on every scroll.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'Reads the clock once.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation:
                  'Runs only if enough time has passed, and records when.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: 'The returned function ends.',
            ),
            CodeLineNote(lineLabel: 'Line 7', explanation: 'throttle ends.'),
            CodeLineNote(
              lineLabel: 'Line 8',
              explanation: 'A fake time the test sets by hand.',
            ),
            CodeLineNote(
              lineLabel: 'Line 9',
              explanation: 'A throttled handler using the fake clock.',
            ),
            CodeLineNote(
              lineLabel: 'Line 10',
              explanation:
                  'Six events at chosen times; only three get through.',
            ),
          ],
        ),
        WorkedExample(
          title: 'A cache that remembers, with a limit',
          code: r'''function memoize(fn, limit = 2) {
  const cache = new Map();
  return (key) => {
    if (cache.has(key)) return cache.get(key);
    const value = fn(key);
    cache.set(key, value);
    if (cache.size > limit) cache.delete(cache.keys().next().value);
    return value;
  };
}
let calls = 0;
const square = memoize((n) => { calls++; return n * n; });
[2, 2, 3, 4, 2].forEach((n) => square(n));
console.log('calls', calls);''',
          expectedOutput: 'calls 4',
          explanation: 'The second 2 is answered from the cache. When 4 arrives the cache is full, so the oldest entry (2) is dropped, and the last 2 is calculated again. Five requests cost four calculations, and the cache never holds more than two results.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation:
                  'Wraps a slow function with a cache of limited size.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'A Map remembers the order entries were added.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'The cached version of the function.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'A saved answer is returned at once.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'Otherwise the real work is done.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: 'And the answer is saved.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation: 'Over the limit: the oldest entry is removed.',
            ),
            CodeLineNote(
              lineLabel: 'Line 8',
              explanation: 'The answer is returned.',
            ),
            CodeLineNote(
              lineLabel: 'Line 9',
              explanation: 'The cached function ends.',
            ),
            CodeLineNote(lineLabel: 'Line 10', explanation: 'memoize ends.'),
            CodeLineNote(
              lineLabel: 'Line 11',
              explanation: 'Counts how often the real work runs.',
            ),
            CodeLineNote(
              lineLabel: 'Line 12',
              explanation: 'A cached squaring function.',
            ),
            CodeLineNote(
              lineLabel: 'Line 13',
              explanation: 'Five requests, one repeated straight away.',
            ),
            CodeLineNote(
              lineLabel: 'Line 14',
              explanation: 'Prints how many were really calculated.',
            ),
          ],
        ),
      ],
      prediction: PredictionPrompt(
        question: 'Three quick calls to a debounced handler. What prints?',
        code: r'''let runs = 0;
let timer;
function onType() {
  clearTimeout(timer);
  timer = setTimeout(() => { runs++; console.log('runs', runs); }, 20);
}
onType(); onType(); onType();''',
        options: [
          'runs 1',
          'runs 1 then runs 2 then runs 3',
          'runs 3',
          '(nothing)',
        ],
        correctIndex: 0,
        whyItOccurs: 'Each call cancels the timer set by the one before, so only the last timer survives. It fires once, 20 ms after the last call, and runs becomes 1.',
        wrongOptionFeedback: {
          1: 'clearTimeout cancels the earlier timers, so they never run.',
          2: 'runs only goes up inside the timer, and only one timer fires.',
          3: 'The last timer is never cancelled, so it does run.',
        },
      ),
      experiment: ExperimentPrompt(
        instructions: 'Three meters on one page. Type in the search box to compare raw input events with debounced searches. Scroll the list to compare scroll events with throttled updates. Then open and close the panel a few times, with and without cleanup, and watch the number of listeners still attached.',
        starterHtml: r'''<h1>Less work, less often</h1>
<label>Search <input id="q" autocomplete="off"></label>
<p id="typing" role="status">Key events: 0 · Searches: 0</p>
<div id="list" tabindex="0" aria-label="Scrollable list"></div>
<p id="scrolling">Scroll events: 0 · Updates: 0</p>
<button id="leaky" type="button">Open panel (no cleanup)</button>
<button id="clean" type="button">Open panel (with cleanup)</button>
<p id="listeners">Listeners still attached: 0</p>''',
        starterCss: r'''body { font: 16px sans-serif; padding: 12px; }
input { font: inherit; }
button { min-height: 44px; margin: 4px 4px 4px 0; font: inherit; }
#list { height: 140px; overflow-y: scroll; border: 1px solid #9ca3af; }
#list div { padding: 10px; border-bottom: 1px solid #e5e7eb; }''',
        starterJs: r'''const $ = (selector) => document.querySelector(selector);

function debounce(fn, wait) {
  let timer;
  return (...args) => {
    clearTimeout(timer);
    timer = setTimeout(() => fn(...args), wait);
  };
}
function throttle(fn, wait) {
  let last = -Infinity;
  return (...args) => {
    const now = performance.now();
    if (now - last >= wait) { last = now; fn(...args); }
  };
}

// 1. Debounce: search only when typing pauses.
let keys = 0;
let searches = 0;
const showTyping = () => { $('#typing').textContent = `Key events: ${keys} · Searches: ${searches}`; };
const runSearch = debounce((text) => {
  searches++;
  console.log('search for', text);
  showTyping();
}, 300);
$('#q').addEventListener('input', (event) => {
  keys++;
  showTyping();
  runSearch(event.target.value);
});

// 2. Throttle: update at most every 200 ms while scrolling.
for (let i = 1; i <= 60; i++) {
  const row = document.createElement('div');
  row.textContent = `Book ${i}`;
  $('#list').append(row);
}
let scrolls = 0;
let updates = 0;
const showScroll = () => { $('#scrolling').textContent = `Scroll events: ${scrolls} · Updates: ${updates}`; };
const update = throttle(() => { updates++; showScroll(); }, 200);
$('#list').addEventListener('scroll', () => { scrolls++; showScroll(); update(); }, { passive: true });

// 3. Listeners that are never removed keep piling up.
let attached = 0;
const showListeners = () => { $('#listeners').textContent = `Listeners still attached: ${attached}`; };
function openPanel(cleanUp) {
  const controller = new AbortController();
  window.addEventListener('resize', () => console.log('panel resized'), { signal: controller.signal });
  attached++;
  // ... the panel is shown, then closed:
  if (cleanUp) {
    controller.abort(); // removes the listener
    attached--;
  }
  showListeners();
}
$('#leaky').addEventListener('click', () => openPanel(false));
$('#clean').addEventListener('click', () => openPanel(true));''',
        thingsToTry: [
          'Type a word quickly. Key events climb with every letter, but Searches goes up once after you pause.',
          'Change 300 to 1000 in the debounce call, and feel how a long wait makes the page seem slow. What is a good balance?',
          'Scroll the list. Compare Scroll events with Updates: throttling keeps updates steady, at most five a second.',
          'Tap “Open panel (no cleanup)” five times, then the cleanup button. Only the first kind leaves listeners behind; each one keeps its function and everything it refers to in memory.',
        ],
      ),
      explanationSummary: 'Measure before optimising. Debounce work that should run after a pause, throttle work that should run steadily, cache results with a size limit, and remove listeners and references when a part of the page goes away.',
      underlyingRule: 'Event handlers run on the main thread, so their cost is paid in delayed input and drawing; timers let you merge or space out bursts of events. The garbage collector frees only values that nothing can reach. Listeners, timers, Maps, arrays and closures all keep their contents reachable until they are removed or cleared.',
      howToApplyElsewhere: 'Wrap input, scroll and resize handlers in debounce or throttle, and use requestAnimationFrame for visual updates. When you build a component that adds listeners or timers, give it a cleanup step, for example one AbortController whose abort() removes them all. Use the browser’s Performance and Memory tools to confirm a change helped.',
      legacyComparison: LegacyComparison(
        bookChapter:
            'Chapter 4, Image Effects (and Chapter 16, Tips and Tricks)',
        legacyCode: r'''// Book-era style (paraphrased)
window.onscroll = function () {
  // heavy work on every single scroll event
  for (var i = 0; i < document.images.length; i++) {
    document.images[i].style.top = document.body.scrollTop + "px";
  }
};
var history = [];
function remember(el) { history.push(el); } // never cleared''',
        modernCode: r'''// Today
let ticking = false;
window.addEventListener('scroll', () => {
  if (ticking) return;
  ticking = true;
  requestAnimationFrame(() => { moveBadges(scrollY); ticking = false; });
}, { passive: true });

const controller = new AbortController();
button.addEventListener('click', onClick, { signal: controller.signal });
// when the panel closes:
controller.abort();''',
        whatChanged: [
          'Work on every scroll event made pages stutter. requestAnimationFrame or throttling limits updates to what the screen can show.',
          'Passive listeners tell the browser the handler will not block scrolling, so scrolling stays smooth.',
          'Pages now stay open for hours as apps, so small leaks that did not matter on a short visit add up.',
          'AbortController can remove a whole group of listeners with one call, which makes cleanup easy to get right.',
          'Browser performance and memory tools show where time and memory go, instead of guessing.',
        ],
      ),
      exercises: [
        LessonExercise(
          id: 'l9_perf_ex1',
          type: AssessmentType.multipleChoice,
          conceptTag: 'debounce_vs_throttle',
          learningObjective: 'Choose between debounce and throttle.',
          instructions: 'A search box should ask the server for results once the user stops typing. Which fits best?',
          options: [
            'Debounce the input handler, for example by 300 ms',
            'Throttle the input handler to once per second',
            'Send a request on every input event',
            'Use setInterval to send the box’s value every second',
          ],
          correctOptionIndex: 0,
          wrongOptionFeedback: {
            1: 'Throttling would still send requests in the middle of a word.',
            2: 'That sends one request per key, most of them useless.',
            3: 'That keeps sending requests even when nothing has changed.',
          },
          hints: [
            'Which one waits for a pause?',
            'Throttle is for steady updates during activity, such as scrolling.',
          ],
          explanation: 'Debounce waits until typing pauses and then runs once with the latest text, which is exactly “when the user stops typing”.',
        ),
        LessonExercise(
          id: 'l9_perf_ex2',
          type: AssessmentType.codeCompletion,
          conceptTag: 'throttle_with_clock',
          learningObjective:
              'Write a throttle that can be tested without waiting.',
          instructions: 'Complete throttle(fn, wait, now). It returns a function that calls fn with its arguments only if at least wait milliseconds have passed since fn last ran, reading the time from now(). The first call always runs.',
          starterCode: 'function throttle(fn, wait, now) {\n  // return a function that calls fn at most once per wait ms\n}',
          behavioralTests: [
            BehavioralTestCase(
              description: 'runs at most once per window',
              assertionScript: 'let t = 0; const seen = []; const f = throttle((x) => seen.push(x), 100, () => t); for (const time of [0, 50, 99, 100, 150, 199]) { t = time; f(time); } return seen.join(",") === "0,100";',
            ),
            BehavioralTestCase(
              description: 'passes the arguments through',
              assertionScript: 'let got; const f = throttle((a, b) => { got = a + b; }, 10, () => 0); f(2, 3); return got === 5;',
            ),
          ],
          hints: [
            'Keep the time of the last run in a variable outside the returned function, starting at -Infinity.',
            'Inside, read now() once and compare with the last run time.',
          ],
          referenceSolution: 'function throttle(fn, wait, now) {\n  let last = -Infinity;\n  return (...args) => {\n    const time = now();\n    if (time - last >= wait) {\n      last = time;\n      fn(...args);\n    }\n  };\n}',
          explanation: 'The closure remembers when fn last ran. Taking the clock as a parameter lets the test move time instantly, so timing code is tested without real waiting.',
        ),
        LessonExercise(
          id: 'l9_perf_ex3',
          type: AssessmentType.debugging,
          conceptTag: 'remove_listener',
          learningObjective: 'Remove a listener so it does not run, and stay in memory, forever.',
          instructions: 'listenOnce(target, type, handler) should call handler for the first event only, then remove itself. Right now it keeps running on every event. Fix it.',
          starterCode: 'function listenOnce(target, type, handler) {\n  target.addEventListener(type, handler);\n}',
          behavioralTests: [
            BehavioralTestCase(
              description: 'runs only for the first event',
              assertionScript: 'const t = new EventTarget(); let n = 0; listenOnce(t, "ping", () => n++); t.dispatchEvent(new Event("ping")); t.dispatchEvent(new Event("ping")); return n === 1;',
            ),
            BehavioralTestCase(
              description: 'the handler receives the event',
              assertionScript: 'const t = new EventTarget(); let got; listenOnce(t, "ping", (e) => { got = e.type; }); t.dispatchEvent(new Event("ping")); return got === "ping";',
            ),
          ],
          hints: [
            'Wrap handler in your own function that removes itself and then calls handler.',
            'removeEventListener needs the same function that was added, so keep it in a variable.',
          ],
          referenceSolution: 'function listenOnce(target, type, handler) {\n  function wrapper(event) {\n    target.removeEventListener(type, wrapper);\n    handler(event);\n  }\n  target.addEventListener(type, wrapper);\n}',
          explanation: 'The wrapper removes itself using the same function reference, so the listener, and anything its function refers to, can be freed. The option { once: true } does the same thing built in.',
        ),
      ],
    ),
  ],
);
