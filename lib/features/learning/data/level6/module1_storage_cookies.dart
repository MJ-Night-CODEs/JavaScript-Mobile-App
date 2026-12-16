import '../../domain/curriculum_models.dart';

/// Level 6, Module 1: browser storage, cookies and their trade-offs.
///
/// Book connection: Chapter 8 (cookies). The historical `escape`/`toGMTString`
/// cookie helpers are modernized, and the security model (HttpOnly, Secure,
/// SameSite, XSS exposure of storage) is added because the book predates it.
final CurriculumModule level6Module1 = CurriculumModule(
  id: 'l6_m1_storage_cookies',
  level: CurriculumLevel.level6BrowserApis,
  title: 'Module 1: Browser Storage & Cookies',
  description:
      'Remember small values between visits and choose the right place to keep them.',
  lessons: const [
    Lesson(
      id: 'l6_storage_cookies',
      contentVersion: 1,
      level: CurriculumLevel.level6BrowserApis,
      moduleId: 'l6_m1_storage_cookies',
      moduleTitle: 'Module 1: Browser Storage & Cookies',
      orderIndex: 27,
      title: 'Remember Data with Storage and Cookies',
      subtitle: 'localStorage, sessionStorage, cookies and who can read them',
      estimatedMinutes: 20,
      analogy:
          'Think of a hotel. localStorage is a locker you rent for your room key’s floor: it stays until you empty it. sessionStorage is the tray beside your bed: it is cleared when you check out of that room (close the tab). A cookie is a note pinned to your luggage: it travels with you to the front desk (the server) on every visit, so keep it small and never write secrets on the outside.',
      tokenDefinitions: {
        'localStorage':
            'Per-origin key/value storage that survives page reloads and browser restarts until cleared.',
        'sessionStorage':
            'Per-origin, per-tab key/value storage that is cleared when that tab’s session ends.',
        'setItem':
            'Storage method that saves a value under a key. The value is converted to a string.',
        'getItem':
            'Storage method that returns the saved string, or null when the key is missing.',
        'removeItem': 'Storage method that deletes one key.',
        'JSON':
            'Built-in object for turning values into JSON text (stringify) and back (parse).',
        'stringify':
            'JSON.stringify converts a value such as an object or array into a JSON string.',
        'parse':
            'JSON.parse converts JSON text back into a value; invalid text throws a SyntaxError.',
        'cookie':
            'document.cookie reads and writes cookies visible to JavaScript for the current page.',
        'encodeURIComponent':
            'Escapes characters such as spaces, ; and = so a value is safe inside a cookie or URL.',
        'decodeURIComponent': 'Reverses encodeURIComponent.',
        'SameSite':
            'Cookie attribute limiting when the cookie is sent on requests started by other sites.',
        'toUTCString':
            'Date method producing the HTTP date format used by the cookie expires attribute.',
      },
      keyTerms: {
        'Origin':
            'Scheme + host + port, such as https://shop.example:443. Storage is separated by origin.',
        'Web Storage':
            'The localStorage and sessionStorage APIs: synchronous string key/value stores.',
        'Cookie':
            'A small name=value pair the browser stores and attaches to matching HTTP requests.',
        'HttpOnly cookie':
            'A cookie set by the server that JavaScript cannot read, which limits damage from XSS.',
        'Serialization':
            'Turning structured data into text (JSON.stringify) so it can be stored.',
      },
      introduction:
          'Pages forget everything when they reload. Browsers give JavaScript a few places to remember small values: localStorage for long-lived preferences, sessionStorage for data tied to one tab, and cookies for values the server must receive. Each one has different lifetime, size, visibility and security rules, and choosing the wrong one is a common real-world bug.',
      problemSolved:
          'Storage lets a page remember a theme, a draft or a visit count without an account or server round trip. Cookies let a server recognize the same browser on its next request.',
      whyJsNeedsIt:
          'HTTP itself is stateless: each request stands alone. Storage and cookies are how a browser carries state between page loads, tabs and visits.',
      commonMisunderstandings: [
        'Web Storage stores strings only. setItem("count", 5) saves "5", and objects need JSON.stringify and JSON.parse.',
        'getItem returns null for a missing key, not undefined and not an empty string.',
        'localStorage is synchronous. Large reads and writes block the main thread, so keep it small; IndexedDB is the asynchronous option for larger data.',
        'Storage is per origin. http://127.0.0.1:8080 and http://127.0.0.1:9090 are different origins with different storage.',
        'Any script running on your page can read localStorage, including injected (XSS) scripts. Do not keep passwords or session tokens there.',
        'document.cookie only shows name=value pairs. It never shows expires, path, Secure or SameSite, and it cannot see HttpOnly cookies at all.',
        'Cookies are sent with every matching request, so large cookies slow down every page and image load.',
        'A cookie without expires or max-age is a session cookie. Modern browsers decide when the session ends; some restore it with the previous session.',
        'Storage can fail. Private modes, full disks or blocked storage throw errors such as QuotaExceededError, so wrap writes in try/catch.',
      ],
      mentalModel: MentalModelDiagram(
        title: 'Where does the value live and who can see it?',
        caption:
            'Pick storage by lifetime, size and who needs to read it.',
        asciiOrSteps:
            'value → choose store (local / session / cookie) → serialize to text → browser keeps it per origin → read back and parse (or server receives cookie)',
        connections:
            'Level 3 Module 4 parsed JSON from responses. Storage uses the same JSON round trip. Level 9 Module 4 returns to the security side: XSS and cookie flags.',
        steps: [
          'Decide the lifetime: this tab only (sessionStorage), across visits (localStorage), or needed by the server (cookie).',
          'Serialize structured data to a string with JSON.stringify before saving.',
          'The browser stores it separately for each origin; other sites cannot read it.',
          'Read it back with getItem and JSON.parse, and handle null or invalid text with a fallback.',
        ],
      ),
      demoCode: r'''localStorage.setItem('theme', 'dark');
sessionStorage.setItem('draft', 'Hello');
const prefs = { fontSize: 18, tips: true };
localStorage.setItem('prefs', JSON.stringify(prefs));
const saved = JSON.parse(localStorage.getItem('prefs'));
console.log(localStorage.getItem('theme'));
console.log(typeof localStorage.getItem('prefs'), saved.fontSize);
console.log(localStorage.getItem('missing'));
localStorage.setItem('count', 5);
console.log(typeof localStorage.getItem('count'));
localStorage.removeItem('theme');
console.log(localStorage.getItem('theme'));''',
      demoLineNotes: [
        CodeLineNote(
          lineLabel: 'Line 1',
          explanation: 'A string is saved under the key theme for this origin.',
        ),
        CodeLineNote(
          lineLabel: 'Line 2',
          explanation:
              'sessionStorage keeps a draft only for this tab’s session.',
        ),
        CodeLineNote(
          lineLabel: 'Line 3',
          explanation: 'An object holds structured preferences.',
        ),
        CodeLineNote(
          lineLabel: 'Line 4',
          explanation:
              'JSON.stringify turns the object into text before it is stored.',
        ),
        CodeLineNote(
          lineLabel: 'Line 5',
          explanation: 'JSON.parse rebuilds an object from the stored text.',
        ),
        CodeLineNote(
          lineLabel: 'Line 6',
          explanation: 'The saved theme string is read back: dark.',
        ),
        CodeLineNote(
          lineLabel: 'Line 7',
          explanation:
              'The raw stored value is a string; the parsed copy has the number 18.',
        ),
        CodeLineNote(
          lineLabel: 'Line 8',
          explanation: 'A missing key returns null.',
        ),
        CodeLineNote(
          lineLabel: 'Line 9',
          explanation: 'The number 5 is converted to the string "5" when saved.',
        ),
        CodeLineNote(
          lineLabel: 'Line 10',
          explanation: 'Reading it back proves the type is now string.',
        ),
        CodeLineNote(
          lineLabel: 'Line 11',
          explanation: 'removeItem deletes the theme key.',
        ),
        CodeLineNote(
          lineLabel: 'Line 12',
          explanation: 'The deleted key now reads as null.',
        ),
      ],
      demoExpectedOutput: 'dark\nstring 18\nnull\nstring\nnull',
      demoWhyItOccurs:
          'Web Storage converts every value to a string. Objects survive only when you serialize them with JSON.stringify and parse them on the way out. Missing and removed keys both read as null.',
      workedExamples: [
        WorkedExample(
          title: 'Read saved JSON safely',
          code: r'''function readJson(key, fallback) {
  const raw = localStorage.getItem(key);
  if (raw === null) return fallback;
  try {
    return JSON.parse(raw);
  } catch {
    return fallback;
  }
}
localStorage.setItem('broken', '{not json');
console.log(readJson('broken', { ok: false }).ok);
console.log(readJson('absent', []).length);
localStorage.setItem('list', JSON.stringify(['a', 'b']));
console.log(readJson('list', []).length);''',
          expectedOutput: 'false\n0\n2',
          explanation:
              'Stored text can be missing, edited by hand in DevTools, or written by an older version of your app. A reader that returns a fallback for null and for invalid JSON keeps the page working instead of crashing on startup.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'The helper takes a key and a value to use on failure.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'getItem returns the stored string or null.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'A missing key goes straight to the fallback.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'Parsing can throw, so it is guarded.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'Valid JSON becomes a real value.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: 'A SyntaxError from bad text is caught here.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation: 'Invalid text also falls back.',
            ),
            CodeLineNote(lineLabel: 'Line 8', explanation: 'The catch block ends.'),
            CodeLineNote(lineLabel: 'Line 9', explanation: 'The helper ends.'),
            CodeLineNote(
              lineLabel: 'Line 10',
              explanation: 'Simulates corrupted storage.',
            ),
            CodeLineNote(
              lineLabel: 'Line 11',
              explanation: 'The corrupted value produces the fallback, so ok is false.',
            ),
            CodeLineNote(
              lineLabel: 'Line 12',
              explanation: 'A missing key returns the empty-array fallback.',
            ),
            CodeLineNote(
              lineLabel: 'Line 13',
              explanation: 'A real array is saved as JSON text.',
            ),
            CodeLineNote(
              lineLabel: 'Line 14',
              explanation: 'It parses back into an array of length 2.',
            ),
          ],
        ),
        WorkedExample(
          title: 'Write and read a cookie the modern way',
          code: r'''function setCookie(name, value, days) {
  const expires = new Date(Date.now() + days * 864e5).toUTCString();
  document.cookie = `${encodeURIComponent(name)}=${encodeURIComponent(value)}; expires=${expires}; path=/; SameSite=Lax`;
}
function getCookie(name) {
  const prefix = encodeURIComponent(name) + '=';
  const entry = document.cookie.split('; ').find((part) => part.startsWith(prefix));
  return entry ? decodeURIComponent(entry.slice(prefix.length)) : null;
}
setCookie('visitor', 'Ana Lee', 30);
console.log(getCookie('visitor'));
console.log(getCookie('nobody'));
console.log(document.cookie.includes('expires'));''',
          expectedOutput: 'Ana Lee\nnull\nfalse',
          explanation:
              'Writing to document.cookie adds or replaces one cookie; it does not overwrite the others. Reading document.cookie returns only name=value pairs joined by "; ". Splitting on that separator and matching the whole name avoids the classic bug where looking for "name=" also matches "username=".',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'The writer takes a name, a value and a lifetime in days.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation:
                  '864e5 is the number of milliseconds in a day; toUTCString gives the HTTP date format.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation:
                  'Both parts are encoded so spaces, ; and = cannot break the cookie. SameSite=Lax limits cross-site sending.',
            ),
            CodeLineNote(lineLabel: 'Line 4', explanation: 'The writer ends.'),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'The reader looks up one cookie by name.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: 'The prefix includes = so the match covers the whole name.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation:
                  'document.cookie is split into separate pairs and the exact name is found.',
            ),
            CodeLineNote(
              lineLabel: 'Line 8',
              explanation: 'The value is decoded, or null is returned when absent.',
            ),
            CodeLineNote(lineLabel: 'Line 9', explanation: 'The reader ends.'),
            CodeLineNote(
              lineLabel: 'Line 10',
              explanation: 'A 30-day cookie is written.',
            ),
            CodeLineNote(
              lineLabel: 'Line 11',
              explanation: 'The decoded value includes its space: Ana Lee.',
            ),
            CodeLineNote(
              lineLabel: 'Line 12',
              explanation: 'An unknown cookie reads as null.',
            ),
            CodeLineNote(
              lineLabel: 'Line 13',
              explanation:
                  'Attributes such as expires are never visible when reading document.cookie.',
            ),
          ],
        ),
      ],
      prediction: PredictionPrompt(
        question: 'A visit counter is saved and then incremented. What prints?',
        code: r'''localStorage.setItem('visits', 1);
const visits = localStorage.getItem('visits') + 1;
console.log(visits);''',
        options: ['2', '11', 'NaN', 'TypeError'],
        correctIndex: 1,
        whyItOccurs:
            'setItem stored the string "1". Adding 1 to a string concatenates, so the result is "11". Convert with Number(...) before doing arithmetic.',
        wrongOptionFeedback: {
          0: 'That would be true if storage kept numbers, but it converts every value to a string.',
          2: 'NaN comes from failed numeric conversion. Here + sees a string and concatenates instead.',
          3: 'Adding a number to a string is allowed in JavaScript; no error is thrown.',
        },
      ),
      experiment: ExperimentPrompt(
        instructions:
            'A welcome-back panel built the modern way: no prompt() or alert(), just an in-page form. Save your name and theme in localStorage, a draft note in sessionStorage, and a "last visit" cookie. The live inspector table shows each store as it changes. Tap Run again to reload the page and see what survives.',
        starterHtml: r'''<section aria-labelledby="hello">
  <h1 id="hello">Welcome!</h1>
  <p id="visits" role="status"></p>
  <label>Your name <input id="name" autocomplete="off"></label>
  <label>Theme
    <select id="theme"><option value="light">Light</option><option value="dark">Dark</option></select>
  </label>
  <button id="save" type="button">Save to localStorage</button>
  <label>Draft note (this tab only) <input id="draft"></label>
  <button id="forget" type="button">Forget everything</button>
</section>
<h2>Storage inspector</h2>
<table><thead><tr><th>Store</th><th>Key</th><th>Value</th></tr></thead><tbody id="rows"></tbody></table>''',
        starterCss: r'''body { font: 16px sans-serif; padding: 12px; }
body.dark { background: #111827; color: #f9fafb; }
label { display: block; margin: 8px 0; }
input, select, button { min-height: 44px; font: inherit; }
button { margin: 4px 4px 4px 0; }
table { border-collapse: collapse; width: 100%; font-size: 14px; }
td, th { border: 1px solid #9ca3af; padding: 4px; text-align: left; word-break: break-all; }''',
        starterJs: r'''const $ = (selector) => document.querySelector(selector);

function safeSet(store, key, value) {
  try {
    store.setItem(key, value);
  } catch (error) {
    $('#visits').textContent = `Could not save (${error.name}).`;
  }
}

function readCookie(name) {
  const prefix = encodeURIComponent(name) + '=';
  const entry = document.cookie.split('; ').find((part) => part.startsWith(prefix));
  return entry ? decodeURIComponent(entry.slice(prefix.length)) : null;
}

function render() {
  const rows = $('#rows');
  rows.replaceChildren();
  const add = (store, key, value) => {
    const tr = document.createElement('tr');
    for (const text of [store, key, value]) {
      const td = document.createElement('td');
      td.textContent = text; // literal text, never parsed as HTML
      tr.append(td);
    }
    rows.append(tr);
  };
  for (let i = 0; i < localStorage.length; i++) {
    const key = localStorage.key(i);
    add('local', key, localStorage.getItem(key));
  }
  for (let i = 0; i < sessionStorage.length; i++) {
    const key = sessionStorage.key(i);
    add('session', key, sessionStorage.getItem(key));
  }
  for (const pair of document.cookie ? document.cookie.split('; ') : []) {
    const [key, ...rest] = pair.split('=');
    add('cookie', decodeURIComponent(key), decodeURIComponent(rest.join('=')));
  }
  if (!rows.children.length) add('-', '(empty)', '');
}

const visits = Number(localStorage.getItem('visits') ?? 0) + 1;
safeSet(localStorage, 'visits', String(visits));
const name = localStorage.getItem('name');
const lastVisit = readCookie('lastVisit');
$('#hello').textContent = name ? `Welcome back, ${name}!` : 'Welcome!';
$('#visits').textContent = `Visit #${visits}` + (lastVisit ? ` • last visit cookie: ${lastVisit}` : '');
$('#name').value = name ?? '';
$('#theme').value = localStorage.getItem('theme') ?? 'light';
$('#draft').value = sessionStorage.getItem('draft') ?? '';
document.body.classList.toggle('dark', $('#theme').value === 'dark');
document.cookie = `lastVisit=${encodeURIComponent(new Date().toISOString().slice(11, 19))}; max-age=86400; path=/; SameSite=Lax`;

$('#save').addEventListener('click', () => {
  safeSet(localStorage, 'name', $('#name').value.trim());
  safeSet(localStorage, 'theme', $('#theme').value);
  document.body.classList.toggle('dark', $('#theme').value === 'dark');
  $('#hello').textContent = `Saved. Run again to be welcomed back, ${$('#name').value.trim() || 'friend'}.`;
  render();
});
$('#draft').addEventListener('input', (event) => {
  safeSet(sessionStorage, 'draft', event.target.value);
  render();
});
$('#forget').addEventListener('click', () => {
  localStorage.clear();
  sessionStorage.clear();
  document.cookie = 'lastVisit=; max-age=0; path=/';
  $('#hello').textContent = 'Everything forgotten.';
  render();
});
render();
console.log('visits saved as', typeof localStorage.getItem('visits'));''',
        thingsToTry: [
          'Save your name with the Dark theme, then tap Run again. The page reloads, counts the visit and greets you from localStorage.',
          'Type a draft note, then run again. In a real browser the draft survives a reload but not closing the tab; compare it with the name.',
          'Type <b>Ana</b> as your name. The inspector shows the angle brackets literally because it uses textContent, not innerHTML.',
          'Tap Forget everything and watch all three stores empty. In this lab the sandbox origin changes when the app restarts, so its storage starts empty each launch: storage always belongs to one origin.',
        ],
      ),
      explanationSummary:
          'localStorage keeps strings per origin until they are removed; sessionStorage does the same for one tab session; cookies are small strings the browser also sends to the server. Serialize structured data with JSON and always plan for missing or invalid values.',
      underlyingRule:
          'Web Storage is a synchronous, per-origin map from string keys to string values. getItem returns null for missing keys. document.cookie is an accessor: assigning sets one cookie with optional attributes, while reading returns only the visible name=value pairs. HttpOnly cookies are invisible to JavaScript by design.',
      howToApplyElsewhere:
          'Use localStorage for small, non-secret preferences such as a theme. Use sessionStorage for per-tab drafts and wizard steps. Let the server set authentication cookies with HttpOnly, Secure and SameSite. Reach for IndexedDB when data is large or structured.',
      legacyComparison: LegacyComparison(
        bookChapter: 'Chapter 8, Working with Cookies',
        legacyCode: r'''// Book-era style (paraphrased)
function saveName(value, when) {
  document.cookie = "name=" + escape(value) +
    "; expires=" + when.toGMTString();
}
function loadName() {
  var start = document.cookie.indexOf("name=");
  if (start == -1) return null;
  var end = document.cookie.indexOf(";", start);
  if (end == -1) end = document.cookie.length;
  return unescape(document.cookie.substring(start + 5, end));
}
var who = loadName() || prompt("Your name?");
alert("Welcome back " + who);''',
        modernCode: r'''// Today
const KEY = 'name';
function saveName(value) {
  localStorage.setItem(KEY, value); // the server never needs it
}
function loadName() {
  return localStorage.getItem(KEY); // null when missing
}
const who = loadName();
status.textContent = who ? `Welcome back, ${who}` : 'Welcome!';
// Server-side login cookie, set in an HTTP response header:
// Set-Cookie: session=…; HttpOnly; Secure; SameSite=Lax; Path=/''',
        whatChanged: [
          'escape/unescape are deprecated and mishandle many non-English characters. encodeURIComponent/decodeURIComponent replaced them.',
          'indexOf("name=") also matches "username=". Splitting on "; " and comparing whole names fixes this real, long-lived bug.',
          'toGMTString is a legacy alias. Use toUTCString or the simpler max-age attribute (seconds).',
          'A value only the page needs, such as a display name, belongs in localStorage. Cookies are sent with every request, which wastes bandwidth.',
          'prompt() and alert() block the whole page and are hard to use with assistive technology. An in-page form and a role="status" message are the modern pattern.',
          'The old "20 cookies per domain" limit is outdated. Today the guidance is about 4 KB per cookie, and Secure, HttpOnly and SameSite flags protect against theft and cross-site requests.',
        ],
      ),
      exercises: [
        LessonExercise(
          id: 'l6_storage_ex1',
          type: AssessmentType.multipleChoice,
          conceptTag: 'storage_security_choice',
          learningObjective:
              'Choose a storage location by its security properties.',
          instructions:
              'Your app receives a login session token. Where should it be kept so injected page scripts cannot read it?',
          options: [
            'In an HttpOnly, Secure, SameSite cookie set by the server',
            'In localStorage under the key token',
            'In a cookie created with document.cookie',
            'In sessionStorage, because it is cleared when the tab closes',
          ],
          correctOptionIndex: 0,
          wrongOptionFeedback: {
            1: 'Any script on the page, including an injected one, can call localStorage.getItem.',
            2: 'Cookies created by JavaScript cannot be HttpOnly, so scripts can read them back.',
            3: 'A shorter lifetime does not stop scripts on the same page from reading sessionStorage.',
          },
          hints: [
            'Ask which option is invisible to JavaScript on the page.',
            'Only the server can set the attribute that hides a cookie from document.cookie.',
          ],
          explanation:
              'An HttpOnly cookie is still sent to the server but cannot be read by page scripts. Secure keeps it on HTTPS and SameSite limits cross-site sending.',
        ),
        LessonExercise(
          id: 'l6_storage_ex2',
          type: AssessmentType.codeCompletion,
          conceptTag: 'storage_json_round_trip',
          learningObjective:
              'Save and load an array with JSON and a safe fallback.',
          instructions:
              'Complete saveList(key, items) and loadList(key). loadList must return the saved array, or an empty array when the key is missing or holds invalid JSON.',
          starterCode:
              'function saveList(key, items) {\n  // store items as JSON text\n}\n\nfunction loadList(key) {\n  // return the array, or [] when missing or invalid\n}',
          behavioralTests: [
            BehavioralTestCase(
              description: 'round-trips an array',
              assertionScript:
                  'localStorage.removeItem("t_list");saveList("t_list",["a","b"]);const back=loadList("t_list");return Array.isArray(back)&&back.join()==="a,b"&&typeof localStorage.getItem("t_list")==="string";',
            ),
            BehavioralTestCase(
              description: 'falls back to [] for missing or invalid data',
              assertionScript:
                  'localStorage.setItem("t_bad","{oops");localStorage.removeItem("t_none");const a=loadList("t_bad"),b=loadList("t_none");return Array.isArray(a)&&a.length===0&&Array.isArray(b)&&b.length===0;',
            ),
          ],
          hints: [
            'JSON.stringify(items) turns the array into a string for setItem.',
            'In loadList, return [] when getItem gives null, and wrap JSON.parse in try/catch.',
          ],
          referenceSolution:
              'function saveList(key, items) {\n  localStorage.setItem(key, JSON.stringify(items));\n}\n\nfunction loadList(key) {\n  const raw = localStorage.getItem(key);\n  if (raw === null) return [];\n  try {\n    const value = JSON.parse(raw);\n    return Array.isArray(value) ? value : [];\n  } catch {\n    return [];\n  }\n}',
          explanation:
              'Storage holds text, so the array is serialized on save and parsed on load. Missing and corrupted values fall back to an empty array.',
        ),
        LessonExercise(
          id: 'l6_storage_ex3',
          type: AssessmentType.findTheError,
          conceptTag: 'cookie_prefix_bug',
          learningObjective:
              'Spot the substring-matching bug in old cookie readers.',
          instructions:
              'document.cookie is "username=Ana; name=Bo". This older reader is called as getCookie("name"). What does it return?',
          codeSnippet: r'''function getCookie(name) {
  const start = document.cookie.indexOf(name + '=');
  if (start === -1) return null;
  let end = document.cookie.indexOf(';', start);
  if (end === -1) end = document.cookie.length;
  return document.cookie.substring(start + name.length + 1, end);
}''',
          options: ['"Bo"', '"Ana"', 'null', '"username=Ana"'],
          correctOptionIndex: 1,
          wrongOptionFeedback: {
            0: 'indexOf finds the first occurrence of "name=", which is inside "username=".',
            2: '"name=" does occur in the string, so start is not -1.',
            3: 'The substring starts after "name=", so only the value part is returned.',
          },
          hints: [
            'Where is the first place the text name= appears?',
            'Look inside the word username.',
          ],
          explanation:
              'The search text "name=" first appears inside "username=", so the reader returns Ana. Split the cookie string on "; " and compare whole names instead.',
        ),
      ],
    ),
  ],
);
