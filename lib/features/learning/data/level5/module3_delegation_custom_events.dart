import '../../domain/curriculum_models.dart';

/// Level 5, Module 3: delegate events and communicate with CustomEvent.
final CurriculumModule level5Module3 = CurriculumModule(
  id: 'l5_m3_delegation_custom_events',
  level: CurriculumLevel.level5Events,
  title: 'Module 3: Delegation & Custom Events',
  description: 'Handle changing child lists and name your own events.',
  lessons: const [
    Lesson(
      id: 'l5_delegation_custom_events',
      contentVersion: 1,
      level: CurriculumLevel.level5Events,
      moduleId: 'l5_m3_delegation_custom_events',
      moduleTitle: 'Module 3: Delegation & Custom Events',
      orderIndex: 26,
      title: 'Delegate Actions and Send App Events',
      subtitle: 'One parent can handle many present and future controls',
      estimatedMinutes: 17,
      analogy: 'Event delegation is like giving one team lead a map of all the action buttons. The lead listens at a stable parent, checks which child started the event, and sends the work to the right place. A CustomEvent is a named note your own parts can pass, with optional detail attached.',
      tokenDefinitions: {
        'delegation': 'Handling events from many descendants with a listener on a shared ancestor.',
        'closest': 'Finds the nearest matching element starting at the current element and moving upward.',
        'contains': 'Checks whether a node is a descendant of another node, including its subtree.',
        'data-action':
            'A data attribute that can name a control’s intended action.',
        'dynamic child':
            'A child element added after the parent listener was registered.',
        'CustomEvent': 'An event type that application code creates with its own name and optional detail.',
        'detail': 'The application-defined data attached to a CustomEvent.',
        'dispatchEvent': 'Dispatches an event to a target and synchronously invokes applicable listeners.',
        'bubbles': 'An event option allowing an event to travel from its target to ancestors.',
        'composed': 'An option controlling whether an event can cross a shadow DOM boundary.',
        'event contract': 'The documented event name, target, detail shape, and expected behavior.',
        'listener cleanup': 'Removing a listener when its component no longer needs to receive events.',
      },
      keyTerms: {
        'Delegated handler': 'A parent listener that interprets events from matching descendants.',
        'Custom event': 'A named event used by a component to announce an application-specific occurrence.',
        'Event detail':
            'The payload selected by the event creator and read by a listener.',
        'Stable ancestor': 'A parent that remains present while its child controls are replaced or added.',
      },
      introduction: 'A list may gain and lose action buttons as data changes. Instead of wiring a listener to every button each time, a stable parent can handle bubbling clicks and inspect the originating control. CustomEvent supports communication between parts of an app when a component wants to announce a meaningful result with a small, documented payload.',
      problemSolved: 'Delegation supports dynamic children without repeatedly attaching handlers. Custom events let components communicate an outcome without directly reaching into each other’s private implementation.',
      whyJsNeedsIt: 'Interactive pages create controls after loading and split work among components. Delegation keeps one listener in charge of a related region, while custom events provide an explicit message boundary.',
      commonMisunderstandings: [
        'Delegation depends on the event bubbling to the ancestor; not every event type bubbles.',
        'The event target may be an icon or span inside the control, so use closest to find the action element.',
        'Check that the matched control belongs to the delegated region before acting on it.',
        'A listener on the parent can handle children added later, but a listener directly on an old child cannot.',
        'CustomEvent does not automatically bubble; set the bubbles option when ancestors should receive it.',
        'CustomEvent detail can contain app data, but keep its shape small and documented.',
        'dispatchEvent calls listeners synchronously before it returns; it is not a task or Promise.',
        'Use a clear event name and a defined detail contract so senders and listeners agree.',
        'Delegation is not always better: a small stable control may be clearer with its own listener.',
      ],
      mentalModel: MentalModelDiagram(
        title: 'Delegate at a stable parent',
        caption: 'The parent checks the event origin, then handles the matched action.',
        asciiOrSteps: 'child action bubbles → stable parent receives → closest finds control → guard region → run action / announce result',
        connections: 'Module 2 explained bubbling. Delegation uses that path; CustomEvent provides a named application message on the same event system.',
        steps: [
          'Choose a parent that exists for as long as the child controls need to work.',
          'Register one bubbling event listener on that parent.',
          'Use target.closest to identify the intended control and verify it is inside the parent.',
          'Run the action or dispatch a documented CustomEvent carrying only needed detail.',
        ],
      ),
      demoCode: '''const list = document.querySelector('#tasks');
list.addEventListener('click', (event) => {
  const button = event.target.closest('[data-action="remove"]');
  if (!button || !list.contains(button)) return;
  console.log('remove', button.closest('li').dataset.label);
});
const row = document.createElement('li');
row.dataset.label = 'Read';
const button = document.createElement('button');
button.dataset.action = 'remove';
button.textContent = 'Remove';
row.append(button);
list.append(row);
button.click();''',
      demoLineNotes: [
        CodeLineNote(
          lineLabel: 'Line 1',
          explanation: 'The stable list is selected.',
        ),
        CodeLineNote(
          lineLabel: 'Line 2',
          explanation:
              'One click listener handles actions from the list descendants.',
        ),
        CodeLineNote(
          lineLabel: 'Line 3',
          explanation:
              'The original target may be nested inside a remove button.',
        ),
        CodeLineNote(
          lineLabel: 'Line 4',
          explanation: 'closest finds the nearest matching action control.',
        ),
        CodeLineNote(
          lineLabel: 'Line 5',
          explanation:
              'Missing matches and controls outside the list are ignored.',
        ),
        CodeLineNote(
          lineLabel: 'Line 6',
          explanation: 'A new row is created after the listener is registered.',
        ),
        CodeLineNote(
          lineLabel: 'Line 7',
          explanation: 'A data attribute stores the example label.',
        ),
        CodeLineNote(
          lineLabel: 'Line 8',
          explanation: 'The remove button is created dynamically.',
        ),
        CodeLineNote(
          lineLabel: 'Line 9',
          explanation: 'Its data-action identifies the delegated action.',
        ),
        CodeLineNote(
          lineLabel: 'Line 10',
          explanation: 'Visible button text names its action.',
        ),
        CodeLineNote(
          lineLabel: 'Line 11',
          explanation: 'The button is attached to its row.',
        ),
        CodeLineNote(
          lineLabel: 'Line 12',
          explanation: 'The row is attached beneath the listened-to list.',
        ),
        CodeLineNote(
          lineLabel: 'Line 13',
          explanation: 'The new button click bubbles to the already registered list listener.',
        ),
      ],
      demoExpectedOutput: 'remove Read',
      demoWhyItOccurs: 'The list listener is registered first. A row and remove button are then created and attached. When the new button is clicked, the parent finds its action and logs the row label.',
      workedExamples: [
        WorkedExample(
          title: 'Handle a button added later',
          code: '''const list = document.createElement('ul');
let removed = '';
list.addEventListener('click', (event) => {
  const button = event.target.closest('button[data-remove]');
  if (!button || !list.contains(button)) return;
  removed = button.closest('li').dataset.label;
});
const row = document.createElement('li');
row.dataset.label = 'Remove';
const button = document.createElement('button');
button.dataset.remove = '';
button.textContent = 'Remove';
row.append(button);
list.append(row);
button.click();
console.log(removed);''',
          expectedOutput: 'Remove',
          explanation: 'The listener was registered before the row existed. Its delegated parent handles a button created later. The closest and contains checks identify only a remove action inside the list.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'A stable list parent is created.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'The result starts as an empty string.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation:
                  'The parent listener is registered before any row exists.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'The event can start at a nested descendant.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'closest finds a button marked for removal.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: 'Unrelated controls are ignored.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation: 'The matched row’s text is recorded.',
            ),
            CodeLineNote(
              lineLabel: 'Line 8',
              explanation: 'The listener body ends.',
            ),
            CodeLineNote(
              lineLabel: 'Line 9',
              explanation: 'A new row is created after registration.',
            ),
            CodeLineNote(
              lineLabel: 'Line 10',
              explanation: 'A new action button is created.',
            ),
            CodeLineNote(
              lineLabel: 'Line 11',
              explanation: 'The data attribute identifies it to the delegate.',
            ),
            CodeLineNote(
              lineLabel: 'Line 12',
              explanation: 'Its text label is assigned safely.',
            ),
            CodeLineNote(
              lineLabel: 'Line 13',
              explanation: 'The button is placed inside the row.',
            ),
            CodeLineNote(
              lineLabel: 'Line 14',
              explanation: 'The row is placed inside the list after listener registration.',
            ),
            CodeLineNote(
              lineLabel: 'Line 15',
              explanation: 'The new button click reaches the list listener.',
            ),
            CodeLineNote(
              lineLabel: 'Line 16',
              explanation: 'The delegated result is printed.',
            ),
          ],
        ),
        WorkedExample(
          title: 'Send a small custom event',
          code: '''const card = document.createElement('div');
card.addEventListener('itemchosen', (event) => {
  console.log(event.detail.id, event.detail.label);
});
const chosen = new CustomEvent('itemchosen', {
  bubbles: true,
  detail: { id: 7, label: 'Notebook' },
});
card.dispatchEvent(chosen);''',
          expectedOutput: '7 Notebook',
          explanation: 'The sender defines an event name and detail object. dispatchEvent synchronously invokes the matching listener, which reads those fields.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'The component target is created.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation:
                  'The component listens for its documented custom event name.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'The listener receives the event payload.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'The id and label fields are read from detail.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'A named CustomEvent object is created.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: 'The event is configured to bubble.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation: 'The application-specific detail is attached.',
            ),
            CodeLineNote(
              lineLabel: 'Line 8',
              explanation: 'The options object closes.',
            ),
            CodeLineNote(
              lineLabel: 'Line 9',
              explanation: 'Dispatch invokes the listener synchronously.',
            ),
          ],
        ),
      ],
      prediction: PredictionPrompt(
        question: 'What prints when this custom event is dispatched?',
        code: '''const box = document.createElement('div');
box.addEventListener('ready', (event) => console.log(event.detail.count));
box.dispatchEvent(new CustomEvent('ready', { detail: { count: 3 } }));''',
        options: [
          'undefined',
          '3',
          'ready',
          'Nothing; custom events cannot have listeners',
        ],
        correctIndex: 1,
        whyItOccurs: 'The detail object is passed into the event, and the registered listener reads its count field during dispatch.',
        wrongOptionFeedback: {
          0: 'The event was created with a detail object containing count.',
          2: 'The event type is ready, but the listener prints the detail count.',
          3: 'CustomEvent instances are dispatched through the normal event system.',
        },
      ),
      experiment: ExperimentPrompt(
        instructions: 'Add several task buttons, including one after the first click. Use Remove on a button or its nested icon. The list handles them through one delegated listener and announces each result in the status region.',
        starterHtml: '<button id="add" type="button">Add task</button><ul id="tasks"></ul><p id="status" role="status"></p>',
        starterCss: 'body { font: 16px sans-serif; padding: 16px; } button { min-height: 44px; margin: 4px; } li { padding: 6px; }',
        starterJs: '''const list = document.querySelector('#tasks');
const status = document.querySelector('#status');
function makeTask(label) {
  const row = document.createElement('li');
  row.dataset.label = label;
  const text = document.createElement('span');
  text.textContent = label;
  const button = document.createElement('button');
  button.type = 'button';
  button.dataset.action = 'remove';
  button.textContent = 'Remove';
  row.append(text, button);
  return row;
}
list.addEventListener('click', (event) => {
  const button = event.target.closest('[data-action="remove"]');
  if (!button || !list.contains(button)) return;
  const row = button.closest('li');
  const label = row.dataset.label;
  row.remove();
  list.dispatchEvent(new CustomEvent('taskremoved', {
    bubbles: true,
    detail: { label },
  }));
});
list.addEventListener('taskremoved', (event) => {
  status.textContent = `Removed \${event.detail.label}`;
});
document.querySelector('#add').addEventListener('click', () => {
  list.append(makeTask(`Task \${list.children.length + 1}`));
});''',
        thingsToTry: [
          'Add two tasks, remove the first, then remove the second after it was added dynamically.',
          'Click text inside the row as well as the button. Confirm the guard ignores clicks that are not on the remove action.',
        ],
      ),
      explanationSummary: 'A stable parent can delegate a bubbling event to matching descendants, including children created later. CustomEvent sends a named message with optional detail to listeners that have agreed on its contract.',
      underlyingRule: 'A delegated listener runs when a bubbling event reaches its parent. closest identifies the relevant descendant, and contains guards the parent boundary. dispatchEvent synchronously invokes listeners for a CustomEvent; bubbles must be requested for ancestors to receive it.',
      howToApplyElsewhere: 'Use delegation for a changing list of similar controls. Use custom events when a component announces a result to other parts of a page without exposing its internal button or data structure.',
      exercises: [
        LessonExercise(
          id: 'l5_delegate_ex1',
          type: AssessmentType.multipleChoice,
          conceptTag: 'dynamic_event_delegation',
          learningObjective: 'Choose a listener location for future children.',
          instructions: 'A list receives new remove buttons over time. Where should one click listener be registered?',
          options: [
            'On the stable list parent',
            'Only on the first button',
            'On document.body with no target check',
            'On each button before it is created',
          ],
          correctOptionIndex: 0,
          wrongOptionFeedback: {
            1: 'A listener on one button does not handle its future siblings.',
            2: 'A broad listener without a target guard can respond to unrelated clicks.',
            3: 'A control cannot receive a listener before that node exists.',
          },
          hints: [
            'Bubbling lets a shared ancestor hear descendant clicks.',
            'Choose the nearest stable parent that owns the action controls.',
          ],
          explanation: 'A stable parent can handle bubbling clicks from both current and future descendants after the handler checks which action was selected.',
        ),
        LessonExercise(
          id: 'l5_delegate_ex2',
          type: AssessmentType.codeCompletion,
          conceptTag: 'custom_event_detail',
          learningObjective: 'Dispatch a bubbling custom event with detail.',
          instructions: 'Complete announce(target, label) to dispatch task-added with the label in detail and allow ancestors to receive it.',
          starterCode: 'function announce(target, label) {\n  // create and dispatch a bubbling custom event\n}',
          behavioralTests: [
            BehavioralTestCase(
              description: 'ancestor receives named detail',
              assertionScript: 'const parent=document.createElement("div"),child=document.createElement("span");parent.append(child);let received="";parent.addEventListener("task-added",e=>received=e.detail.label);announce(child,"Read");return received==="Read";',
            ),
          ],
          hints: [
            'Create a CustomEvent named task-added.',
            'Set bubbles true and put label in a detail object, then dispatch it on target.',
          ],
          referenceSolution: 'function announce(target, label) {\n  const event = new CustomEvent("task-added", { bubbles: true, detail: { label } });\n  target.dispatchEvent(event);\n}',
          explanation: 'The bubbling custom event travels from target to its parent, carrying the label in the documented detail object.',
        ),
      ],
    ),
  ],
);
