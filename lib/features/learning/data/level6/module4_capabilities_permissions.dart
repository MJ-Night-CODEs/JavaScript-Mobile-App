import '../../domain/curriculum_models.dart';

/// Level 6, Module 4: dialogs, feature detection, permissions and workers.
///
/// Book connection: Chapter 3 (alert/prompt/confirm feedback, including the
/// prompt-then-alert figure on PDF page 52), Chapter 6 (navigator) and
/// Chapter 16 (browser detection). Modernized with the `<dialog>` element,
/// feature detection, permission-aware APIs and Web Workers.
final CurriculumModule level6Module4 = CurriculumModule(
  id: 'l6_m4_capabilities_permissions',
  level: CurriculumLevel.level6BrowserApis,
  title: 'Module 4: Dialogs, Permissions & Capabilities',
  description: 'Ask users nicely, detect features honestly and keep heavy work off the main thread.',
  lessons: const [
    Lesson(
      id: 'l6_capabilities_permissions',
      contentVersion: 1,
      level: CurriculumLevel.level6BrowserApis,
      moduleId: 'l6_m4_capabilities_permissions',
      moduleTitle: 'Module 4: Dialogs, Permissions & Capabilities',
      orderIndex: 30,
      title: 'Dialogs, Feature Detection, Permissions and Workers',
      subtitle: 'Replace alert/prompt, detect capabilities, handle "denied", use a Web Worker',
      estimatedMinutes: 24,
      analogy: 'alert() is a shop assistant who locks the door until you answer. A <dialog> is the same assistant standing beside you while the shop stays open. Feature detection is checking whether a door has a handle before pulling it, instead of guessing from the building’s brand name. A Web Worker is a second worker in the back room doing the heavy lifting so the person at the counter keeps serving customers.',
      tokenDefinitions: {
        'dialog': 'HTML element for an in-page dialog. showModal() makes it modal with a backdrop and focus handling.',
        'showModal': 'Opens a <dialog> as a modal: the rest of the page becomes inert until it closes.',
        'close': 'Closes a <dialog> and optionally sets its returnValue. It does nothing if already closed.',
        'returnValue': 'The string a <dialog> was closed with, for example from a form button value.',
        'navigator': 'Object describing the browser’s capabilities, such as clipboard, geolocation and onLine.',
        'isSecureContext': 'True on HTTPS or localhost. Many powerful APIs only exist in secure contexts.',
        'clipboard': 'navigator.clipboard: asynchronous clipboard API that needs a secure context and permission.',
        'writeText': 'Copies text to the clipboard and returns a Promise.',
        'geolocation': 'navigator.geolocation: asks the user for location permission and reports position or an error.',
        'getCurrentPosition':
            'Requests one location reading with success and error callbacks.',
        'Worker': 'Runs a script on a background thread. It cannot touch the DOM and talks through messages.',
        'postMessage':
            'Sends a copy of a value to a worker (or back to the page).',
        'onmessage': 'Handler that receives messages sent with postMessage.',
        'terminate': 'Stops a worker immediately.',
      },
      keyTerms: {
        'Modal dialog': 'A dialog that blocks interaction with the rest of the interface until it is answered.',
        'Feature detection': 'Checking that an API exists before using it, instead of guessing from the browser name.',
        'Permission': 'User consent for a powerful capability such as location, camera or notifications.',
        'Secure context': 'A page served over HTTPS or from localhost, required by many modern APIs.',
        'Main thread': 'The thread that runs your page scripts, handles input and renders the page.',
      },
      introduction: 'Early JavaScript talked to users with alert, prompt and confirm, and guessed abilities from the browser’s name. Modern pages use in-page dialogs that keep the page usable, check whether each feature exists, ask for permission at the moment it is needed, handle refusal gracefully, and move heavy calculations to Web Workers so the interface never freezes.',
      problemSolved: 'Users can refuse permissions, browsers and WebViews ship different APIs, and long calculations block taps and scrolling. This lesson shows how to stay useful in every one of those situations.',
      whyJsNeedsIt: 'The same page runs in desktop browsers, phone browsers and in-app WebViews like this one, each with different capabilities and permission rules. Code that assumes everything is available breaks for real users.',
      commonMisunderstandings: [
        'alert, prompt and confirm pause your script and the whole page until dismissed. Some in-app WebViews do not show them at all.',
        'prompt returns null when cancelled and a string otherwise, even for numbers.',
        'Browser-name checks such as userAgent.includes("Chrome") break when browsers change. Check the feature you need.',
        'A feature existing does not mean permission is granted. Location and clipboard can still be refused.',
        'Powerful APIs such as clipboard and geolocation often require a secure context (HTTPS or localhost).',
        'A denied permission is a normal outcome, not a crash. Show an alternative such as typing a city.',
        'Web Workers cannot read or change the DOM. Send data in, get results back with postMessage.',
        'A loop on the main thread freezes taps, scrolling and animation until it finishes.',
        'Ask for a permission right after the user taps a related button, not on page load.',
      ],
      mentalModel: MentalModelDiagram(
        title: 'Check, ask, handle every answer',
        caption: 'Detect the feature, request it in response to the user, and plan for yes, no and unavailable.',
        asciiOrSteps: 'user action → feature exists? → secure context? → request (permission prompt) → granted: use it | denied/unavailable: fallback UI',
        connections: 'Level 3 Module 4 handled loading, success and error states for data. The same three-state thinking applies to permissions. Level 3 Module 1 showed why long synchronous work blocks the event loop; workers fix that.',
        steps: [
          'Start from a user action such as a button tap.',
          'Detect the feature and the secure context before calling it.',
          'Request it and wait for the asynchronous answer.',
          'Handle granted, denied and unavailable with useful in-page feedback.',
        ],
      ),
      demoCode: r'''function describeSupport(nav, win) {
  return {
    clipboard: Boolean(nav.clipboard && nav.clipboard.writeText),
    geolocation: 'geolocation' in nav,
    worker: typeof win.Worker === 'function',
    secure: win.isSecureContext === true,
  };
}
console.log(JSON.stringify(describeSupport({}, {})));
const dialog = document.createElement('dialog');
document.body.append(dialog);
dialog.showModal();
console.log(dialog.open);
dialog.close('saved');
console.log(dialog.open, dialog.returnValue);''',
      demoLineNotes: [
        CodeLineNote(
          lineLabel: 'Line 1',
          explanation: 'navigator and window are parameters, so the check can be tested with fake objects.',
        ),
        CodeLineNote(
          lineLabel: 'Line 2',
          explanation: 'A plain object collects the answers.',
        ),
        CodeLineNote(
          lineLabel: 'Line 3',
          explanation:
              'Clipboard needs both the object and its writeText method.',
        ),
        CodeLineNote(
          lineLabel: 'Line 4',
          explanation:
              'The in operator checks for geolocation without calling it.',
        ),
        CodeLineNote(
          lineLabel: 'Line 5',
          explanation: 'Worker must be a constructor function.',
        ),
        CodeLineNote(
          lineLabel: 'Line 6',
          explanation: 'Only an explicit true counts as a secure context.',
        ),
        CodeLineNote(
          lineLabel: 'Line 7',
          explanation: 'The object is returned.',
        ),
        CodeLineNote(lineLabel: 'Line 8', explanation: 'The function ends.'),
        CodeLineNote(
          lineLabel: 'Line 9',
          explanation: 'An empty "old browser" reports false for everything instead of throwing.',
        ),
        CodeLineNote(
          lineLabel: 'Line 10',
          explanation: 'A native dialog element is created.',
        ),
        CodeLineNote(
          lineLabel: 'Line 11',
          explanation: 'It must be in the document to open.',
        ),
        CodeLineNote(
          lineLabel: 'Line 12',
          explanation:
              'showModal opens it; the rest of the page becomes inert.',
        ),
        CodeLineNote(lineLabel: 'Line 13', explanation: 'open is now true.'),
        CodeLineNote(
          lineLabel: 'Line 14',
          explanation:
              'close records a return value. No script was blocked meanwhile.',
        ),
        CodeLineNote(
          lineLabel: 'Line 15',
          explanation: 'The dialog is closed and kept "saved".',
        ),
      ],
      demoExpectedOutput: '{"clipboard":false,"geolocation":false,"worker":false,"secure":false}\ntrue\nfalse saved',
      demoWhyItOccurs: 'Feature detection inspects what exists without calling anything, so a missing API produces false instead of an exception. The dialog element opens and closes under script control and reports how it was closed through returnValue.',
      workedExamples: [
        WorkedExample(
          title:
              'Turn geolocation callbacks into a result you can always handle',
          code: r'''function locate(geo, timeout = 5000) {
  return new Promise((resolve) => {
    if (!geo) return resolve({ ok: false, reason: 'unsupported' });
    geo.getCurrentPosition(
      (pos) => resolve({ ok: true, lat: pos.coords.latitude }),
      (err) => resolve({ ok: false, reason: err.code === 1 ? 'denied' : 'unavailable' }),
      { timeout },
    );
  });
}
const deniedGeo = { getCurrentPosition: (ok, fail) => fail({ code: 1 }) };
const kigaliGeo = { getCurrentPosition: (ok) => ok({ coords: { latitude: -1.95 } }) };
locate(deniedGeo).then((r) => console.log(r.reason));
locate(undefined).then((r) => console.log(r.reason));
locate(kigaliGeo).then((r) => console.log(r.ok, r.lat));''',
          expectedOutput: 'denied\nunsupported\ntrue -1.95',
          explanation: 'Every outcome resolves to an object with ok and a reason, so calling code has one place to decide what to show. Passing the geolocation object in lets you test denial and success without a real permission prompt.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'The geolocation object is a parameter.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'A Promise wraps the callback API.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation:
                  'Missing support resolves immediately with a reason.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'The request begins.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'Success resolves with the latitude.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: 'Error code 1 means the user denied permission.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation: 'A timeout avoids waiting forever.',
            ),
            CodeLineNote(lineLabel: 'Line 8', explanation: 'The call ends.'),
            CodeLineNote(lineLabel: 'Line 9', explanation: 'The Promise ends.'),
            CodeLineNote(
              lineLabel: 'Line 10',
              explanation: 'The function ends.',
            ),
            CodeLineNote(
              lineLabel: 'Line 11',
              explanation: 'A fake that always denies.',
            ),
            CodeLineNote(
              lineLabel: 'Line 12',
              explanation: 'A fake that succeeds near Kigali.',
            ),
            CodeLineNote(lineLabel: 'Line 13', explanation: 'Prints denied.'),
            CodeLineNote(
              lineLabel: 'Line 14',
              explanation: 'Prints unsupported.',
            ),
            CodeLineNote(
              lineLabel: 'Line 15',
              explanation: 'Prints true -1.95.',
            ),
          ],
        ),
        WorkedExample(
          title: 'Move heavy work to a Web Worker',
          code: r'''const source = 'onmessage = (e) => { let sum = 0; for (let i = 1; i <= e.data; i++) sum += i; postMessage(sum); };';
const url = URL.createObjectURL(new Blob([source], { type: 'text/javascript' }));
const worker = new Worker(url);
worker.onmessage = (event) => {
  console.log('sum', event.data);
  worker.terminate();
  URL.revokeObjectURL(url);
};
worker.postMessage(1000000);
console.log('UI still responsive');''',
          expectedOutput: 'UI still responsive\nsum 500000500000',
          explanation: 'The loop runs on a background thread, so the page logs and stays interactive first. This compact version builds the worker from a Blob URL. Pages with a strict Content Security Policy, like this lab’s sandbox, block blob: workers, so the Experiment loads a separate worker.js file instead, which is also how real projects are organized.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'Worker code is written as text for this demo.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'A temporary URL points at that code.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'The worker thread starts.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'Results arrive as message events.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'The sum is printed when ready.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: 'The worker is stopped.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation: 'The temporary URL is released.',
            ),
            CodeLineNote(lineLabel: 'Line 8', explanation: 'The handler ends.'),
            CodeLineNote(
              lineLabel: 'Line 9',
              explanation: 'A copy of the number is sent to the worker.',
            ),
            CodeLineNote(
              lineLabel: 'Line 10',
              explanation: 'The page continues immediately.',
            ),
          ],
        ),
      ],
      prediction: PredictionPrompt(
        question:
            'A dialog is closed twice with different values. What prints?',
        code: r'''const d = document.createElement('dialog');
document.body.append(d);
d.show();
d.close('cancel');
d.close('ok');
console.log(d.returnValue);''',
        options: ['ok', 'cancel', '(an empty string)', 'InvalidStateError'],
        correctIndex: 1,
        whyItOccurs: 'The first close sets returnValue to "cancel" and closes the dialog. Closing an already closed dialog does nothing, so "ok" is ignored and no error is thrown.',
        wrongOptionFeedback: {
          0: 'The second close finds the dialog already closed and returns without changing anything.',
          2: 'returnValue was set by the first close.',
          3: 'close() on a closed dialog is allowed; it simply has no effect.',
        },
      ),
      experiment: ExperimentPrompt(
        instructions: 'A capability dashboard running inside this app’s real Android WebView. It lists which APIs exist here, replaces confirm() with an accessible <dialog>, tries the clipboard and location with graceful fallbacks, and compares heavy work on the main thread with a Web Worker loaded from worker.js. Watch the spinner during each run.',
        starterHtml: r'''<h1>What can this browser do?</h1>
<table><tbody id="caps"></tbody></table>
<div class="spinner" aria-hidden="true"></div>
<p id="out" role="status">Tap a button.</p>
<button id="ask" type="button">Delete my draft…</button>
<button id="copy" type="button">Copy a discount code</button>
<button id="where" type="button">Find nearest bookstore</button>
<button id="main" type="button">Heavy work on main thread</button>
<button id="work" type="button">Heavy work in a worker</button>
<dialog id="confirm" aria-labelledby="confirm-title">
  <form method="dialog">
    <h2 id="confirm-title">Delete your draft?</h2>
    <p>This cannot be undone.</p>
    <button value="cancel">Keep it</button>
    <button value="delete">Delete</button>
  </form>
</dialog>''',
        starterCss: r'''body { font: 16px sans-serif; padding: 12px; }
button { min-height: 44px; margin: 4px 4px 4px 0; font: inherit; }
td { padding: 2px 8px; border-bottom: 1px solid #d1d5db; }
.yes { color: #047857; } .no { color: #b91c1c; }
dialog::backdrop { background: rgba(0, 0, 0, .5); }
.spinner { width: 28px; height: 28px; border: 4px solid #93c5fd; border-top-color: #1d4ed8; border-radius: 50%; animation: spin 0.8s linear infinite; }
@keyframes spin { to { transform: rotate(360deg); } }''',
        starterJs: r'''const $ = (selector) => document.querySelector(selector);
const say = (text) => { $('#out').textContent = text; };

const checks = {
  'Secure context': window.isSecureContext === true,
  '<dialog> element': typeof HTMLDialogElement === 'function',
  'Clipboard API': Boolean(navigator.clipboard?.writeText),
  'Geolocation API': 'geolocation' in navigator,
  'Web Workers': typeof Worker === 'function',
  'Online now': navigator.onLine,
  'Web Share': typeof navigator.share === 'function',
  'Vibration': typeof navigator.vibrate === 'function',
};
for (const [name, ok] of Object.entries(checks)) {
  const row = document.createElement('tr');
  const label = document.createElement('td');
  const value = document.createElement('td');
  label.textContent = name;
  value.textContent = ok ? 'yes' : 'no';
  value.className = ok ? 'yes' : 'no';
  row.append(label, value);
  $('#caps').append(row);
}

// confirm() replacement: the page keeps running while the dialog is open.
$('#ask').addEventListener('click', () => $('#confirm').showModal());
$('#confirm').addEventListener('close', () => {
  say($('#confirm').returnValue === 'delete' ? 'Draft deleted.' : 'Draft kept.');
});

$('#copy').addEventListener('click', async () => {
  const code = 'BOOKS-2026';
  if (!navigator.clipboard?.writeText) {
    say(`Clipboard API not available here. Your code is ${code}. Long-press to copy it.`);
    return;
  }
  try {
    await navigator.clipboard.writeText(code);
    say(`Copied ${code} to the clipboard.`);
  } catch (error) {
    say(`Copy was blocked (${error.name}). Your code is ${code}.`);
  }
});

$('#where').addEventListener('click', () => {
  if (!('geolocation' in navigator)) {
    say('Location is not supported here. Type your city instead.');
    return;
  }
  say('Asking for location…');
  navigator.geolocation.getCurrentPosition(
    (pos) => say(`You are near ${pos.coords.latitude.toFixed(2)}, ${pos.coords.longitude.toFixed(2)}.`),
    (err) => say(`No location (${err.code === 1 ? 'permission denied' : 'unavailable'}). Type your city instead; the page still works.`),
    { timeout: 5000 },
  );
});

function heavySum(n) {
  let sum = 0;
  for (let i = 1; i <= n; i++) sum += i % 7;
  return sum;
}
const N = 80000000; // about half a second on a mid-range phone
$('#main').addEventListener('click', () => {
  say('Working on the main thread… the spinner freezes.');
  setTimeout(() => {
    const t0 = performance.now();
    const result = heavySum(N);
    say(`Main thread: ${result} in ${Math.round(performance.now() - t0)} ms. Taps and the spinner were frozen.`);
  }, 50);
});
$('#work').addEventListener('click', () => {
  if (typeof Worker !== 'function') return say('Workers are not supported here.');
  const worker = new Worker('worker.js');
  const t0 = performance.now();
  say('Working in a worker… the spinner keeps turning.');
  worker.onmessage = (event) => {
    say(`Worker: ${event.data} in ${Math.round(performance.now() - t0)} ms while the page stayed responsive.`);
    worker.terminate();
  };
  worker.onerror = (event) => say(`Worker failed: ${event.message}`);
  worker.postMessage(N);
});
console.log('Secure context:', window.isSecureContext);''',
        extraFiles: {
          'worker.js': r'''// Runs on a background thread: no DOM access here.
// Same function as the main-thread button, so the comparison is fair.
function heavySum(n) {
  let sum = 0;
  for (let i = 1; i <= n; i++) sum += i % 7;
  return sum;
}
onmessage = (event) => postMessage(heavySum(event.data));''',
        },
        thingsToTry: [
          'Read the capability table. This app’s WebView runs on a loopback address, which counts as a secure context.',
          'Tap "Delete my draft…", then press Keep it or Delete. Unlike confirm(), the spinner keeps turning while the dialog is open.',
          'Tap Find nearest bookstore. This offline app has no location permission, so the page shows the denied/unavailable fallback, as it should for any user who says no.',
          'Compare the two heavy-work buttons. On the main thread the spinner stops; in the worker it keeps turning, with the same result.',
        ],
      ),
      explanationSummary: 'Modern pages talk to users with in-page dialogs, check for each capability instead of guessing the browser, request permissions in response to a user action and handle every answer, and move long computations into Web Workers.',
      underlyingRule: 'Blocking dialogs (alert, prompt, confirm) suspend the event loop until dismissed. The <dialog> element does not. Capability APIs may be absent, restricted to secure contexts, or denied by the user, and they report this through missing properties, rejected Promises or error callbacks. Workers run scripts on separate threads with no DOM access and communicate by copying messages.',
      howToApplyElsewhere: 'Wrap each capability in a small function that returns ok/reason results, and inject the browser object so you can test it. Show the permission request next to the feature that needs it. Use a worker for parsing large files, image processing or long calculations.',
      legacyComparison: LegacyComparison(
        bookChapter: 'Chapter 3, Alerts, Prompts and User Feedback (and Chapter 16, browser detection)',
        legacyCode: r'''// Book-era style (paraphrased)
var name = prompt("Please enter your name", "");
alert("Hello " + name);          // "Hello null" if cancelled
if (confirm("Delete your draft?")) {
  deleteDraft();
}
if (navigator.appName == "Netscape") {
  // Netscape-only code path
} else {
  // assume Internet Explorer
}''',
        modernCode: r'''// Today
const form = document.querySelector('#name-form');
form.addEventListener('submit', (event) => {
  event.preventDefault();
  const name = new FormData(form).get('name')?.trim();
  status.textContent = name ? `Hello ${name}` : 'Hello!';
});

deleteButton.addEventListener('click', () => confirmDialog.showModal());
confirmDialog.addEventListener('close', () => {
  if (confirmDialog.returnValue === 'delete') deleteDraft();
});

if (navigator.clipboard?.writeText) {
  // use the feature, and still catch a refusal
}''',
        whatChanged: [
          'alert, prompt and confirm freeze the entire page and cannot be styled. Some in-app WebViews never show them, so your code may silently get null or false.',
          'prompt returns null on Cancel, which led to messages like "Hello null". Forms validate input and provide labels for screen readers.',
          'Browser sniffing with navigator.appName or userAgent breaks: almost every browser reports "Netscape" as appName today. Detecting the feature itself is reliable.',
          '<dialog> with showModal() keeps focus inside the dialog, closes with Escape, and reports how it closed through returnValue.',
          'Powerful features now require secure contexts and user permission, so code must handle "denied" as an ordinary outcome.',
        ],
      ),
      exercises: [
        LessonExercise(
          id: 'l6_caps_ex1',
          type: AssessmentType.multipleChoice,
          conceptTag: 'feature_detection',
          learningObjective: 'Prefer feature detection over browser detection.',
          instructions: 'You want to copy text with the Clipboard API when it is available. Which check is most reliable?',
          options: [
            'if (navigator.clipboard?.writeText) { … } and catch a rejected Promise',
            'if (navigator.userAgent.includes("Chrome")) { … }',
            'if (navigator.appName === "Netscape") { … }',
            'Call navigator.clipboard.writeText and assume it works',
          ],
          correctOptionIndex: 0,
          wrongOptionFeedback: {
            1: 'Many browsers include "Chrome" in their user agent, and Chrome can still refuse clipboard access.',
            2: 'Almost every modern browser reports "Netscape" here, so it tells you nothing.',
            3: 'The API may be missing or the request may be refused; both must be handled.',
          },
          hints: [
            'Check the thing you are about to use.',
            'Even when it exists, the browser can still refuse it.',
          ],
          explanation: 'Checking that writeText exists, then handling a rejection, covers missing support, insecure contexts and denied permission.',
        ),
        LessonExercise(
          id: 'l6_caps_ex2',
          type: AssessmentType.codeCompletion,
          conceptTag: 'injectable_feature_detection',
          learningObjective: 'Write testable feature detection.',
          instructions: 'Complete detect(nav). Return an object { clipboard, geolocation } with booleans: clipboard is true only when nav.clipboard.writeText is a function; geolocation is true when nav has a geolocation property. It must not throw for an empty object.',
          starterCode: 'function detect(nav) {\n  // return { clipboard: boolean, geolocation: boolean }\n}',
          behavioralTests: [
            BehavioralTestCase(
              description: 'an empty navigator supports nothing',
              assertionScript: 'const r=detect({});return r.clipboard===false&&r.geolocation===false;',
            ),
            BehavioralTestCase(
              description:
                  'detects working features and rejects incomplete ones',
              assertionScript: 'const full=detect({clipboard:{writeText(){}},geolocation:{}});const partial=detect({clipboard:{}});return full.clipboard===true&&full.geolocation===true&&partial.clipboard===false;',
            ),
          ],
          hints: [
            'Optional chaining (nav.clipboard?.writeText) avoids errors when clipboard is missing.',
            'Use typeof … === "function" for clipboard and the in operator for geolocation.',
          ],
          referenceSolution: 'function detect(nav) {\n  return {\n    clipboard: typeof nav.clipboard?.writeText === "function",\n    geolocation: "geolocation" in nav,\n  };\n}',
          explanation: 'Accepting nav as a parameter makes the check testable with fake objects, and the checks never call the APIs, so they cannot trigger permission prompts or errors.',
        ),
      ],
    ),
  ],
);
