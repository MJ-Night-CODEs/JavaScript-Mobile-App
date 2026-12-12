import '../../domain/curriculum_models.dart';

/// Level 3, Module 1: browser tasks, microtasks, and rendering opportunities.
final CurriculumModule level3Module1 = CurriculumModule(
  id: 'l3_m1_event_loop_scheduling',
  level: CurriculumLevel.level3Async,
  title: 'Module 1: Event Loop & Scheduling',
  description: 'Predict how browser JavaScript finishes synchronous work and scheduled callbacks.',
  lessons: const [
    Lesson(
      id: 'l3_event_loop_scheduling',
      contentVersion: 1,
      level: CurriculumLevel.level3Async,
      moduleId: 'l3_m1_event_loop_scheduling',
      moduleTitle: 'Module 1: Event Loop & Scheduling',
      orderIndex: 15,
      title: 'One Turn, Then the Waiting Work',
      subtitle: 'Place synchronous code, microtasks, tasks, and rendering',
      estimatedMinutes: 15,
      analogy: 'Imagine a clerk finishing one customer before checking messages. Promise reactions and `queueMicrotask` callbacks are short notes checked before the clerk takes the next customer. A timer asks to be called later; it does not interrupt the current customer or promise an exact time.',
      tokenDefinitions: {
        'setTimeout': 'Browser timer method: schedules a callback as a later task after a minimum delay.',
        'Promise.resolve': 'Static method: creates an already-fulfilled promise whose reaction runs as a microtask.',
        'then': 'Promise method: registers a reaction callback to run when the promise settles.',
        'queueMicrotask': 'Browser method: adds a callback to the current event loop’s microtask queue.',
        'microtask': 'Queued callback type: runs at a microtask checkpoint before the loop takes another task.',
        'task': 'A scheduled unit of host work, such as starting a script, handling an event, or firing a timer.',
        'console.log': 'Console method: displays a value so the order of execution can be inspected.',
        'requestAnimationFrame': 'Browser method: schedules a callback for a future rendering update; it is not a promise that pixels have already been painted.',
      },
      keyTerms: {
        'Call stack': 'The active synchronous function calls that must finish before the current job yields.',
        'Task': 'Host-scheduled work such as a script, user event, or timer callback.',
        'Microtask': 'A callback run at a microtask checkpoint, commonly from a promise reaction or queueMicrotask.',
        'Microtask checkpoint': 'The point where the browser drains pending microtasks until the queue is empty.',
        'Rendering opportunity': 'A time when the browser may update style, layout, and pixels if an update is needed.',
        'Event loop': 'The browser runtime process that coordinates tasks, microtasks, and rendering work.',
      },
      introduction: 'The browser runs JavaScript on an execution thread with a call stack. A script runs to completion: a timer does not cut into the middle of its statements. When that work finishes, the browser drains microtasks such as promise reactions. It can then choose a rendering opportunity before it takes another task, but it may skip a paint when no update is due.',
      problemSolved: 'This model explains why a promise reaction usually runs before a zero-delay timer, why nested microtasks still run before the next task, and why a long synchronous job or endless microtask chain can make a page feel frozen.',
      whyJsNeedsIt: 'Web pages need to run code while staying responsive to input and updating the display. Scheduling lets the browser decide when to run callbacks and when it has a chance to render.',
      commonMisunderstandings: [
        'Asynchronous work does not preempt the currently running synchronous JavaScript.',
        '`setTimeout(callback, 0)` asks for a later timer task; it does not mean run immediately or after exactly zero milliseconds.',
        'Promise reactions and queueMicrotask callbacks share microtask ordering; newly queued microtasks run before the next task.',
        'The browser may render after draining microtasks when a rendering opportunity exists; code cannot require a paint after every task.',
        'The browser has task sources and scheduling choices; a beginner task queue diagram is a model, not a claim that every kind of task shares one global FIFO queue.',
      ],
      mentalModel: MentalModelDiagram(
        title: 'Finish work before taking the next task',
        caption: 'Microtasks drain before the next task; rendering is a browser opportunity.',
        asciiOrSteps: 'current task + stack → drain microtasks → maybe update rendering → select next runnable task',
        connections: 'The call stack from Level 2 explains why each synchronous callback must finish before the event loop advances.',
        steps: [
          'Run the current task until its JavaScript call stack is empty.',
          'Drain promise reactions and queueMicrotask callbacks; also drain any microtasks they add.',
          'If the browser has a rendering opportunity and an update is needed, it may render.',
          'Select a runnable task, such as a timer or user event, and repeat the cycle.',
        ],
      ),
      demoCode: '''console.log('script start');
setTimeout(() => console.log('timer task'), 0);
Promise.resolve().then(() => console.log('promise microtask'));
queueMicrotask(() => console.log('queued microtask'));
console.log('script end');''',
      demoLineNotes: [
        CodeLineNote(
          lineLabel: 'Line 1',
          explanation: 'The first synchronous statement runs in the current script task.',
        ),
        CodeLineNote(
          lineLabel: 'Line 2',
          explanation: 'The browser schedules a timer callback for a later task. A zero delay is a minimum wait, not immediate execution.',
        ),
        CodeLineNote(
          lineLabel: 'Line 3',
          explanation: 'The promise is already fulfilled, so its then callback is queued as a microtask.',
        ),
        CodeLineNote(
          lineLabel: 'Line 4',
          explanation: '`queueMicrotask` adds another callback to the same microtask queue.',
        ),
        CodeLineNote(
          lineLabel: 'Line 5',
          explanation:
              'This synchronous log still runs before either queued callback.',
        ),
      ],
      demoExpectedOutput: 'script start\nscript end\npromise microtask\nqueued microtask\ntimer task',
      demoWhyItOccurs: 'The script finishes both synchronous logs before the call stack empties. Promise and queueMicrotask callbacks then run in the order they were queued. The timer is a later task, so it runs after the microtask checkpoint.',
      workedExamples: [
        WorkedExample(
          title: 'A microtask can add another microtask',
          code: '''console.log('A');
queueMicrotask(() => {
  console.log('B');
  queueMicrotask(() => console.log('D'));
});
Promise.resolve().then(() => console.log('C'));
console.log('E');''',
          expectedOutput: 'A\nE\nB\nC\nD',
          explanation: 'The current script logs A and E first. B and C were queued in that order. While B runs, it adds D at the end, so C runs before D.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'The current script task immediately displays A.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'A microtask callback is queued to run after the current stack.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'B is displayed when that first microtask runs.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'The running microtask appends another microtask, D, to the queue.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'The first callback body ends; the newly queued D waits behind already queued microtasks.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: 'The promise reaction is queued after the first callback, so it runs before D.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation: 'The script displays E before the microtask checkpoint begins.',
            ),
          ],
        ),
        WorkedExample(
          title: 'A promise reaction runs before a timer task',
          code: '''setTimeout(() => console.log('timer'), 0);
Promise.resolve().then(() => {
  console.log('first reaction');
  return 'ready';
}).then(value => console.log(value));
console.log('sync');''',
          expectedOutput: 'sync\nfirst reaction\nready\ntimer',
          explanation: 'The timer callback is a task. The promise reactions are microtasks, and the second reaction is queued when the first returns its value.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'The timer callback is scheduled for a future task.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'An already-fulfilled promise is created and receives a reaction callback.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation:
                  'The first reaction logs this label when its microtask runs.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation:
                  'Returning ready fulfills the promise returned by then.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'The next reaction is registered and will log the fulfillment value.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation:
                  'This synchronous log runs before the promise reactions.',
            ),
          ],
        ),
      ],
      prediction: PredictionPrompt(
        question: 'Predict the complete console order in a browser.',
        code: '''console.log('one');
setTimeout(() => console.log('timer'), 0);
queueMicrotask(() => console.log('microtask'));
console.log('two');''',
        options: [
          'one, timer, microtask, two',
          'one, two, microtask, timer',
          'one, microtask, two, timer',
          'microtask, one, two, timer',
        ],
        correctIndex: 1,
        whyItOccurs: 'Both ordinary logs finish in the current task. The microtask runs at the following checkpoint before the timer task.',
        wrongOptionFeedback: {
          0: 'The timer cannot interrupt the current script task.',
          2: 'The microtask checkpoint starts after the current script has finished, including the two log statements.',
          3: 'The callback was queued during the script and cannot run before its synchronous statements finish.',
        },
      ),
      experiment: ExperimentPrompt(
        instructions: 'Run the log example, then change the queueing order and add a microtask inside another microtask. Use the page text as well as the console to inspect updates.',
        starterHtml: '<p id="phase">Waiting for the script</p><p>Check the console for callback order.</p>',
        starterCss: 'body { font-family: sans-serif; padding: 16px; } #phase { color: #5b3cc4; font-weight: bold; }',
        starterJs: '''const phase = document.querySelector('#phase');
console.log('script begins');
setTimeout(() => {
  phase.textContent = 'Timer task ran';
  console.log('timer task');
}, 0);
Promise.resolve().then(() => {
  phase.textContent = 'Promise microtask ran';
  console.log('promise microtask');
});
console.log('script ends');''',
        thingsToTry: [
          'Add a queueMicrotask call before the promise reaction and compare their order.',
          'Change the text synchronously and in both callbacks; remember that a paint may combine several quick updates.',
        ],
      ),
      explanationSummary: 'A browser runs the current synchronous work to completion, drains microtasks, may update rendering when it has an opportunity, and then selects another runnable task.',
      underlyingRule: 'A task does not preempt active JavaScript. At a microtask checkpoint the browser continues until the microtask queue is empty, including microtasks added while it is draining.',
      howToApplyElsewhere: 'Use microtasks for short follow-up work. Use tasks or other yielding APIs when work should let the browser process input and consider rendering. Never rely on a timer delay as an exact clock or assume every task is followed by a paint.',
      exercises: [
        LessonExercise(
          id: 'l3_event_loop_ex1',
          type: AssessmentType.multipleChoice,
          conceptTag: 'microtask_before_task',
          learningObjective:
              'Distinguish microtasks from the next browser task.',
          instructions: 'After the current script completes, what happens before the browser starts a timer task?',
          options: [
            'The browser drains the microtask queue.',
            'The timer interrupts the current function.',
            'The browser must paint after every log.',
            'The script starts from its first line again.',
          ],
          correctOptionIndex: 0,
          wrongOptionFeedback: {
            1: 'The current JavaScript stack runs to completion.',
            2: 'Rendering can happen when there is an opportunity, but a paint is not required after each log.',
            3: 'A task continues from where it finished; it does not restart automatically.',
          },
          hints: [
            'Promise reactions use the microtask queue.',
            'The microtask checkpoint is handled before selecting the next task.',
          ],
          explanation: 'After the active script task ends, its pending microtasks run until none remain. The browser can then consider rendering and later take another task.',
        ),
        LessonExercise(
          id: 'l3_event_loop_ex2',
          type: AssessmentType.codeCompletion,
          conceptTag: 'synchronous_stack_order',
          learningObjective:
              'Record synchronous callback execution before queued work.',
          instructions: 'Complete `runNow(log, callback)` so it records start, calls callback immediately, then records finish.',
          starterCode: 'function runNow(log, callback) {\n  // record the three synchronous steps\n}',
          behavioralTests: [
            BehavioralTestCase(
              description: 'callback runs between the two log entries',
              assertionScript: 'const log = []; runNow(log, () => log.push("callback")); return log.join(",") === "start,callback,finish";',
            ),
          ],
          hints: [
            'Push start into the array first.',
            'Call the callback before pushing finish; this function is intentionally synchronous.',
          ],
          referenceSolution: 'function runNow(log, callback) {\n  log.push("start");\n  callback();\n  log.push("finish");\n}',
          explanation: 'A direct function call runs in the current call stack and returns before the next statement continues.',
        ),
      ],
    ),
  ],
);
