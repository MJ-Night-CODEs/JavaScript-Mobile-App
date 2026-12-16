import '../../domain/curriculum_models.dart';

/// Level 6, Module 2: Date, time zones, Intl formatting, URLs and history.
///
/// Book connection: Chapter 7 (Date and time greetings, day-of-week lookups,
/// birthday weekday) and Chapter 6 (location and history objects). The book's
/// month-number input pattern hides an off-by-one bug that this lesson uses as
/// a teaching moment.
final CurriculumModule level6Module2 = CurriculumModule(
  id: 'l6_m2_time_urls_navigation',
  level: CurriculumLevel.level6BrowserApis,
  title: 'Module 2: Time, URLs & Navigation',
  description:
      'Handle dates across time zones, then read and update the page address safely.',
  lessons: const [
    Lesson(
      id: 'l6_time_urls_navigation',
      contentVersion: 1,
      level: CurriculumLevel.level6BrowserApis,
      moduleId: 'l6_m2_time_urls_navigation',
      moduleTitle: 'Module 2: Time, URLs & Navigation',
      orderIndex: 28,
      title: 'Dates, Time Zones, URLs and History',
      subtitle: 'Zero-based months, Intl formatting, URLSearchParams and pushState',
      estimatedMinutes: 22,
      analogy:
          'A Date is a single point on a world-wide timeline, like the moment a rocket launches. Kigali, London and Tokyo all see the same launch, but each writes it down with its own local clock. Intl is the translator that writes the moment for one place. A URL is a shipping label: the address stays structured, and URLSearchParams fills in the extra boxes without smudging the rest.',
      tokenDefinitions: {
        'Date': 'Built-in object holding one moment as milliseconds since 1970-01-01T00:00:00Z.',
        'UTC':
            'Date.UTC builds a timestamp from UTC parts; months are 0 (January) to 11 (December).',
        'toISOString':
            'Formats a Date in UTC as YYYY-MM-DDTHH:mm:ss.sssZ, ideal for storage and APIs.',
        'getUTCDay':
            'Returns the weekday in UTC: 0 is Sunday through 6 is Saturday.',
        'getUTCMonth': 'Returns the zero-based month in UTC: 0 is January.',
        'setUTCMonth':
            'Changes the month; days that do not exist roll over into the next month.',
        'Intl':
            'Built-in internationalization namespace for dates, numbers and lists in any locale.',
        'DateTimeFormat':
            'Intl formatter that writes a Date for a locale and time zone.',
        'timeZone':
            'An IANA zone name such as Africa/Kigali used by Intl to show local wall-clock time.',
        'URL': 'Parses and builds web addresses with separate, encoded parts.',
        'searchParams':
            'A URLSearchParams object for reading and changing the query string of a URL.',
        'URLSearchParams':
            'Builds or reads query strings such as q=rare+maps&sort=price with correct encoding.',
        'history':
            'The session history for this tab; pushState and replaceState change the address without reloading.',
        'replaceState':
            'Replaces the current history entry’s state and URL without adding a Back step.',
        'location': 'The current page address, with parts such as search and pathname.',
      },
      keyTerms: {
        'Timestamp':
            'Milliseconds since the Unix epoch; the same number everywhere on Earth.',
        'Time zone':
            'Rules that convert a timestamp into a local wall-clock time, including daylight saving changes.',
        'Zero-based month':
            'In Date, January is 0 and December is 11, while days of the month start at 1.',
        'Query string':
            'The part of a URL after ?, holding name=value pairs separated by &.',
        'Same-document navigation':
            'Changing the URL with history.pushState or replaceState without loading a new page.',
      },
      introduction:
          'Store hours, birthdays, countdowns and search filters all depend on two browser tools: Date for moments in time and URL for addresses. Both look simple and both hide traps: months start at 0, local time depends on where the device is, and hand-built query strings break on spaces and symbols.',
      problemSolved:
          'Date and Intl turn a timestamp into correct local text for any time zone. URL and URLSearchParams build and read addresses with proper encoding. The History API keeps the address bar in sync with what the page shows, so links can be shared and Back works.',
      whyJsNeedsIt:
          'Users live in different time zones and share links. A page that shows filtered results must put the filter in the URL, and a page that shows times must decide whose clock to use.',
      commonMisunderstandings: [
        'Months are zero-based: new Date(2026, 9, 15) is 15 October, not September.',
        'getDay returns the weekday (0 = Sunday). getDate returns the day of the month (1–31).',
        'getYear is a legacy method that returns years since 1900 (126 for 2026). Use getFullYear.',
        'new Date() uses the device clock and time zone. Tests and examples should use fixed timestamps.',
        'Setting a month on the 31st can roll over: 31 January moved to February becomes 3 March in 2026.',
        'Date strings without a time zone are parsed inconsistently. Prefer ISO strings with Z or explicit offsets.',
        'Building query strings with + and string concatenation breaks on spaces, & and #. Use URLSearchParams.',
        'pushState changes the address but does not load anything or fire popstate. popstate fires when the user goes Back or Forward.',
        'navigator.userAgent sniffing is unreliable for features. Detect the feature itself.',
      ],
      mentalModel: MentalModelDiagram(
        title: 'One moment, many clocks; one address, many parts',
        caption:
            'Keep moments in UTC and addresses as URL objects, then format at the edge.',
        asciiOrSteps:
            'timestamp (UTC) → Intl.DateTimeFormat(locale, timeZone) → local text  |  URL → searchParams.set → url.href → history.replaceState',
        connections:
            'Level 3 Module 2 measured elapsed time with timers. Here, Date names the moment itself. Level 4 Module 4 read form values; this lesson stores them in the URL.',
        steps: [
          'Create or receive a moment as a UTC timestamp or ISO string with Z.',
          'Do arithmetic in UTC and remember months run 0–11 and overflow rolls forward.',
          'Format for people with Intl.DateTimeFormat, naming the locale and time zone.',
          'Represent page state in a URL with URLSearchParams and sync it with history.replaceState or pushState.',
        ],
      ),
      demoCode: r'''const launch = new Date(Date.UTC(2026, 0, 31, 9, 30));
console.log(launch.toISOString());
console.log(launch.getUTCMonth(), launch.getUTCDay());
const next = new Date(launch);
next.setUTCMonth(launch.getUTCMonth() + 1);
console.log(next.toISOString().slice(0, 10));
const kigali = new Intl.DateTimeFormat('en-US', { timeStyle: 'short', timeZone: 'Africa/Kigali' });
console.log(kigali.format(launch));
const url = new URL('https://shop.example/books?q=js&page=2');
url.searchParams.set('page', '3');
console.log(url.searchParams.get('q'), url.href);''',
      demoLineNotes: [
        CodeLineNote(
          lineLabel: 'Line 1',
          explanation:
              'Date.UTC builds 31 January 2026, 09:30 UTC. Month 0 means January.',
        ),
        CodeLineNote(
          lineLabel: 'Line 2',
          explanation: 'toISOString always prints the UTC moment.',
        ),
        CodeLineNote(
          lineLabel: 'Line 3',
          explanation: 'Month 0 is January and weekday 6 is Saturday.',
        ),
        CodeLineNote(
          lineLabel: 'Line 4',
          explanation: 'A copy is made so the original moment is not changed.',
        ),
        CodeLineNote(
          lineLabel: 'Line 5',
          explanation:
              'Moving to month 1 asks for 31 February, which does not exist.',
        ),
        CodeLineNote(
          lineLabel: 'Line 6',
          explanation: 'The extra days roll over: 2026-03-03.',
        ),
        CodeLineNote(
          lineLabel: 'Line 7',
          explanation:
              'An Intl formatter is created for US English text and Kigali time (UTC+2).',
        ),
        CodeLineNote(
          lineLabel: 'Line 8',
          explanation: 'The same moment reads 11:30 AM on a Kigali clock.',
        ),
        CodeLineNote(
          lineLabel: 'Line 9',
          explanation: 'The URL is parsed into structured parts.',
        ),
        CodeLineNote(
          lineLabel: 'Line 10',
          explanation: 'Only the page parameter changes; q is untouched.',
        ),
        CodeLineNote(
          lineLabel: 'Line 11',
          explanation: 'The updated address is rebuilt with correct encoding.',
        ),
      ],
      demoExpectedOutput:
          '2026-01-31T09:30:00.000Z\n0 6\n2026-03-03\n11:30 AM\njs https://shop.example/books?q=js&page=3',
      demoWhyItOccurs:
          'A Date stores one moment. UTC methods read it without the device time zone, Intl writes it for a chosen zone, and invalid calendar dates roll forward instead of failing. URL keeps the address structured so one parameter can change safely.',
      workedExamples: [
        WorkedExample(
          title: 'Find the weekday someone was born on (fixing the month trap)',
          code: r'''function weekdayOf(year, month1to12, day) {
  const date = new Date(Date.UTC(year, month1to12 - 1, day));
  return new Intl.DateTimeFormat('en-US', { weekday: 'long', timeZone: 'UTC' }).format(date);
}
console.log(weekdayOf(2000, 9, 15));
const careless = new Date(Date.UTC(2000, 9, 15));
console.log(careless.toISOString().slice(0, 10));''',
          expectedOutput: 'Friday\n2000-10-15',
          explanation:
              'People say September is month 9, but Date counts from 0. Subtracting 1 at the boundary gives 15 September 2000, a Friday. Passing 9 directly silently produces 15 October: no error, just a wrong answer.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'The function accepts the human month number 1–12.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation:
                  'The month is converted to 0–11 once, at the boundary, in UTC.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'Intl writes the weekday name instead of a number lookup.',
            ),
            CodeLineNote(lineLabel: 'Line 4', explanation: 'The function ends.'),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: '15 September 2000 was a Friday.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: 'This version forgets the conversion.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation: 'The result is quietly one month late: October.',
            ),
          ],
        ),
        WorkedExample(
          title: 'Show today’s store hours from a lookup table',
          code: r'''const hours = ['Closed', 'Closed', '10:00–18:00', '10:00–18:00', '10:00–18:00', '10:00–19:00', '10:00–16:00'];
function hoursFor(date) {
  return hours[date.getUTCDay()];
}
console.log(hoursFor(new Date('2026-12-18T12:00:00Z')));
console.log(hoursFor(new Date('2026-12-20T12:00:00Z')));''',
          expectedOutput: '10:00–19:00\nClosed',
          explanation:
              'An array indexed by weekday replaces a ladder of seven if statements. Passing the date in makes the function testable: you can check Friday and Sunday without waiting for those days.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'Index 0 is Sunday through index 6 for Saturday.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'The date is a parameter, not read from the clock inside.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'The weekday number selects the matching entry.',
            ),
            CodeLineNote(lineLabel: 'Line 4', explanation: 'The function ends.'),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: '18 December 2026 is a Friday (index 5).',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: '20 December 2026 is a Sunday (index 0).',
            ),
          ],
        ),
        WorkedExample(
          title: 'Keep a search in the address bar',
          code: r'''const params = new URLSearchParams({ q: 'rare maps', sort: 'price' });
console.log(params.toString());
history.replaceState({ q: 'rare maps' }, '', '?' + params);
console.log(new URLSearchParams(location.search).get('q'));
console.log(history.state.q);''',
          expectedOutput: 'q=rare+maps&sort=price\nrare maps\nrare maps',
          explanation:
              'URLSearchParams encodes the space for you. replaceState puts the search in the address bar without reloading, so the link can be shared or bookmarked, and stores a state object for later use.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'Parameters are built from an object.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'The space is encoded as + in the query string.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation:
                  'The address changes in place; no request is made and no Back step is added.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'Reading location.search decodes the value again.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'history.state returns the object stored with the entry.',
            ),
          ],
        ),
      ],
      prediction: PredictionPrompt(
        question:
            'A date on 31 January is moved to February with setMonth. What prints?',
        code: r'''const d = new Date(2026, 0, 31);
d.setMonth(1);
console.log(d.getMonth(), d.getDate());''',
        options: ['1 28', '1 31', '2 3', '2 31'],
        correctIndex: 2,
        whyItOccurs:
            'setMonth keeps the day number 31. February 2026 has 28 days, so 31 February overflows by 3 days into 3 March. getMonth returns 2 (March) and getDate returns 3.',
        wrongOptionFeedback: {
          0: 'Date does not clamp to the last valid day; it rolls the extra days forward.',
          1: 'There is no 31 February, so the date cannot stay in month 1.',
          3: 'The month moves forward, but the day also changes because the extra days roll over.',
        },
      ),
      experiment: ExperimentPrompt(
        instructions:
            'A bookstore "open now?" widget with a live clock for any time zone, plus a search box that keeps its text in the address bar. Change the zone, type a search, then use the history buttons to see popstate in action.',
        starterHtml: r'''<h1>Bookstore hours</h1>
<label>Time zone
  <select id="zone">
    <option>Africa/Kigali</option><option>Europe/London</option>
    <option>America/New_York</option><option>Asia/Tokyo</option>
  </select>
</label>
<p id="clock" aria-live="polite"></p>
<p id="open" role="status"></p>
<label>Search books <input id="q" type="search"></label>
<button id="push" type="button">Save search as a new history step</button>
<button id="back" type="button">Go back</button>
<p>Address: <code id="addr"></code></p>
<p id="nav"></p>''',
        starterCss: r'''body { font: 16px sans-serif; padding: 12px; }
label { display: block; margin: 8px 0; }
input, select, button { min-height: 44px; font: inherit; }
#open.yes { color: #047857; font-weight: bold; }
#open.no { color: #b91c1c; font-weight: bold; }
code { word-break: break-all; }''',
        starterJs: r'''const $ = (selector) => document.querySelector(selector);
// Opening hours by weekday (0 = Sunday), as [openHour, closeHour] or null.
const schedule = [null, null, [10, 18], [10, 18], [10, 18], [10, 19], [10, 16]];

function partsIn(zone, date) {
  const parts = new Intl.DateTimeFormat('en-US', {
    timeZone: zone, weekday: 'short', hour: 'numeric', minute: 'numeric', hourCycle: 'h23',
  }).formatToParts(date);
  const get = (type) => parts.find((part) => part.type === type).value;
  const weekday = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'].indexOf(get('weekday'));
  return { weekday, hour: Number(get('hour')), minute: Number(get('minute')) };
}

function tick() {
  const zone = $('#zone').value;
  const now = new Date();
  $('#clock').textContent = new Intl.DateTimeFormat(undefined, {
    timeZone: zone, dateStyle: 'full', timeStyle: 'medium',
  }).format(now);
  const { weekday, hour } = partsIn(zone, now);
  const today = schedule[weekday];
  const isOpen = today !== null && hour >= today[0] && hour < today[1];
  $('#open').className = isOpen ? 'yes' : 'no';
  $('#open').textContent = today === null
    ? 'Closed all day today'
    : `${isOpen ? 'Open now' : 'Closed now'} (today ${today[0]}:00–${today[1]}:00 local time)`;
}

function showAddress() {
  $('#addr').textContent = location.pathname + location.search;
}

$('#q').value = new URLSearchParams(location.search).get('q') ?? '';
$('#zone').value = new URLSearchParams(location.search).get('zone') ?? 'Africa/Kigali';

function currentParams() {
  const params = new URLSearchParams();
  if ($('#q').value) params.set('q', $('#q').value);
  params.set('zone', $('#zone').value);
  return params;
}

$('#q').addEventListener('input', () => {
  history.replaceState({ q: $('#q').value }, '', '?' + currentParams());
  showAddress();
});
$('#zone').addEventListener('change', () => {
  history.replaceState(history.state, '', '?' + currentParams());
  showAddress();
  tick();
});
let pushedSteps = 0; // only go Back through steps this page created
$('#push').addEventListener('click', () => {
  history.pushState({ q: $('#q').value }, '', '?' + currentParams());
  pushedSteps += 1;
  $('#nav').textContent = `pushState added a step (${pushedSteps} saved). No popstate fired.`;
  showAddress();
});
$('#back').addEventListener('click', () => {
  if (pushedSteps === 0) {
    $('#nav').textContent = 'Nothing to go back to yet. Save a search step first.';
    return;
  }
  pushedSteps -= 1;
  history.back();
});
window.addEventListener('popstate', (event) => {
  $('#q').value = event.state?.q ?? '';
  $('#nav').textContent = `popstate fired. Restored search: "${$('#q').value}"`;
  showAddress();
});

showAddress();
tick();
setInterval(tick, 1000);
console.log('Kigali weekday index today:', partsIn('Africa/Kigali', new Date()).weekday);''',
        thingsToTry: [
          'Switch between Kigali and Tokyo. The same moment shows a different weekday or hour, and the open/closed answer can change.',
          'Type "rare maps" in the search box and watch the address encode the space as +.',
          'Tap "Save search as a new history step", change the text, then tap Go back. popstate restores the earlier search.',
          'On start, the page reads q and zone from location.search. On a real site, opening a shared link restores the search that way. In this lab each Run starts at a fresh address, so the fields start empty.',
        ],
      ),
      explanationSummary:
          'A Date is one moment. Do arithmetic in UTC, convert human month numbers at the boundary, and use Intl to show the moment for a locale and time zone. Keep page state in a URL built with URLSearchParams, and sync it with replaceState or pushState so links and the Back button work.',
      underlyingRule:
          'Date stores milliseconds since the epoch; its fields use zero-based months and roll invalid dates forward. Intl.DateTimeFormat applies a time zone and locale only when formatting. URL and URLSearchParams parse and serialize addresses with percent-encoding. history.pushState adds a same-document entry, replaceState edits the current one, and popstate fires only on Back or Forward traversal.',
      howToApplyElsewhere:
          'Store and send times as ISO strings with Z. Pass dates into functions instead of calling new Date() inside them so code is testable. Put filters, tabs and search text in the URL, and restore them on load.',
      legacyComparison: LegacyComparison(
        bookChapter: 'Chapter 7, Working with Date and Time (and Chapter 6, history)',
        legacyCode: r'''// Book-era style (paraphrased)
var month = prompt("Birth month (1-12)?");
var day = prompt("Birth day?");
var born = new Date();
born.setYear(prompt("Birth year?"));
born.setMonth(month);        // off by one!
born.setDate(day);
var d = born.getDay();
if (d == 0) alert("Sunday");
if (d == 1) alert("Monday");
// ...five more if statements
var year = new Date().getYear(); // 126 in 2026''',
        modernCode: r'''// Today
function weekdayOf(year, month1to12, day) {
  const date = new Date(Date.UTC(year, month1to12 - 1, day));
  return new Intl.DateTimeFormat(undefined, {
    weekday: 'long',
    timeZone: 'UTC',
  }).format(date);
}
result.textContent = weekdayOf(2000, 9, 15); // in-page, not alert()
const year = new Date().getFullYear();
// Coming to browsers: the Temporal API
// (check support before relying on it).''',
        whatChanged: [
          'setMonth(month) with a human month number is off by one: 9 means October. Convert once with month - 1.',
          'Starting from new Date() then setting fields can roll over: if today is the 31st, setting a 30-day month jumps ahead. Build the date in one call instead.',
          'getYear and setYear are legacy and behaved differently across old browsers. getFullYear and setFullYear are standard.',
          'Seven if statements become one Intl call (or one array lookup), and Intl also translates weekday names for any locale.',
          'prompt() values are strings and can be null when cancelled. A form with type="date" or number inputs validates input before your code runs.',
          'The newer Temporal API adds proper date-only and time-zone types. It is arriving in browsers now, so check support before using it.',
        ],
      ),
      exercises: [
        LessonExercise(
          id: 'l6_time_ex1',
          type: AssessmentType.multipleChoice,
          conceptTag: 'zero_based_months',
          learningObjective: 'Read Date month numbers correctly.',
          instructions:
              'What does new Date(Date.UTC(2026, 2, 10)).getUTCMonth() return, and which month is it?',
          options: [
            '2, which is March',
            '3, which is March',
            '2, which is February',
            '10, which is the day',
          ],
          correctOptionIndex: 0,
          wrongOptionFeedback: {
            1: 'getUTCMonth returns the same zero-based number you passed in: 2.',
            2: 'Month 2 is March because January is 0 and February is 1.',
            3: '10 is the day of the month; getUTCDate would return it.',
          },
          hints: [
            'January is month 0.',
            'Count: 0 January, 1 February, 2 …',
          ],
          explanation:
              'Date months run from 0 (January) to 11 (December). Month 2 is March.',
        ),
        LessonExercise(
          id: 'l6_time_ex2',
          type: AssessmentType.codeCompletion,
          conceptTag: 'utc_date_arithmetic',
          learningObjective:
              'Add days to a date without time-zone or month-length mistakes.',
          instructions:
              'Complete addDays(isoDate, days). isoDate looks like "2026-02-27". Return the new date in the same YYYY-MM-DD format, working in UTC.',
          starterCode:
              'function addDays(isoDate, days) {\n  // parse in UTC, add the days, return YYYY-MM-DD\n}',
          behavioralTests: [
            BehavioralTestCase(
              description: 'crosses a month end',
              assertionScript: 'return addDays("2026-02-27", 2) === "2026-03-01";',
            ),
            BehavioralTestCase(
              description: 'handles leap years and year ends',
              assertionScript:
                  'return addDays("2024-02-28", 1) === "2024-02-29" && addDays("2026-12-31", 1) === "2027-01-01";',
            ),
          ],
          hints: [
            'new Date("2026-02-27T00:00:00Z") is midnight UTC on that day.',
            'Use setUTCDate(getUTCDate() + days), then toISOString().slice(0, 10).',
          ],
          referenceSolution:
              'function addDays(isoDate, days) {\n  const date = new Date(isoDate + "T00:00:00Z");\n  date.setUTCDate(date.getUTCDate() + days);\n  return date.toISOString().slice(0, 10);\n}',
          explanation:
              'Working in UTC avoids daylight-saving shifts, and letting Date roll the day number forward handles month lengths and leap years.',
        ),
      ],
    ),
  ],
);
