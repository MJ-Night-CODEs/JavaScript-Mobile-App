import '../../domain/curriculum_models.dart';

/// Level 8, Module 2: date arithmetic with Day.js beside Date and Intl.
///
/// Book connection: Chapter 7 (date and time), with month-name arrays and
/// year fixes by hand. Modernized with an immutable date library and the
/// built-in Intl formatters.
final CurriculumModule level8Module2 = CurriculumModule(
  id: 'l8_m2_dates_dayjs',
  level: CurriculumLevel.level8Frameworks,
  title: 'Module 2: Dates with Day.js',
  description:
      'Date arithmetic that cannot surprise you, and formatting for people.',
  lessons: const [
    Lesson(
      id: 'l8_dates_dayjs',
      contentVersion: 1,
      level: CurriculumLevel.level8Frameworks,
      moduleId: 'l8_m2_dates_dayjs',
      moduleTitle: 'Module 2: Dates with Day.js',
      orderIndex: 36,
      title: 'Dates Without Surprises: Day.js',
      subtitle: 'Immutable dates, adding and comparing, formatting, plugins, and the built-in Intl',
      estimatedMinutes: 22,
      prerequisiteLessonIds: ['l8_using_libraries', 'l6_time_urls_navigation'],
      analogy: 'A Date object is a whiteboard: anyone holding it can wipe it and write a new date, and everyone else looking at it sees the change. A Day.js date is a printed card. To get a different date you print a new card; the old one never changes, so nobody is surprised.',
      tokenDefinitions: {
        'dayjs()': 'Creates a Day.js date: from text such as "2026-03-30", or now when given nothing.',
        'add': 'Returns a new date moved forward by an amount and unit, such as 14 and "day".',
        'subtract': 'Returns a new date moved back.',
        'format': 'Turns a date into text using tokens such as D, MMM, YYYY and dddd.',
        'diff': 'The difference between two dates in a unit, such as days.',
        'endOf': 'A new date at the end of a unit, such as the last moment of the month.',
        'isBefore': 'Whether one date comes before another.',
        'day()': 'The day of the week, 0 for Sunday to 6 for Saturday.',
        'dayjs.extend': 'Adds a plugin’s features to Day.js.',
        'from': 'With the relativeTime plugin: describes a date relative to another, such as “3 days ago”.',
        'setMonth': 'A Date method that changes the date in place, rolling over if the day does not exist.',
        'Intl.RelativeTimeFormat': 'The built-in formatter for phrases such as “yesterday” and “in 3 days”.',
        'Intl.DateTimeFormat':
            'The built-in formatter for dates in any language.',
        'immutable':
            'Cannot be changed after it is made; changes produce a new value.',
      },
      keyTerms: {
        'Immutable date': 'A date value that never changes; every operation returns a new one.',
        'Date arithmetic': 'Adding, subtracting and comparing dates, such as finding a due date.',
        'Format tokens': 'Letters in a pattern that stand for parts of a date, such as YYYY for the year.',
        'Plugin': 'Optional code that adds features to a library, loaded only if needed.',
      },
      introduction: 'Level 6 used JavaScript’s Date and Intl. Date works, but it is easy to misuse: its methods change the object in place, months count from 0, and adding a month to 31 January rolls into March. Day.js is a small library, about 7 KB, that wraps dates in immutable objects with clear methods for adding, comparing and formatting. This lesson uses it beside the built-in Intl formatters, which are often all you need for display.',
      problemSolved: 'Bugs where a shared date changes unexpectedly, off-by-one months, rollover into the wrong month, and long hand-written code for things such as “in 14 days” or “3 days ago”.',
      whyJsNeedsIt: 'Dates appear in almost every app: due dates, bookings, reminders, timestamps. Date has been part of JavaScript since 1995 with the same awkward design. A new built-in, Temporal, is arriving in browsers to fix it; until it is everywhere, small libraries such as Day.js are the usual choice.',
      commonMisunderstandings: [
        'date.add(7, "day") does not change date. It returns a new date, which you must keep.',
        'Day.js months in format are human: MMM is “Mar”. Date’s getMonth() still counts from 0.',
        'Adding a month to 31 January gives 28 February in Day.js, but 3 March with Date’s setMonth.',
        'A library is not needed just to display a date: Intl.DateTimeFormat does that, in any language.',
        'Plugins are not loaded automatically. relativeTime needs its own file and dayjs.extend.',
        'dayjs("2026-03-30") means local midnight. Times across time zones need the utc and timezone plugins, or a server.',
      ],
      mentalModel: MentalModelDiagram(
        title: 'Every change makes a new date',
        caption: 'Operations return new values; the original stays as it was.',
        asciiOrSteps: "start = dayjs('2026-03-30') ──add(14, 'day')──▶ due  (a new date)\n   │                                              │\n   └ still 30 March                               └ 13 April\nformat ─▶ text for people     diff ─▶ a number     isBefore ─▶ true/false",
        connections: 'Level 6 Module 2 covered Date, time zones and Intl. Level 1 Module 2 showed the difference between changing a value and replacing it, which is exactly the difference between Date and Day.js.',
        steps: [
          'Create a date from text, or now.',
          'Move it with add or subtract; each returns a new date.',
          'Compare with diff, isBefore and isAfter.',
          'Turn it into text with format, or with the built-in Intl formatters.',
        ],
      ),
      demoCode: r'''const start = dayjs('2026-03-30');
const due = start.add(14, 'day');
console.log(start.format('D MMM YYYY'));
console.log(due.format('dddd D MMMM'));
console.log(due.diff(start, 'day'));
console.log(start.endOf('month').format('YYYY-MM-DD'));
console.log(start.isBefore(due));''',
      demoLineNotes: [
        CodeLineNote(
          lineLabel: 'Line 1',
          explanation: 'dayjs was defined by vendor/dayjs.js. This is 30 March 2026, local time.',
        ),
        CodeLineNote(
          lineLabel: 'Line 2',
          explanation: 'A new date 14 days later; start is not changed.',
        ),
        CodeLineNote(
          lineLabel: 'Line 3',
          explanation:
              'Tokens: D is the day, MMM the short month, YYYY the year.',
        ),
        CodeLineNote(
          lineLabel: 'Line 4',
          explanation: 'dddd is the weekday name, MMMM the full month.',
        ),
        CodeLineNote(
          lineLabel: 'Line 5',
          explanation: 'The difference in whole days.',
        ),
        CodeLineNote(
          lineLabel: 'Line 6',
          explanation: 'The last day of the start’s month.',
        ),
        CodeLineNote(lineLabel: 'Line 7', explanation: 'Compares two dates.'),
      ],
      demoExpectedOutput: '30 Mar 2026\nMonday 13 April\n14\n2026-03-31\ntrue',
      demoWhyItOccurs: 'add returned a new date, so start still prints 30 March after due was made. format replaces each token with part of the date, diff counts whole days between the two, and endOf("month") jumps to the month’s last day.',
      workedExamples: [
        WorkedExample(
          title: 'Rollover and changing in place',
          code: r'''const date = new Date(2026, 0, 31);
date.setMonth(1);
console.log(date.getMonth() + 1, date.getDate());
const jan31 = dayjs('2026-01-31');
const feb = jan31.add(1, 'month');
console.log(feb.format('YYYY-MM-DD'));
console.log(jan31.format('YYYY-MM-DD'));''',
          expectedOutput: '3 3\n2026-02-28\n2026-01-31',
          explanation: 'There is no 31 February, so Date rolls over into March: 31 days after 1 February is 3 March. It also changed date itself. Day.js keeps the day within the new month, giving 28 February, and jan31 is untouched.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: '31 January: Date counts months from 0.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'Asks for February, changing date in place.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'It became 3 March (the 3rd month, day 3).',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'The same day with Day.js.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'One month later, as a new date.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: 'Clamped to the last day of February.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation: 'The original has not moved.',
            ),
          ],
        ),
        WorkedExample(
          title: 'A plugin, and the built-in alternative',
          code: r'''dayjs.extend(dayjs_plugin_relativeTime);
const posted = dayjs('2026-01-01');
const today = dayjs('2026-01-04');
console.log(posted.from(today));
const words = new Intl.RelativeTimeFormat('en', { numeric: 'auto' });
console.log(words.format(-today.diff(posted, 'day'), 'day'));
console.log(words.format(-1, 'day'));''',
          expectedOutput: '3 days ago\n3 days ago\nyesterday',
          explanation: 'Day.js keeps its core small; extra features such as relative times come as plugins, each its own file, added with dayjs.extend. The browser’s own Intl.RelativeTimeFormat writes the same phrases, in any language, and with numeric: "auto" it says “yesterday” instead of “1 day ago”.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation:
                  'Adds the plugin loaded by vendor/dayjs-relative-time.js.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'When something was posted.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'A fixed “today”, so the output never changes.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'The plugin’s wording.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'A built-in formatter for English.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: 'Minus 3 days, worked out with diff.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation: 'numeric: "auto" uses words such as yesterday.',
            ),
          ],
        ),
      ],
      prediction: PredictionPrompt(
        question: 'b is made from a. What prints?',
        code: r'''const a = dayjs('2026-05-10');
const b = a.add(1, 'day');
console.log(a.format('D'), b.format('D'));''',
        options: ['10 11', '11 11', '10 10', '11 12'],
        correctIndex: 0,
        whyItOccurs: 'Day.js dates are immutable. add returns a new date for the 11th and leaves a on the 10th.',
        wrongOptionFeedback: {
          1: 'That is what happens with Date’s set methods, which change the object. Day.js does not.',
          2: 'b is the new date returned by add, so it is the 11th.',
          3: 'add runs once, on a, and a itself never changes.',
        },
      ),
      experiment: ExperimentPrompt(
        instructions: 'A library due-date calculator using Day.js and its relativeTime plugin, both from the app’s offline copies, beside the built-in Intl formatters. Change the date and the number of days.',
        starterHtml: r'''<h1>When is it due?</h1>
<label>Borrowed on <input id="from" type="date" value="2026-03-30"></label>
<label>Days <input id="days" type="number" value="14" min="0" max="365"></label>
<p id="due" role="status"></p>
<p id="intl"></p>
<script src="vendor/dayjs.js"></script>
<script src="vendor/dayjs-relative-time.js"></script>''',
        starterCss: r'''body { font: 16px sans-serif; padding: 12px; }
label { display: block; margin: 8px 0; }
input { font: inherit; }''',
        starterJs: r'''dayjs.extend(dayjs_plugin_relativeTime);
const $ = (selector) => document.querySelector(selector);

function update() {
  const borrowed = dayjs($('#from').value);
  const days = Number($('#days').value);
  if (!borrowed.isValid() || Number.isNaN(days)) return;
  const due = borrowed.add(days, 'day');
  const weekend = due.day() === 0 || due.day() === 6;
  $('#due').textContent = `Due ${due.format('dddd D MMMM YYYY')} (${due.fromNow()})` + (weekend ? ', a weekend' : '');
  // The same date, formatted by the browser instead of the library:
  $('#intl').textContent = 'Intl: ' + new Intl.DateTimeFormat('fr', { dateStyle: 'full' }).format(due.toDate());
  console.log('borrowed is still', borrowed.format('YYYY-MM-DD'));
}
$('#from').addEventListener('input', update);
$('#days').addEventListener('input', update);
update();''',
        thingsToTry: [
          'Change the number of days. The Console shows that borrowed never changes: each add made a new date.',
          'Pick 31 January and set Days to 0, then change the code to add(1, \'month\'). Due is 28 February, not 3 March.',
          'Change \'fr\' to \'rw\', \'sw\' or \'ja\'. Intl formats the date in that language with no extra files.',
          'Remove the relativeTime script tag. fromNow is not a function: plugins add features only when loaded.',
          'Make due-dates that fall on a weekend move to the next Monday, using due.day().',
        ],
      ),
      explanationSummary: 'Day.js wraps dates in immutable objects: add, subtract, startOf and endOf return new dates, diff and isBefore compare them, and format turns them into text. Plugins add optional features. For display alone, the built-in Intl formatters are often enough.',
      underlyingRule: 'A Day.js object stores a Date internally and never changes it; every operation copies it first. Adding months clamps the day to the end of the shorter month instead of rolling over. Format tokens are replaced by parts of the date in the current locale, English by default.',
      howToApplyElsewhere: 'Treat dates as values: never change a date that other code might hold. Keep dates as ISO text such as 2026-03-30 when storing or sending them, and turn them into words only for display, with Intl or the library’s format. Watch for Temporal, the new built-in date API, which will replace most uses of Date and date libraries.',
      legacyComparison: LegacyComparison(
        bookChapter: 'Chapter 7, Working with Date and Time',
        legacyCode: r'''// Book-era style (paraphrased)
var months = new Array("January", "February", "March" /* ... */);
var now = new Date();
var year = now.getYear(); // 126 in 2026 in some browsers
if (year < 1000) year = year + 1900;
document.write(months[now.getMonth()] + " " +
  now.getDate() + ", " + year);''',
        modernCode: r'''// Display: built in, in any language
new Intl.DateTimeFormat('en', { dateStyle: 'long' })
  .format(new Date());

// Arithmetic: an immutable library
const due = dayjs().add(14, 'day');
due.format('D MMMM YYYY');''',
        whatChanged: [
          'getYear returned different things in different browsers; getFullYear and libraries removed the guesswork.',
          'Month-name arrays only worked in one language. Intl knows the names in every language the device supports.',
          'document.write is gone; the text goes into an element with textContent.',
          'Adding days by hand meant counting milliseconds and fighting month lengths. add(14, \'day\') states the intent.',
          'Immutable dates prevent a whole class of bugs where one part of the page changed another part’s date.',
        ],
      ),
      exercises: [
        LessonExercise(
          id: 'l8_dates_ex1',
          type: AssessmentType.multipleChoice,
          conceptTag: 'immutable_dates',
          learningObjective: 'Explain why Day.js returns new dates.',
          instructions: 'Why does dayjs(...).add(1, "day") return a new object instead of changing the one it was called on?',
          options: [
            'So a date that other code holds can never change unexpectedly',
            'Because changing a date in place would be too slow',
            'It does change the original; the result is only a copy',
            'Because JavaScript does not allow objects to be changed',
          ],
          correctOptionIndex: 0,
          wrongOptionFeedback: {
            1: 'Speed is not the reason; making a new small object is cheap.',
            2: 'Print the original after add: it is unchanged.',
            3: 'Objects can be changed; Date’s own set methods do exactly that.',
          },
          hints: [
            'Think of the whiteboard and the printed card.',
            'What happened to date in the first worked example?',
          ],
          explanation: 'Immutability means sharing a date is safe. With Date, passing a date to a function that calls setDate changes it for everyone who holds it.',
        ),
        LessonExercise(
          id: 'l8_dates_ex2',
          type: AssessmentType.codeCompletion,
          conceptTag: 'date_arithmetic',
          learningObjective: 'Add working days with a date library.',
          instructions: "Day.js is loaded. Complete addWorkingDays(iso, n): starting from the date iso (such as '2026-03-27'), move forward n days that are not Saturday or Sunday, and return the result as 'YYYY-MM-DD'.",
          starterCode: "function addWorkingDays(iso, n) {\n  // move forward n weekdays, skipping Saturday (6) and Sunday (0)\n}",
          page: ExercisePage(
            html:
                '<div id="app"></div>\n<script src="vendor/dayjs.js"></script>',
          ),
          behavioralTests: [
            BehavioralTestCase(
              description: 'Friday plus one working day is Monday',
              assertionScript:
                  "return addWorkingDays('2026-03-27', 1) === '2026-03-30';",
            ),
            BehavioralTestCase(
              description: 'Monday plus five working days is the next Monday',
              assertionScript:
                  "return addWorkingDays('2026-03-30', 5) === '2026-04-06';",
            ),
            BehavioralTestCase(
              description: 'zero days is the same date',
              assertionScript:
                  "return addWorkingDays('2026-03-30', 0) === '2026-03-30';",
            ),
          ],
          hints: [
            "Keep a variable date = dayjs(iso), and replace it with date.add(1, 'day') in a loop.",
            'Count a day only when date.day() is neither 0 nor 6.',
          ],
          referenceSolution: "function addWorkingDays(iso, n) {\n  let date = dayjs(iso);\n  let added = 0;\n  while (added < n) {\n    date = date.add(1, 'day');\n    const day = date.day();\n    if (day !== 0 && day !== 6) added++;\n  }\n  return date.format('YYYY-MM-DD');\n}",
          explanation: 'Because add returns a new date, the loop reassigns date each time. day() tells the weekday, and format gives the stored form. The same idea with Date would need setDate and care with month ends.',
        ),
        LessonExercise(
          id: 'l8_dates_ex3',
          type: AssessmentType.debugging,
          conceptTag: 'keep_the_result',
          learningObjective: 'Keep the new date a library returns.',
          instructions: "reminderDate(iso) should return the date one week earlier, such as '8 Jun' for '2026-06-15'. It returns the same date. Fix it.",
          starterCode: "function reminderDate(iso) {\n  const date = dayjs(iso);\n  date.subtract(7, 'day');\n  return date.format('D MMM');\n}",
          page: ExercisePage(
            html:
                '<div id="app"></div>\n<script src="vendor/dayjs.js"></script>',
          ),
          behavioralTests: [
            BehavioralTestCase(
              description: "'2026-06-15' gives '8 Jun'",
              assertionScript: "return reminderDate('2026-06-15') === '8 Jun';",
            ),
            BehavioralTestCase(
              description: "'2026-03-03' gives '24 Feb'",
              assertionScript:
                  "return reminderDate('2026-03-03') === '24 Feb';",
            ),
          ],
          hints: [
            'subtract does not change date. What does it return?',
            'Keep the result: const reminder = date.subtract(7, \'day\');',
          ],
          referenceSolution: "function reminderDate(iso) {\n  const reminder = dayjs(iso).subtract(7, 'day');\n  return reminder.format('D MMM');\n}",
          explanation: 'The result of subtract was thrown away. With immutable values, every operation’s result must be kept, or chained straight into the next call.',
        ),
      ],
    ),
  ],
);
