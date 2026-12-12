import '../../domain/curriculum_models.dart';

/// Level 3, Module 3: Promise states, chaining, recovery, and combinators.
final CurriculumModule level3Module3 = CurriculumModule(
  id: 'l3_m3_promises',
  level: CurriculumLevel.level3Async,
  title: 'Module 3: Promises',
  description:
      'Represent future results, connect reactions, and combine outcomes.',
  lessons: const [
    Lesson(
      id: 'l3_promises',
      contentVersion: 1,
      level: CurriculumLevel.level3Async,
      moduleId: 'l3_m3_promises',
      moduleTitle: 'Module 3: Promises',
      orderIndex: 17,
      title: 'A Promise Carries a Future Result',
      subtitle: 'Chain success, recover from failure, and combine work',
      estimatedMinutes: 16,
      analogy: 'A promise is like a numbered claim ticket. It starts pending. Later the kitchen either fulfills the ticket with a result or rejects it with a reason. You can attach steps for either outcome, and each step hands back a new ticket for the next step.',
      tokenDefinitions: {
        'new Promise': 'Constructor: creates a promise and runs its executor synchronously.',
        'resolve': 'Executor function: fulfills a pending promise with a value or promise-like result.',
        'reject': 'Executor function: rejects a pending promise with a reason.',
        'then': 'Promise method: registers fulfillment and optional rejection handlers, returning a new promise.',
        'catch': 'Promise method: registers a rejection handler and returns a new promise.',
        'finally': 'Promise method: registers cleanup that runs after either outcome and normally passes the outcome through.',
        'Promise.all': 'Combinator: fulfills with all results in input order, or rejects when an input rejects.',
        'Promise.race':
            'Combinator: settles with the first input promise to settle.',
        'Promise.allSettled': 'Combinator: fulfills after every input settles, with a status record for each.',
        'Promise.any': 'Combinator: fulfills with the first fulfillment; rejects with AggregateError if all inputs reject.',
      },
      keyTerms: {
        'Pending': 'The promise has not fulfilled or rejected yet.',
        'Fulfilled': 'The promise has completed successfully with a value.',
        'Rejected': 'The promise has completed unsuccessfully with a reason.',
        'Settled':
            'A promise is fulfilled or rejected; it is no longer pending.',
        'Reaction': 'A callback registered with then, catch, or finally.',
        'Combinator':
            'A Promise method that coordinates multiple input promises.',
      },
      introduction: 'A Promise represents the eventual result of work that may finish later. It has one final state: fulfilled with a value or rejected with a reason. Handlers registered with then and catch run asynchronously as microtasks. Each then or catch gives you another Promise, so returned values and thrown errors determine what the next step receives.',
      problemSolved: 'Promises give asynchronous operations a consistent way to report success and failure, connect steps, and combine several results without nesting every callback.',
      whyJsNeedsIt: 'Browser work such as Fetch and many application operations finish later. Promise chains let a page describe what follows success and what should happen after an error.',
      commonMisunderstandings: [
        'The Promise executor runs immediately; its reactions run later.',
        'Calling then does not change the original promise; it returns a new promise.',
        'A value returned from a handler fulfills the next promise; a thrown error rejects it.',
        'catch handles a rejection and can recover by returning a normal value.',
        'Promise.race reacts to the first settlement, while Promise.any waits for the first fulfillment.',
      ],
      mentalModel: MentalModelDiagram(
        title: 'Each reaction connects to a new promise',
        caption: 'Return a value for success; throw or reject to pass failure onward.',
        asciiOrSteps: 'pending → fulfilled/rejected → handler runs → next promise settles → next handler runs',
        connections: 'Promise reactions use the microtask scheduling rules from the previous event-loop lesson.',
        steps: [
          'Create or receive a promise that is pending, fulfilled, or rejected.',
          'Attach then for success, catch for failure, and finally for cleanup.',
          'The reaction returns a value, another promise, or throws an error.',
          'That result settles the new promise returned by then or catch.',
        ],
      ),
      demoCode: '''console.log('script');
Promise.resolve('tea')
  .then(value => {
    console.log('first', value);
    return value.toUpperCase();
  })
  .then(value => console.log('second', value));
Promise.resolve().then(() => console.log('sibling'));
console.log('end');''',
      demoLineNotes: [
        CodeLineNote(
          lineLabel: 'Line 1',
          explanation: 'This synchronous log runs before any promise reaction.',
        ),
        CodeLineNote(
          lineLabel: 'Line 2',
          explanation: '`Promise.resolve` creates an already-fulfilled promise with the value tea.',
        ),
        CodeLineNote(
          lineLabel: 'Line 3',
          explanation: 'The first fulfillment reaction is registered.',
        ),
        CodeLineNote(
          lineLabel: 'Line 4',
          explanation: 'When the reaction runs as a microtask, it displays the value tea.',
        ),
        CodeLineNote(
          lineLabel: 'Line 5',
          explanation: 'Returning uppercase text fulfills the next promise in the chain with TEA.',
        ),
        CodeLineNote(
          lineLabel: 'Line 6',
          explanation: 'This closes the first reaction body.',
        ),
        CodeLineNote(
          lineLabel: 'Line 7',
          explanation:
              'The next reaction will display the value returned on line 5.',
        ),
        CodeLineNote(
          lineLabel: 'Line 8',
          explanation: 'This line registers a separate promise reaction after the first one.',
        ),
        CodeLineNote(
          lineLabel: 'Line 9',
          explanation:
              'The script displays end before the queued microtasks run.',
        ),
      ],
      demoExpectedOutput: 'script\nend\nfirst tea\nsibling\nsecond TEA',
      demoWhyItOccurs: 'The main script logs script and end first. The first chain reaction and the sibling are queued. The first reaction adds the second chain reaction behind the sibling, so sibling appears before second TEA.',
      workedExamples: [
        WorkedExample(
          title: 'Catch a failure and return a fallback',
          code: '''Promise.reject('offline')
  .catch(reason => {
    console.log('caught', reason);
    return 'saved copy';
  })
  .then(value => console.log('use', value));''',
          expectedOutput: 'caught offline\nuse saved copy',
          explanation: 'The rejected promise skips fulfillment handlers until catch handles it. Returning a normal value recovers the chain, so the next then runs.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'This creates an already-rejected promise with offline as its reason.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'catch registers a handler for the rejection and returns a new promise.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'The rejection reason is displayed.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'Returning a normal string recovers the chain by fulfilling catch’s returned promise.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'This closes the catch handler.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation:
                  'A fulfillment handler now receives the fallback value.',
            ),
          ],
        ),
        WorkedExample(
          title: 'Choose a combinator for the question',
          code: '''Promise.all([Promise.resolve('A'), Promise.resolve('B')])
  .then(values => console.log('all', values.join(',')));
Promise.race([new Promise(resolve => setTimeout(() => resolve('slow'), 20)), Promise.resolve('fast')])
  .then(value => console.log('race', value));
Promise.allSettled([Promise.resolve(1), Promise.reject('x')])
  .then(results => console.log('settled', results.map(item => item.status).join(',')));
Promise.any([Promise.reject('x'), Promise.resolve('ok')])
  .then(value => console.log('any', value));''',
          expectedOutput:
              'all A,B\nrace fast\nsettled fulfilled,rejected\nany ok',
          explanation: 'all keeps result order, race takes the first settlement, allSettled reports both outcomes, and any uses the first fulfillment.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: '`all` receives two already-fulfilled promises.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'Its reaction displays values in the same order as the input list.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: '`race` receives one slower timer promise and one already-fulfilled promise.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation:
                  'The fast promise settles first, so race displays fast.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: '`allSettled` receives one fulfilled and one rejected promise.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation:
                  'Its reaction displays the status of both inputs in order.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation: '`any` receives one rejection and one fulfillment.',
            ),
            CodeLineNote(
              lineLabel: 'Line 8',
              explanation: 'It uses the first fulfillment, ok, even though another input rejected.',
            ),
          ],
        ),
        WorkedExample(
          title: 'finally runs cleanup and keeps the result',
          code: '''Promise.resolve('done')
  .finally(() => console.log('cleanup'))
  .then(value => console.log(value));''',
          expectedOutput: 'cleanup\ndone',
          explanation: '`finally` runs after fulfillment but normally passes the original value through to the next handler.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation:
                  'This creates an already-fulfilled promise with done.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: '`finally` registers cleanup and returns a new promise that normally keeps the same outcome.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'The next reaction receives the original value and displays it.',
            ),
          ],
        ),
      ],
      prediction: PredictionPrompt(
        question: 'Which values are displayed, and in what order?',
        code: '''Promise.resolve(2)
  .then(value => value + 3)
  .then(value => console.log('result', value));
console.log('now');''',
        options: [
          'result 5, now',
          'now, result 2',
          'now, result 5',
          'now only',
        ],
        correctIndex: 2,
        whyItOccurs: 'The script logs now before the microtask reactions. The first handler returns 5, which becomes the value for the next handler.',
        wrongOptionFeedback: {
          0: 'Promise reactions wait until the synchronous script is finished.',
          1: 'The first handler changes the value from 2 to 5 before the next handler receives it.',
          3: 'Both handlers are connected; the second one logs after the first returns 5.',
        },
      ),
      experiment: ExperimentPrompt(
        instructions: 'Tap the button to combine two locally created promises. Change one promise to reject and decide whether all, allSettled, or a catch is the right tool.',
        starterHtml: '<button id="load" type="button">Combine local results</button><p id="result">Ready</p>',
        starterCss: 'body { font-family: sans-serif; padding: 16px; } button { min-height: 48px; } #result { color: #315da8; }',
        starterJs: '''const button = document.querySelector('#load');
const result = document.querySelector('#result');
button.addEventListener('click', () => {
  result.textContent = 'Working...';
  Promise.all([Promise.resolve('Ada'), Promise.resolve('Lin')])
    .then(names => {
      result.textContent = names.join(' + ');
      console.log('loaded', names.length);
    })
    .catch(error => {
      result.textContent = 'Could not load';
      console.log('failed', error);
    });
});''',
        thingsToTry: [
          'Replace one resolved promise with Promise.reject and compare all with allSettled.',
          'Throw inside a then handler and add catch to recover with a visible fallback.',
        ],
      ),
      explanationSummary: 'A Promise settles once. then and catch make a new promise for the next step. Returned values fulfill the next step; thrown errors reject it. Combinators coordinate multiple promises according to different rules.',
      underlyingRule: 'Promise reactions run asynchronously. A handler result resolves the promise returned by that handler registration; a thrown error rejects it. Promise combinators settle according to the first fulfillment, first settlement, all results, or all settled outcomes as their names describe.',
      howToApplyElsewhere: 'Return promises from handlers so the chain waits for them. Put catch where it can handle the failures you expect. Choose all when every result is needed, allSettled when every outcome matters, race for the first settlement, and any for the first success.',
      exercises: [
        LessonExercise(
          id: 'l3_promises_ex1',
          type: AssessmentType.multipleChoice,
          conceptTag: 'promise_combinator_choice',
          learningObjective:
              'Choose a promise combinator based on success and failure needs.',
          instructions: 'Which combinator waits until every input settles and reports each one as fulfilled or rejected?',
          options: [
            'Promise.race',
            'Promise.any',
            'Promise.allSettled',
            'Promise.all',
          ],
          correctOptionIndex: 2,
          wrongOptionFeedback: {
            0: 'race settles as soon as one input settles.',
            1: 'any fulfills on the first success and rejects if all inputs reject.',
            3: 'all fulfills with all values, but rejects when an input rejects.',
          },
          hints: [
            'The question asks to keep the outcome of every input.',
            'Look for the combinator with “settled” in its name.',
          ],
          explanation: 'Promise.allSettled waits for every input and returns a status record for each fulfillment or rejection.',
        ),
        LessonExercise(
          id: 'l3_promises_ex2',
          type: AssessmentType.conceptExplanation,
          conceptTag: 'promise_chain_recovery',
          learningObjective:
              'Explain how a catch handler changes the next promise.',
          instructions: 'Explain why a then after catch runs when catch returns a normal fallback value, and what changes if catch throws instead.',
          hints: [
            'A catch handler is a rejection handler that returns a new promise.',
            'A normal returned value fulfills that promise; throwing rejects it.',
          ],
          referenceSolution: 'catch handles the earlier rejection. Returning a normal fallback value fulfills the promise returned by catch, so the following then runs with that value. If catch throws, its returned promise is rejected, so a later catch is needed to handle that new failure.',
          selfCheckCriteria: [
            'I explained that catch returns a new promise.',
            'I distinguished returning a value from throwing an error.',
            'I connected the result to which handler runs next.',
          ],
          explanation: 'Promise chains pass each handler’s result to the next link. Recovery is a normal fulfillment; throwing keeps the chain rejected.',
        ),
      ],
    ),
  ],
);
