import '../../domain/curriculum_models.dart';

/// Level 3, Module 5: stale-result races, cancellation, and safe recovery.
final CurriculumModule level3Module5 = CurriculumModule(
  id: 'l3_m5_races_cancellation_recovery',
  level: CurriculumLevel.level3Async,
  title: 'Module 5: Races, Cancellation & Recovery',
  description:
      'Prevent stale async results and cancel work that supports cancellation.',
  lessons: const [
    Lesson(
      id: 'l3_races_cancellation_recovery',
      contentVersion: 1,
      level: CurriculumLevel.level3Async,
      moduleId: 'l3_m5_races_cancellation_recovery',
      moduleTitle: 'Module 5: Races, Cancellation & Recovery',
      orderIndex: 19,
      title: 'The Newest Request Should Win',
      subtitle: 'Guard stale results and cancel work cooperatively',
      estimatedMinutes: 16,
      analogy: 'Imagine asking two runners to fetch the same answer. The second runner may return first, even though the first left earlier. A version ticket lets you reject an old answer. An AbortSignal is a stop message that supported work can choose to follow; it cannot rewind work that has already happened.',
      tokenDefinitions: {
        'requestVersion': 'Number binding: increases for each new request to identify which result is current.',
        'version': 'Local snapshot: records the request version captured by one async operation.',
        'AbortController': 'Browser API: creates a signal and a method that requests cancellation.',
        'signal':
            'AbortSignal: communicates cancellation to APIs that support it.',
        'abort':
            'Method: marks the signal aborted and notifies listening work.',
        'AbortError': 'Error name commonly used when a fetch or other signal-aware operation is canceled.',
        'Promise.race': 'Combinator: settles from the first input to settle; it does not cancel the other inputs.',
        'catch': 'Promise method: handles a rejection, including an expected abort, and returns a new promise.',
        'finally': 'Promise method: runs cleanup after either result.',
      },
      keyTerms: {
        'Race condition':
            'A result depends on which asynchronous operation finishes first.',
        'Stale result': 'An answer from an older request that should no longer update the current interface.',
        'Cancellation': 'A request for supported work to stop or disregard its pending result.',
        'AbortSignal': 'A browser object that notifies cooperating operations about cancellation.',
        'Cooperative cancellation': 'Cancellation that works only when the operation checks or listens to its signal.',
        'Cleanup': 'Releasing timer, listener, or request resources when work ends or is replaced.',
      },
      introduction: 'If a learner starts request A and then request B, B may finish first. If A finishes afterward, it can overwrite newer content unless the program checks whether A is still current. An AbortController can ask signal-aware work such as Fetch to stop, but cancellation is cooperative and cannot undo an effect that already happened.',
      problemSolved: 'Version guards protect which result is allowed to update the page. AbortController can also reduce unnecessary work when supported. Promise.race can select a winner, but it does not cancel the losing operation.',
      whyJsNeedsIt: 'Search boxes, route changes, filters, and repeated button actions can create overlapping requests. Stale results make an interface appear to go backward or show data for the wrong input.',
      commonMisunderstandings: [
        'Starting later does not mean finishing later; network and timer durations can vary.',
        'Promise.race settles with a winner but leaves the other input promises running unless they are canceled separately.',
        'AbortController only requests cancellation from APIs that accept and observe its signal.',
        'Aborting a fetch cannot undo data already sent to a server or stop arbitrary JavaScript that ignores the signal.',
        'A version check is still useful when an operation cannot be canceled or finishes at the same time as the abort.',
      ],
      mentalModel: MentalModelDiagram(
        title: 'Check freshness before showing a result',
        caption:
            'Cancel waste where possible; ignore old results in every case.',
        asciiOrSteps: 'new request increments version → older work may finish late → compare captured/current version → show only current result',
        connections: 'Promises from Module 3 and async/await from Module 4 carry results that can arrive in a different order than requests started.',
        steps: [
          'When new work starts, create a new version or request identity.',
          'Optionally abort the previous request if its API supports AbortSignal.',
          'When a result arrives, compare its saved version with the latest version.',
          'Ignore stale answers and keep the visible state tied to the newest request.',
        ],
      ),
      demoCode: '''let requestVersion = 0;
async function loadLabel(label, delay) {
  const version = ++requestVersion;
  await new Promise(resolve => setTimeout(resolve, delay));
  if (version !== requestVersion) return;
  console.log('show', label);
}
loadLabel('older', 30);
loadLabel('newest', 0);''',
      demoLineNotes: [
        CodeLineNote(
          lineLabel: 'Line 1',
          explanation: '`requestVersion` identifies which request is newest.',
        ),
        CodeLineNote(
          lineLabel: 'Line 2',
          explanation:
              '`loadLabel` is async and accepts a label plus a simulated wait.',
        ),
        CodeLineNote(
          lineLabel: 'Line 3',
          explanation: 'Each call saves its own version number; the later call gets the larger number.',
        ),
        CodeLineNote(
          lineLabel: 'Line 4',
          explanation: 'This local timer simulates different response times without network access.',
        ),
        CodeLineNote(
          lineLabel: 'Line 5',
          explanation: 'If a newer call started, this older call returns without displaying stale text.',
        ),
        CodeLineNote(
          lineLabel: 'Line 6',
          explanation: 'Only a call that is still current displays its label.',
        ),
        CodeLineNote(
          lineLabel: 'Line 7',
          explanation: 'This brace closes the async function.',
        ),
        CodeLineNote(
          lineLabel: 'Line 8',
          explanation:
              'The older request starts first but is given a longer delay.',
        ),
        CodeLineNote(
          lineLabel: 'Line 9',
          explanation: 'The newest request starts second and finishes first in this example.',
        ),
      ],
      demoExpectedOutput: 'show newest',
      demoWhyItOccurs: 'The second call increments requestVersion to 2 and finishes first. The first call later resumes with version 1, sees that 1 is no longer current, and returns without displaying its stale result.',
      workedExamples: [
        WorkedExample(
          title: 'race chooses a winner but leaves the other work running',
          code: '''const slow = new Promise(resolve => setTimeout(() => {
  console.log('slow work still ran');
  resolve('slow');
}, 20));
Promise.race([slow, Promise.resolve('fast')])
  .then(value => console.log('winner', value));''',
          expectedOutput: 'winner fast\nslow work still ran',
          explanation: 'The already-fulfilled promise wins the race. The timer-backed promise is not canceled and still runs its callback later.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation:
                  '`slow` represents work that will settle after a timer.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'This side effect happens even if another promise wins the race first.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation:
                  'The delayed operation eventually fulfills with slow.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'This closes the timer callback.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'race attaches to the slow promise and a promise already fulfilled with fast.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: 'The reaction displays the winner, but the slow timer continues independently.',
            ),
          ],
        ),
        WorkedExample(
          title: 'Abort a signal-aware wait and handle it',
          code: '''function waitForAbort(signal) {
  return new Promise((resolve, reject) => {
    signal.addEventListener('abort', () => reject(new DOMException('Stopped', 'AbortError')), { once: true });
  });
}
const controller = new AbortController();
waitForAbort(controller.signal)
  .catch(error => console.log(error.name));
controller.abort();''',
          expectedOutput: 'AbortError',
          explanation: 'This local mock listens to an AbortSignal. Calling abort notifies the listener, which rejects the mock promise with an AbortError that catch handles.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: '`waitForAbort` accepts a signal from the code that owns cancellation.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'The Promise executor runs immediately and installs a one-time abort listener.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'When abort is signaled, the mock rejects with the conventional AbortError name.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'This brace closes the Promise executor.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'This brace closes waitForAbort.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: '`controller` owns a signal and the method used to request cancellation.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation: '`waitForAbort` starts listening; catch is attached to handle a later rejection.',
            ),
            CodeLineNote(
              lineLabel: 'Line 8',
              explanation: 'The rejection handler displays the error name.',
            ),
            CodeLineNote(
              lineLabel: 'Line 9',
              explanation: 'This brace closes the catch callback.',
            ),
            CodeLineNote(
              lineLabel: 'Line 10',
              explanation: 'Calling abort notifies the listening mock; the promise rejection is handled by catch.',
            ),
          ],
        ),
      ],
      prediction: PredictionPrompt(
        question: 'Which result is allowed to update the page?',
        code: '''let latest = 0;
function showIfCurrent(version, value) {
  if (version === latest) console.log(value);
}
const oldVersion = ++latest;
const newVersion = ++latest;
showIfCurrent(oldVersion, 'old');
showIfCurrent(newVersion, 'new');''',
        options: ['old only', 'new only', 'old then new', 'neither'],
        correctIndex: 1,
        whyItOccurs: 'The second increment makes latest equal to newVersion. The old result fails the equality check and is ignored.',
        wrongOptionFeedback: {
          0: 'The current version has advanced after the second increment.',
          2: 'The stale version is filtered out before it can be displayed.',
          3: 'The newVersion still matches latest and is allowed to display.',
        },
      ),
      experiment: ExperimentPrompt(
        instructions: 'Start the local simulated request, then start a second one before the first finishes. Only the latest result should appear. The Cancel button demonstrates AbortSignal with local timer work; no request leaves the page.',
        starterHtml: '<button id="search" type="button">Start search</button><button id="cancel" type="button">Cancel wait</button><p id="status">Ready</p>',
        starterCss: 'body { font-family: sans-serif; padding: 16px; } button { min-height: 48px; margin-right: 8px; } #status { color: #315da8; }',
        starterJs: '''let latest = 0;
let controller;
const status = document.querySelector('#status');
document.querySelector('#search').addEventListener('click', async () => {
  const version = ++latest;
  if (controller) controller.abort();
  controller = new AbortController();
  status.textContent = 'Loading...';
  try {
    await new Promise((resolve, reject) => {
      const delay = version === 1 ? 80 : 10;
      const timer = setTimeout(resolve, delay);
      controller.signal.addEventListener('abort', () => {
        clearTimeout(timer);
        reject(new DOMException('Stopped', 'AbortError'));
      }, { once: true });
    });
    if (version !== latest) return;
    status.textContent = `Result \${version}`;
  } catch (error) {
    if (version !== latest) return;
    if (error.name === 'AbortError') status.textContent = 'Canceled';
    else status.textContent = 'Could not load';
  }
});
document.querySelector('#cancel').addEventListener('click', () => {
  if (controller) controller.abort();
});''',
        thingsToTry: [
          'Tap Start search twice quickly. The second simulated request completes first; the old one should not replace it.',
          'Tap Cancel wait and observe the AbortError path. Remove the abort listener to see why version checks still matter.',
        ],
      ),
      explanationSummary: 'Overlapping work can finish in a different order than it began. Use request identity to ignore stale results and AbortController when the operation supports cancellation. Handle expected aborts separately from unexpected errors.',
      underlyingRule: 'Cancellation is cooperative. Promise.race only selects a settlement; AbortSignal informs participating operations. A freshness check protects the UI even when old work cannot be stopped.',
      howToApplyElsewhere: 'For search and route changes, invalidate the old request, optionally abort it, and compare its saved ID before updating state. Always clean up listeners and timers, and do not show cancellation as an application failure.',
      exercises: [
        LessonExercise(
          id: 'l3_races_ex1',
          type: AssessmentType.multipleChoice,
          conceptTag: 'race_stale_results',
          learningObjective: 'Explain why a slow older result should not overwrite a newer one.',
          instructions: 'A search for "a" starts first, then a search for "ada" starts. The first request finishes last. What should the UI do?',
          options: [
            'Ignore the older result using a current request ID or version.',
            'Always show the result that finishes last.',
            'Assume the later request must finish later.',
            'Use Promise.race and assume it cancels the losing request.',
          ],
          correctOptionIndex: 0,
          wrongOptionFeedback: {
            1: 'The slow older result may be stale even though it finishes last.',
            2: 'Asynchronous duration can vary, so start order does not guarantee finish order.',
            3: 'Promise.race does not cancel its other input operations.',
          },
          hints: [
            'Keep an ID for the latest request.',
            'Compare a result’s saved ID to the latest ID before rendering it.',
          ],
          explanation: 'Only the result whose request identity is still current should update the page. Older work may be ignored or canceled if supported.',
        ),
        LessonExercise(
          id: 'l3_races_ex2',
          type: AssessmentType.codeCompletion,
          conceptTag: 'request_version_guard',
          learningObjective:
              'Write a simple freshness check for an async result.',
          instructions: 'Complete `isCurrent(version, latest)` so it returns true only when both request versions match.',
          starterCode: 'function isCurrent(version, latest) {\n  // compare the saved and current versions\n}',
          behavioralTests: [
            BehavioralTestCase(
              description: 'accepts the latest result',
              assertionScript: 'return isCurrent(3, 3) === true;',
            ),
            BehavioralTestCase(
              description: 'rejects an older result',
              assertionScript: 'return isCurrent(2, 3) === false;',
            ),
          ],
          hints: [
            'The function should return a Boolean.',
            'Compare version and latest with strict equality.',
          ],
          referenceSolution: 'function isCurrent(version, latest) {\n  return version === latest;\n}',
          explanation: 'The equality guard allows the current request to update the interface and filters out older responses.',
        ),
      ],
    ),
  ],
);
