import '../../domain/curriculum_models.dart';

/// Level 3, Module 4: async functions, await, and offline data-loading flows.
final CurriculumModule level3Module4 = CurriculumModule(
  id: 'l3_m4_async_data_loading',
  level: CurriculumLevel.level3Async,
  title: 'Module 4: async/await and Data Loading',
  description: 'Write promise-based flows in readable steps and handle loading failures.',
  lessons: const [
    Lesson(
      id: 'l3_async_await_data_loading',
      contentVersion: 1,
      level: CurriculumLevel.level3Async,
      moduleId: 'l3_m4_async_data_loading',
      moduleTitle: 'Module 4: async/await and Data Loading',
      orderIndex: 18,
      title: 'Wait for a Result Without Blocking the Page',
      subtitle: 'Use async functions, await, and clear loading states',
      estimatedMinutes: 16,
      analogy: 'An async function is like leaving a bookmark in a recipe while an oven timer runs. At await, that function pauses its own steps, lets other browser work continue, then resumes at the bookmark when the promise settles.',
      tokenDefinitions: {
        'async': 'Keyword: makes a function return a Promise, even when it returns a plain value.',
        'await': 'Keyword: pauses this async function until a promise settles, then gives its fulfillment value or throws its rejection.',
        'response':
            'Binding: stores a mock response object returned asynchronously.',
        'response.ok': 'Boolean property: indicates whether an HTTP response status is in the successful range.',
        'response.json': 'Method: reads and parses the response body as JSON, returning a Promise.',
        'try': 'Block: contains awaited work that may throw or reject.',
        'catch':
            'Block: handles a thrown or rejected error in this async flow.',
        'fetchData': 'Parameter: injected async function supplying a response, so this example can run offline.',
        'Promise.all': 'Method: waits for multiple promises and preserves their input order in the result array.',
      },
      keyTerms: {
        'async function': 'A function whose call always returns a Promise.',
        'await': 'An expression that resumes an async function after a promise settles.',
        'Loading state': 'UI feedback shown while a result is not ready yet.',
        'HTTP error response': 'A completed response whose status is unsuccessful; fetch itself may still fulfill.',
        'Network failure': 'A failure to complete the request, commonly delivered as a rejected promise.',
      },
      introduction: 'async and await are syntax for working with Promises. Calling an async function starts its synchronous part and gives back a Promise. At await, that function yields while its promise is pending, then continues with the value or throws the rejection into the surrounding try/catch. The page can update a loading message while this happens.',
      problemSolved: 'Several promise steps can be hard to read when every step is a nested callback. async/await makes a sequence easier to follow while preserving promise behavior and error handling.',
      whyJsNeedsIt: 'Data often arrives after the page has started. An explicit loading/success/error flow keeps the interface responsive and tells the learner what happened.',
      commonMisunderstandings: [
        'Calling an async function returns a Promise, not its eventual plain value.',
        'await pauses only the current async function, not the browser thread or the whole page.',
        'fetch commonly fulfills for HTTP statuses such as 404; check response.ok yourself.',
        'JSON parsing with response.json is asynchronous and must also be awaited.',
        'A local mock is a useful way to teach control flow offline, but it is not a real network test.',
      ],
      mentalModel: MentalModelDiagram(
        title: 'Start, yield, resume, and update the UI',
        caption: 'await suspends one async function while other browser work can proceed.',
        asciiOrSteps: 'show loading → call async work → await Promise → resume with value/error → show result or fallback',
        connections: 'Promise states and rejection handling from the previous module explain what await receives.',
        steps: [
          'Set the interface to a clear loading state before starting the request.',
          'Call an async function; it immediately returns a Promise to its caller.',
          'At await, let the browser run other work while the promise is pending.',
          'On fulfillment, continue with data; on rejection, go to catch and show an error state.',
        ],
      ),
      demoCode: '''function mockFetch() {
  return Promise.resolve({
    ok: true,
    json: () => Promise.resolve({ name: 'Mina' }),
  });
}
async function loadName() {
  const response = await mockFetch();
  if (!response.ok) throw new Error('Request failed');
  const data = await response.json();
  return data.name;
}
loadName().then(name => console.log('loaded', name));
console.log('loading');''',
      demoLineNotes: [
        CodeLineNote(
          lineLabel: 'Line 1',
          explanation: '`mockFetch` is a local stand-in, so running this lesson needs no network.',
        ),
        CodeLineNote(
          lineLabel: 'Line 2',
          explanation: 'The function returns an already-fulfilled Promise of a response-shaped object.',
        ),
        CodeLineNote(
          lineLabel: 'Line 3',
          explanation:
              '`ok` says this mock response represents a successful status.',
        ),
        CodeLineNote(
          lineLabel: 'Line 4',
          explanation: 'The mock JSON method also returns a Promise, like real body parsing.',
        ),
        CodeLineNote(
          lineLabel: 'Line 5',
          explanation: 'The closing brace ends the response object, then the parentheses finish Promise.resolve.',
        ),
        CodeLineNote(
          lineLabel: 'Line 6',
          explanation: 'This brace ends mockFetch, which returns the local mock response.',
        ),
        CodeLineNote(
          lineLabel: 'Line 7',
          explanation:
              '`loadName` is async, so every call to it returns a Promise.',
        ),
        CodeLineNote(
          lineLabel: 'Line 8',
          explanation: 'await pauses this function until mockFetch fulfills, then stores the response value.',
        ),
        CodeLineNote(
          lineLabel: 'Line 9',
          explanation: 'Fetch-like code must check unsuccessful HTTP status values explicitly.',
        ),
        CodeLineNote(
          lineLabel: 'Line 10',
          explanation: 'The second await waits for the body parsing Promise and stores its JSON value.',
        ),
        CodeLineNote(
          lineLabel: 'Line 11',
          explanation:
              'Returning a string fulfills loadName’s Promise with the name.',
        ),
        CodeLineNote(
          lineLabel: 'Line 12',
          explanation: 'This brace closes loadName.',
        ),
        CodeLineNote(
          lineLabel: 'Line 13',
          explanation:
              'The caller handles the Promise and displays the loaded name.',
        ),
        CodeLineNote(
          lineLabel: 'Line 14',
          explanation: 'This synchronous statement runs before the promise reactions, so loading appears first.',
        ),
      ],
      demoExpectedOutput: 'loading\nloaded Mina',
      demoWhyItOccurs: 'The call to loadName starts, reaches await, and returns a pending Promise to its caller. The rest of the script logs loading. The async function then resumes through its fulfilled mock response and body Promise; its caller logs loaded Mina.',
      workedExamples: [
        WorkedExample(
          title: 'Convert unsuccessful status and rejection to a fallback',
          code: '''async function readMessage(fetchData) {
  try {
    const response = await fetchData();
    if (!response.ok) throw new Error('HTTP status');
    const data = await response.json();
    return data.message;
  } catch (error) {
    return 'Try again';
  }
}
const mock = () => Promise.resolve({ ok: false });
readMessage(mock).then(message => console.log(message));''',
          expectedOutput: 'Try again',
          explanation: 'The mock promise fulfills with an unsuccessful response. The explicit status check throws, and catch returns a useful fallback value.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation:
                  '`readMessage` is async and therefore returns a Promise.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: '`try` contains awaited work that can fail.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'The injected mock function is called and awaited.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'An unsuccessful HTTP response is converted to a thrown error.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'This body read would run only for an OK response.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: 'Successful data would return its message.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation: 'This closes the try block.',
            ),
            CodeLineNote(
              lineLabel: 'Line 8',
              explanation: '`catch` receives errors from rejected promises or the explicit throw.',
            ),
            CodeLineNote(
              lineLabel: 'Line 9',
              explanation:
                  'Returning a normal fallback fulfills readMessage’s Promise.',
            ),
            CodeLineNote(
              lineLabel: 'Line 10',
              explanation: 'This closes the catch block.',
            ),
            CodeLineNote(
              lineLabel: 'Line 11',
              explanation: 'This brace closes the function.',
            ),
            CodeLineNote(
              lineLabel: 'Line 12',
              explanation: 'The local mock represents an HTTP response with a failed status, without using Fetch or a server.',
            ),
            CodeLineNote(
              lineLabel: 'Line 13',
              explanation: 'The caller displays the fallback after the async function handles the error.',
            ),
          ],
        ),
        WorkedExample(
          title: 'Await two values and keep their input order',
          code: '''const first = () => Promise.resolve('red');
const second = () => Promise.resolve('blue');
async function loadPair() {
  const colors = await Promise.all([first(), second()]);
  return colors.join(' + ');
}
loadPair().then(value => console.log(value));''',
          expectedOutput: 'red + blue',
          explanation: 'Promise.all waits for both promises. Its result order follows the input list, not which operation finishes first.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation:
                  '`first` is a local function returning a fulfilled Promise.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: '`second` returns another local promise.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: '`loadPair` is async and returns a Promise.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'Promise.all waits for both results, preserving first/second input order.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'The async function returns a readable string.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: 'This brace closes loadPair.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation: 'The caller displays the fulfilled result.',
            ),
          ],
        ),
      ],
      prediction: PredictionPrompt(
        question: 'What is displayed before and after the awaited step?',
        code: '''async function showOrder() {
  console.log('inside 1');
  await Promise.resolve();
  console.log('inside 3');
}
showOrder();
console.log('outside 2');''',
        options: [
          'inside 1, inside 3, outside 2',
          'inside 1, outside 2, inside 3',
          'outside 2, inside 1, inside 3',
          'inside 1 only',
        ],
        correctIndex: 1,
        whyItOccurs: 'The function runs up to await synchronously, then yields. The caller logs outside 2 before the async function resumes and logs inside 3.',
        wrongOptionFeedback: {
          0: 'await yields even when the promise is already fulfilled; continuation is queued as a microtask.',
          2: 'Calling the async function starts its body immediately until the first await.',
          3: 'After the fulfilled promise settles, the async function resumes after await.',
        },
      ),
      experiment: ExperimentPrompt(
        instructions: 'Tap to load local mock data. The interface displays loading, then a success or fallback state. Change the mock to reject or return ok: false; no network is used.',
        starterHtml: '<button id="load" type="button">Load local profile</button><p id="status">Ready</p>',
        starterCss: 'body { font-family: sans-serif; padding: 16px; } button { min-height: 48px; } #status { color: #315da8; }',
        starterJs: '''const button = document.querySelector('#load');
const status = document.querySelector('#status');
function mockFetch() {
  return Promise.resolve({
    ok: true,
    json: () => Promise.resolve({ name: 'Ada' }),
  });
}
button.addEventListener('click', async () => {
  status.textContent = 'Loading...';
  try {
    const response = await mockFetch();
    if (!response.ok) throw new Error('Bad status');
    const profile = await response.json();
    status.textContent = `Hello, \${profile.name}`;
  } catch (error) {
    status.textContent = 'Could not load';
  }
});''',
        thingsToTry: [
          'Make mockFetch return a rejected Promise and observe the fallback state.',
          'Return ok: false and see why code must check status even when the Promise fulfills.',
        ],
      ),
      explanationSummary: 'async/await is readable syntax over Promises. await yields the current async function; try/catch handles rejected work and explicit status errors. A loading UI can stay responsive while data is pending.',
      underlyingRule: 'An async function call always returns a Promise. Awaiting a fulfilled promise resumes with its value; awaiting a rejected promise throws that reason at the await expression.',
      howToApplyElsewhere: 'Start with a loading state, check response.ok, parse the body, then show success. Catch expected network and parsing errors. Use local mock promises for offline lessons and deterministic UI experiments.',
      exercises: [
        LessonExercise(
          id: 'l3_async_ex1',
          type: AssessmentType.multipleChoice,
          conceptTag: 'await_yield',
          learningObjective:
              'Explain what await pauses and what keeps running.',
          instructions: 'When an async function reaches await on a pending promise, what is paused?',
          options: [
            'That async function until its awaited promise settles.',
            'Every JavaScript task and browser event.',
            'The browser rendering engine until the promise settles.',
            'The promise executor before it starts.',
          ],
          correctOptionIndex: 0,
          wrongOptionFeedback: {
            1: 'Other browser work can run while the async function is waiting.',
            2: 'The browser can process other work and rendering opportunities.',
            3: 'Promise executors run when a Promise is constructed; await concerns a later async continuation.',
          },
          hints: [
            'The function that reached await yields its continuation.',
            'The browser remains free to process other work.',
          ],
          explanation: 'await suspends the current async function and resumes it after settlement; it does not block the browser thread.',
        ),
        LessonExercise(
          id: 'l3_async_ex2',
          type: AssessmentType.conceptExplanation,
          conceptTag: 'fetch_http_status',
          learningObjective:
              'Describe loading and HTTP error handling in a Fetch flow.',
          instructions: 'Explain why an app should check response.ok after awaiting fetch and show a loading state before the result arrives.',
          hints: [
            'A completed HTTP response can represent an unsuccessful status.',
            'A loading message tells the user the operation has not finished yet.',
          ],
          referenceSolution: 'Fetch can fulfill with a response even for a status such as 404, so response.ok must be checked before treating the body as successful data. A loading state gives immediate feedback while the request is pending and can be replaced by success or error content afterward.',
          selfCheckCriteria: [
            'I distinguished an HTTP failure status from a rejected network request.',
            'I explained why response.ok is checked.',
            'I described loading, success, and error states.',
          ],
          explanation: 'Network completion and application success are separate. The interface should show progress and choose a state from the response and any thrown error.',
        ),
      ],
    ),
  ],
);
