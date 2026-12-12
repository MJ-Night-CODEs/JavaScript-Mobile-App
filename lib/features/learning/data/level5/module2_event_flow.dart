import '../../domain/curriculum_models.dart';

/// Level 5, Module 2: capture, target, bubbling, and event controls.
final CurriculumModule level5Module2 = CurriculumModule(
  id: 'l5_m2_event_flow',
  level: CurriculumLevel.level5Events,
  title: 'Module 2: Event Flow',
  description: 'Trace capture and bubbling; choose the right event control.',
  lessons: const [
    Lesson(
      id: 'l5_event_flow',
      contentVersion: 1,
      level: CurriculumLevel.level5Events,
      moduleId: 'l5_m2_event_flow',
      moduleTitle: 'Module 2: Event Flow',
      orderIndex: 25,
      title: 'Follow an Event Through the Page',
      subtitle: 'Capture, target, and bubble are different moments',
      estimatedMinutes: 16,
      analogy: 'Imagine a message traveling down a family tree to its recipient, then back up. Capture listeners can hear it on the way down, the target handles it at its destination, and bubbling listeners can hear it on the way back. You can stop that route without automatically canceling the browser’s default action.',
      tokenDefinitions: {
        'capture phase':
            'The event travels from outer ancestors toward the target.',
        'target phase': 'The event is being handled at its original target.',
        'bubble phase':
            'A bubbling event travels from the target back through ancestors.',
        'eventPhase': 'A number identifying capture, target, or bubbling while a listener runs.',
        'capture option': 'The addEventListener option that registers a listener for capture.',
        'bubbles': 'A Boolean indicating whether an event travels through ancestors after its target.',
        'stopPropagation': 'Stops the event from continuing to other targets in its propagation path.',
        'stopImmediatePropagation': 'Stops propagation and prevents later listeners on the same target from running.',
        'preventDefault': 'Cancels a cancelable browser default action without stopping propagation.',
        'defaultPrevented': 'A Boolean showing whether a cancelable default action was prevented.',
        'composedPath':
            'Returns the sequence of targets the event will pass through.',
        'listener order': 'Listeners run according to path phase and their registration order on a target.',
      },
      keyTerms: {
        'Propagation path': 'The ordered targets an event can travel through from its origin and ancestors.',
        'Capture listener':
            'An ancestor listener registered with the capture option.',
        'Bubbling listener':
            'An ancestor listener that handles the upward bubbling phase.',
        'Default action': 'A browser behavior associated with an event, such as following a link.',
      },
      introduction: 'Many browser events move through a path of ancestors. Capture listeners run before the target listener, then bubbling listeners run on the way back when the event bubbles. Understanding this path helps explain why a parent can observe a child click and why propagation controls affect which listeners get a chance to run.',
      problemSolved: 'The event path explains parent-child interactions and prevents a common bug: using preventDefault when the goal was to stop another listener, or stopping propagation when the goal was to cancel navigation.',
      whyJsNeedsIt: 'Menus, forms, cards, and nested controls may all react to one user action. Event flow lets code choose the right layer to observe an action and the narrowest control needed to change the result.',
      commonMisunderstandings: [
        'Capture runs from ancestors toward the target; bubbling runs from target back toward ancestors.',
        'Not every event bubbles. Check the event type before relying on an ancestor bubble listener.',
        'The target remains the original source while currentTarget changes for each running listener.',
        'stopPropagation does not cancel a link, form action, or other default behavior.',
        'preventDefault does not stop other listeners on the path from running.',
        'stopImmediatePropagation also blocks later listeners on the same current target.',
        'Listener registration order matters among eligible listeners on the same target and phase.',
        'A capture listener on the target is part of target handling; eventPhase should be inspected in context.',
      ],
      mentalModel: MentalModelDiagram(
        title: 'Down, at the target, back up',
        caption: 'Propagation direction describes which listeners get a chance to run.',
        asciiOrSteps: 'ancestor capture ↓ → target listeners → ancestor bubble ↑ → default action unless canceled',
        connections: 'Module 1 introduced target and currentTarget. This module follows the event across its ancestor path.',
        steps: [
          'The browser identifies the target and builds an event path through its ancestors.',
          'Capture listeners run from outer ancestors inward.',
          'Listeners at the target run; then bubbling listeners run outward if the event bubbles.',
          'The browser performs its default action unless a cancelable event was prevented.',
        ],
      ),
      demoCode: '''const panel = document.querySelector('#panel');
const button = document.querySelector('#inside');
panel.addEventListener('click', (event) => console.log('capture', event.currentTarget.id), { capture: true });
button.addEventListener('click', (event) => console.log('target', event.currentTarget.id));
panel.addEventListener('click', (event) => console.log('bubble', event.currentTarget.id));
button.click();''',
      demoLineNotes: [
        CodeLineNote(
          lineLabel: 'Line 1',
          explanation: 'The outer panel is selected.',
        ),
        CodeLineNote(
          lineLabel: 'Line 2',
          explanation: 'The inner button is selected.',
        ),
        CodeLineNote(
          lineLabel: 'Line 3',
          explanation:
              'This panel listener is registered for the capture phase.',
        ),
        CodeLineNote(
          lineLabel: 'Line 4',
          explanation:
              'The button listener logs when the event reaches its target.',
        ),
        CodeLineNote(
          lineLabel: 'Line 5',
          explanation: 'The panel also registers a normal bubbling listener.',
        ),
        CodeLineNote(
          lineLabel: 'Line 6',
          explanation: 'The button click dispatches through capture, target, and bubble.',
        ),
      ],
      demoExpectedOutput: 'capture panel\ntarget inside\nbubble panel',
      demoWhyItOccurs: 'The panel capture listener runs first on the way down. The button is the target. The click bubbles back to the panel’s normal listener.',
      workedExamples: [
        WorkedExample(
          title: 'Stop the route at the child',
          code: '''const parent = document.createElement('div');
const child = document.createElement('button');
parent.append(child);
parent.addEventListener('click', () => console.log('parent'));
child.addEventListener('click', (event) => {
  console.log('child');
  event.stopPropagation();
});
child.click();''',
          expectedOutput: 'child',
          explanation: 'The child listener runs and stops the click from reaching the parent bubble listener. The browser default action is a separate concern.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'The ancestor node is created.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'The target control is created.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'The button is attached beneath its parent.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'The parent is prepared to observe bubbling clicks.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'The child registers its own click listener.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: 'The child message is printed first.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation:
                  'Propagation stops before the parent can hear this click.',
            ),
            CodeLineNote(
              lineLabel: 'Line 8',
              explanation: 'The listener body ends.',
            ),
            CodeLineNote(
              lineLabel: 'Line 9',
              explanation: 'The target dispatches the click.',
            ),
          ],
        ),
        WorkedExample(
          title: 'Cancel navigation but keep bubbling',
          code: '''const parent = document.createElement('div');
const link = document.createElement('a');
link.href = '#story';
parent.append(link);
link.addEventListener('click', (event) => event.preventDefault());
parent.addEventListener('click', (event) => {
  console.log(event.defaultPrevented);
});
link.click();''',
          expectedOutput: 'true',
          explanation: 'The anchor cancels its default navigation. The click still bubbles to the parent, where defaultPrevented is true.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'A container is created.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'A link provides a default navigation action.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'The link target is set.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'The link becomes a child of the container.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'The target listener cancels navigation.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: 'The parent listens for the bubbling click.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation: 'The event records that its default was canceled.',
            ),
            CodeLineNote(
              lineLabel: 'Line 8',
              explanation: 'The parent listener ends.',
            ),
            CodeLineNote(
              lineLabel: 'Line 9',
              explanation: 'The canceled event still follows its bubble path.',
            ),
          ],
        ),
      ],
      prediction: PredictionPrompt(
        question: 'A capture listener logs first. The child calls stopPropagation. Does the parent bubble listener run?',
        code: '''const parent = document.createElement('div');
const child = document.createElement('button');
parent.append(child);
parent.addEventListener('click', () => console.log('capture'), true);
child.addEventListener('click', (event) => event.stopPropagation());
parent.addEventListener('click', () => console.log('bubble'));
child.click();''',
        options: [
          'Yes, both parent messages run',
          'Only capture runs',
          'Only bubble runs',
          'Neither runs',
        ],
        correctIndex: 1,
        whyItOccurs: 'The capture listener has already run on the way toward the child. The child then stops the event before it can return to the parent bubble listener.',
        wrongOptionFeedback: {
          0: 'Propagation is stopped at the child, so the upward parent listener is skipped.',
          2: 'Capture happens before the target can stop propagation.',
          3: 'The parent capture listener runs before the target listener.',
        },
      ),
      experiment: ExperimentPrompt(
        instructions: 'Click the inner button and read the capture, target, and bubble messages. Toggle the checkbox to let the target stop propagation, then compare again.',
        starterHtml: '<label><input id="stop" type="checkbox"> Stop at button</label><div id="outer"><button id="inner" type="button">Inner action</button></div><ol id="log"></ol>',
        starterCss: 'body { font: 16px sans-serif; padding: 16px; } #outer { padding: 18px; background: #dfefff; } button { min-height: 48px; }',
        starterJs: '''const outer = document.querySelector('#outer');
const inner = document.querySelector('#inner');
const log = document.querySelector('#log');
function note(text) {
  const item = document.createElement('li');
  item.textContent = text;
  log.append(item);
}
outer.addEventListener('click', () => note('capture'), { capture: true });
inner.addEventListener('click', (event) => {
  note('target');
  if (document.querySelector('#stop').checked) event.stopPropagation();
});
outer.addEventListener('click', () => note('bubble'));''',
        thingsToTry: [
          'Click once with the checkbox clear and once selected. The capture message appears both times.',
          'Replace stopPropagation with preventDefault. The bubbling message returns because cancellation is not propagation control.',
        ],
      ),
      explanationSummary: 'Capture travels toward the target, target listeners handle the originating element, and bubbling returns through ancestors when enabled. preventDefault cancels a browser action; propagation methods control the listener path.',
      underlyingRule: 'Event dispatch follows an ordered path and invokes eligible listeners at each phase. stopPropagation changes which later path targets receive the event; preventDefault changes a cancelable event’s default action.',
      howToApplyElsewhere: 'Use capture only when early ancestor observation is useful. Stop propagation only to prevent a specific outer handler from reacting; cancel defaults only when replacing the browser action with an intentional alternative.',
      exercises: [
        LessonExercise(
          id: 'l5_flow_ex1',
          type: AssessmentType.multipleChoice,
          conceptTag: 'event_control_distinction',
          learningObjective: 'Choose the method that stops ancestor listeners.',
          instructions: 'A parent click listener must not run after the child handles the click. Which method fits?',
          options: [
            'stopPropagation',
            'preventDefault',
            'removeEventListener',
            'stopImmediatePropagation on the parent',
          ],
          correctOptionIndex: 0,
          wrongOptionFeedback: {
            1: 'preventDefault cancels a browser action but leaves the event path intact.',
            2: 'Removing a listener is not the event-specific propagation control.',
            3: 'That method would be called on the current event at its target, not ahead of time on the parent.',
          },
          hints: [
            'Separate the route to other listeners from the browser’s default action.',
            'The event method includes the word Propagation.',
          ],
          explanation: 'stopPropagation prevents the event from continuing to later targets on its path.',
        ),
        LessonExercise(
          id: 'l5_flow_ex2',
          type: AssessmentType.codeCompletion,
          conceptTag: 'capture_listener',
          learningObjective: 'Register a listener during capture.',
          instructions: 'Complete watchEarly(parent, handler) so it listens for click during capture.',
          starterCode: 'function watchEarly(parent, handler) {\n  // register a capture listener\n}',
          behavioralTests: [
            BehavioralTestCase(
              description: 'ancestor observes the click in capture phase',
              assertionScript: 'const parent=document.createElement("div");const child=document.createElement("button");parent.append(child);const log=[];watchEarly(parent,()=>log.push("early"));child.addEventListener("click",()=>log.push("target"));child.click();return log.join(",")==="early,target";',
            ),
          ],
          hints: [
            'Use addEventListener with click and its options argument.',
            'The option is an object with capture set to true.',
          ],
          referenceSolution: 'function watchEarly(parent, handler) {\n  parent.addEventListener("click", handler, { capture: true });\n}',
          explanation: 'The capture option asks the ancestor listener to run before the event reaches the target.',
        ),
      ],
    ),
  ],
);
