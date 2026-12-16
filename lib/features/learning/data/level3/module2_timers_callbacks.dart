import '../../domain/curriculum_models.dart';

/// Level 3, Module 2: browser timers, callbacks, repetition, and cleanup.
final CurriculumModule level3Module2 = CurriculumModule(
  id: 'l3_m2_timers_callbacks',
  level: CurriculumLevel.level3Async,
  title: 'Module 2: Timers & Callbacks',
  description: 'Schedule later work, repeat it carefully, and clean up timers.',
  lessons: const [
    Lesson(
      id: 'l3_timers_callbacks',
      contentVersion: 2,
      level: CurriculumLevel.level3Async,
      moduleId: 'l3_m2_timers_callbacks',
      moduleTitle: 'Module 2: Timers & Callbacks',
      orderIndex: 16,
      title: 'A Timer Schedules a Callback',
      subtitle: 'Use one-shot and repeating timers without trusting the clock',
      estimatedMinutes: 14,
      analogy: 'A timer is like putting a reminder in a queue. The reminder cannot interrupt the current task, and its time is an earliest request, not an appointment guaranteed to happen on the exact millisecond. An interval repeats reminders until you cancel it.',
      tokenDefinitions: {
        'setTimeout':
            'Browser method: schedules one callback for a later timer task.',
        'clearTimeout':
            'Browser method: cancels a timeout that has not fired yet.',
        'setInterval': 'Browser method: schedules a callback repeatedly until it is canceled.',
        'clearInterval': 'Browser method: stops future firings of an interval.',
        'delay': 'Number argument: requested minimum wait in milliseconds, subject to browser scheduling and clamping.',
        'timerId':
            'Return value: identifies a scheduled timer so it can be canceled.',
        'callback': 'Function value: code the browser calls when a timer is ready to run.',
        'performance.now': 'Browser clock: provides a monotonic timestamp for measuring elapsed time.',
      },
      keyTerms: {
        'Timer task': 'A later task that invokes a callback after a timer becomes eligible.',
        'Delay': 'A requested minimum wait; other work can make the callback run later.',
        'Interval':
            'A repeating timer that continues until clearInterval is called.',
        'Cancellation':
            'Stopping a timer callback that has not started running.',
        'Drift': 'The gap between ideal and actual timing caused by scheduling and work.',
      },
      introduction: 'setTimeout asks the browser to run one callback later. setInterval asks it to repeat a callback. Both callbacks run as later tasks, after the current JavaScript has finished and microtasks have been handled. A busy page, browser throttling, or long-running work can delay them beyond the requested time.',
      problemSolved: 'Timers let a page schedule delayed feedback or periodic work without stopping the current script. Saving each timer ID makes it possible to cancel work when it is no longer needed.',
      whyJsNeedsIt: 'Interfaces often need a short delay, a countdown, or a repeating update. Correct timer use prevents callbacks from continuing after a component or task is finished.',
      commonMisunderstandings: [
        'A delay of zero does not make the callback synchronous or guarantee it runs immediately.',
        'Timer callbacks can run later than their requested delay; they do not promise a precise deadline.',
        'An interval can be delayed by a busy event loop and should be cleared when no longer needed.',
        'clearTimeout and clearInterval cancel pending firings; they cannot stop a callback that is already running.',
        'For elapsed-time measurements use a monotonic clock such as performance.now, not the number of timer firings.',
      ],
      mentalModel: MentalModelDiagram(
        title: 'Wait, become eligible, then run as a task',
        caption: 'A delay makes a callback eligible; the event loop decides when it can run.',
        asciiOrSteps: 'schedule callback → wait at least requested delay → timer becomes eligible → later task runs callback',
        connections: 'Module 1 showed that a timer task waits until the current script and its microtasks finish.',
        steps: [
          'Call setTimeout or setInterval with a callback and delay.',
          'The browser tracks time while JavaScript continues with other work.',
          'When eligible, the callback waits for the event loop to select its timer task.',
          'Use the returned ID to cancel any future firing that is no longer useful.',
        ],
      ),
      demoCode: '''let count = 0;
const timerId = setInterval(() => {
  count += 1;
  console.log('tick', count);
  if (count === 3) {
    clearInterval(timerId);
    console.log('stopped');
  }
}, 10);''',
      demoLineNotes: [
        CodeLineNote(
          lineLabel: 'Line 1',
          explanation: '`count` tracks how many times the callback has run.',
        ),
        CodeLineNote(
          lineLabel: 'Line 2',
          explanation: 'The browser schedules the callback repeatedly; timerId stores the cancellation handle.',
        ),
        CodeLineNote(
          lineLabel: 'Line 3',
          explanation: 'Each callback task increases the count by one.',
        ),
        CodeLineNote(
          lineLabel: 'Line 4',
          explanation: 'The current count is displayed on each firing.',
        ),
        CodeLineNote(
          lineLabel: 'Line 5',
          explanation: 'The callback checks whether this is the third firing.',
        ),
        CodeLineNote(
          lineLabel: 'Line 6',
          explanation: '`clearInterval` prevents later firings; it cannot interrupt this callback.',
        ),
        CodeLineNote(
          lineLabel: 'Line 7',
          explanation:
              'This message confirms that future repetitions were canceled.',
        ),
        CodeLineNote(
          lineLabel: 'Line 8',
          explanation: 'The brace ends the if block.',
        ),
        CodeLineNote(
          lineLabel: 'Line 9',
          explanation: 'The callback and setInterval call end. No exact 10-millisecond cadence is promised.',
        ),
      ],
      demoExpectedOutput: 'tick 1\ntick 2\ntick 3\nstopped',
      demoWhyItOccurs: 'The interval callback runs three times in order. On the third run it clears the repeating timer, so there is no fourth tick. The requested delay controls eligibility, not an exact wall-clock schedule.',
      workedExamples: [
        WorkedExample(
          title: 'A timeout waits until after synchronous work',
          code: '''console.log('now');
setTimeout(() => console.log('later'), 0);
console.log('still now');''',
          expectedOutput: 'now\nstill now\nlater',
          explanation: 'The timeout callback is scheduled for a later task. Both current statements finish before that task can run.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'This synchronous statement displays first.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'The browser schedules a timer callback; zero is not a synchronous call.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation:
                  'The current script continues before the timer task.',
            ),
          ],
        ),
        WorkedExample(
          title: 'Cancel a timeout before it fires',
          code: '''const unwanted = setTimeout(() => console.log('skip'), 40);
clearTimeout(unwanted);
setTimeout(() => console.log('keep'), 0);''',
          expectedOutput: 'keep',
          explanation: 'The first callback is canceled before it becomes runnable. The second timeout remains scheduled and displays keep.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation:
                  'The first timeout is scheduled and its ID is saved.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'clearTimeout cancels that pending callback.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'A separate timeout schedules the callback that will display keep.',
            ),
          ],
        ),
      ],
      prediction: PredictionPrompt(
        question: 'Which callback runs, and in what order?',
        code: '''setTimeout(() => console.log('first'), 0);
setTimeout(() => console.log('second'), 0);
console.log('script');''',
        options: [
          'first, second, script',
          'script, second, first',
          'script, first, second',
          'first, script, second',
        ],
        correctIndex: 2,
        whyItOccurs: 'The script logs before timer callbacks. These two timers are registered in order in the same script, so their callbacks run first then second.',
        wrongOptionFeedback: {
          0: 'The current script task finishes before either timer task runs.',
          1: 'The timers were registered first then second, not in reverse order.',
          3: 'A timer does not interrupt the active script between statements.',
        },
      ),
      experiment: ExperimentPrompt(
        instructions: 'Tap the button. It schedules a timeout and returns control immediately. Change the delay and compare eligibility with the time the browser actually runs it.',
        starterHtml: '<button id="start" type="button">Start one timer</button><p id="status">Ready</p>',
        starterCss: 'body { font-family: sans-serif; padding: 16px; } button { min-height: 48px; } #status { color: #3759b5; }',
        starterJs: '''const button = document.querySelector('#start');
const status = document.querySelector('#status');
button.addEventListener('click', () => {
  status.textContent = 'Waiting...';
  console.log('click handler finished');
  setTimeout(() => {
    status.textContent = 'Timer finished';
    console.log('timer callback');
  }, 100);
});''',
        thingsToTry: [
          'Schedule two timeouts and cancel one before it becomes eligible.',
          'Change the button to start an interval and add a stop button that calls clearInterval.',
        ],
      ),
      explanationSummary: 'Timers schedule callback tasks. Delays are minimum waits rather than precise appointments. Save timer IDs and cancel future work when it is no longer needed.',
      underlyingRule: 'A timer callback becomes eligible after its delay, then waits until the browser event loop can run its task. Intervals repeat until cleared, and neither timeout nor interval cancellation stops code already executing.',
      legacyComparison: LegacyComparison(
        bookChapter: 'Chapter 7, Setting Timeout',
        legacyCode: r'''// Book-era style (paraphrased)
// <INPUT TYPE="button" VALUE="Remind me"
//   onClick="timerID = setTimeout('showReminder()', 5000)">
function showReminder() {
  alert("5 seconds have passed.");
}''',
        modernCode: r'''// Today
const button = document.querySelector('#remind');
const status = document.querySelector('#status');
let timerId = null;
button.addEventListener('click', () => {
  clearTimeout(timerId); // a second tap restarts instead of stacking
  status.textContent = 'Reminder set for 5 seconds…';
  timerId = setTimeout(() => {
    status.textContent = '5 seconds have passed.';
  }, 5000);
});''',
        whatChanged: [
          'Passing a string to setTimeout makes the browser evaluate text as code, like eval. Strict Content Security Policies, including this lab’s, block it. Pass a function.',
          'Keeping the timer id lets you cancel or restart it. Without clearTimeout, repeated taps stack up several reminders.',
          'The global timerID variable came from an inline onClick attribute. addEventListener keeps behavior in JavaScript and scoped.',
          'alert() blocks the page when the timer fires. Writing to a role="status" element announces the message without freezing anything.',
        ],
      ),
      howToApplyElsewhere: 'Keep timer callbacks short, clean up repeating timers, and use timestamps to measure elapsed time. Avoid using repeated intervals as a precise clock or animation system.',
      exercises: [
        LessonExercise(
          id: 'l3_timers_ex1',
          type: AssessmentType.multipleChoice,
          conceptTag: 'timer_delay',
          learningObjective: 'Interpret a timer delay correctly.',
          instructions:
              'What does `setTimeout(work, 0)` promise about when work runs?',
          options: [
            'It becomes eligible as soon as possible, but runs in a later task.',
            'It interrupts the next line immediately.',
            'It runs exactly zero milliseconds later.',
            'It runs before promise reactions.',
          ],
          correctOptionIndex: 0,
          wrongOptionFeedback: {
            1: 'Timer callbacks do not interrupt current synchronous JavaScript.',
            2: 'The delay is a minimum request, not a precise schedule.',
            3: 'Pending microtasks are drained before the next timer task.',
          },
          hints: [
            'The callback is scheduled rather than directly called.',
            'A zero delay still waits for the current work and microtask checkpoint.',
          ],
          explanation: 'A zero delay requests the earliest timer eligibility allowed by the browser; the callback still waits for a later task turn.',
        ),
        LessonExercise(
          id: 'l3_timers_ex2',
          type: AssessmentType.codeCompletion,
          conceptTag: 'timer_callback_registration',
          learningObjective:
              'Pass a callback and delay to an injected scheduler.',
          instructions: 'Complete `scheduleLater(schedule, callback)` so it calls the scheduler with the callback and a 20-millisecond delay, returning the scheduler result.',
          starterCode: 'function scheduleLater(schedule, callback) {\n  // call schedule with the callback and delay\n}',
          behavioralTests: [
            BehavioralTestCase(
              description: 'forwards callback and requested delay',
              assertionScript: 'let seen; const result = scheduleLater((callback, delay) => { seen = [callback, delay]; return "timer"; }, () => {}); return result === "timer" && seen[1] === 20 && typeof seen[0] === "function";',
            ),
          ],
          hints: [
            'Call schedule instead of calling callback yourself.',
            'Return the value from schedule(callback, 20).',
          ],
          referenceSolution: 'function scheduleLater(schedule, callback) {\n  return schedule(callback, 20);\n}',
          explanation: 'The scheduler receives the callback as a value and the requested delay. The wrapper returns whatever timer handle the scheduler provides.',
        ),
      ],
    ),
  ],
);
