import '../../domain/curriculum_models.dart';

/// Level 5, Module 1: event listeners and common browser interactions.
final CurriculumModule level5Module1 = CurriculumModule(
  id: 'l5_m1_event_basics',
  level: CurriculumLevel.level5Events,
  title: 'Module 1: Event Basics',
  description: 'Respond to clicks, keys, input changes, and form actions.',
  lessons: const [
    Lesson(
      id: 'l5_event_basics',
      contentVersion: 2,
      level: CurriculumLevel.level5Events,
      moduleId: 'l5_m1_event_basics',
      moduleTitle: 'Module 1: Event Basics',
      orderIndex: 24,
      title: 'Listen for User Actions',
      subtitle: 'Connect browser events to clear, small responses',
      estimatedMinutes: 16,
      analogy: 'An event listener is like a doorbell connected to a person who can respond. The browser announces what happened, the event object carries details, and your listener decides what to do. Removing the listener disconnects that response.',
      tokenDefinitions: {
        'event': 'An object describing something that happened, such as a click or key press.',
        'listener': 'A function registered to run when a matching event reaches a target.',
        'addEventListener': 'Registers a function for an event type without replacing other listeners.',
        'removeEventListener':
            'Removes the same function reference previously registered.',
        'target': 'The original event target, often the most specific clicked element.',
        'currentTarget': 'The element whose listener is running right now.',
        'event.key': 'A readable value describing the keyboard key for a keyboard event.',
        'input':
            'An event that fires as a user changes a text-like control value.',
        'change': 'An event for a committed value change; timing depends on the control.',
        'submit': 'A form event raised when its normal submission interaction passes validation.',
        'reset': 'A form event raised when controls are being returned to their default values.',
        'preventDefault':
            'Cancels a cancelable event’s built-in browser action.',
        'once': 'An addEventListener option that removes the listener after its first call.',
      },
      keyTerms: {
        'Event type':
            'The event name, such as click, input, keydown, submit, or reset.',
        'Event handler':
            'The callback function that runs in response to an event.',
        'Cancelable': 'A flag indicating whether preventDefault can cancel the default action.',
        'Listener lifecycle':
            'When a listener is registered, used, and removed.',
      },
      introduction: 'Browsers raise events for user actions and other changes. JavaScript listens for a specific event type, receives an event object, and performs a focused response. A button’s click works with pointer, keyboard, touch, and assistive technology activation, so use semantic controls instead of inventing clickable divs.',
      problemSolved: 'Events let an interface respond at the moment something changes: update a preview while typing, handle a form submission, or react to a deliberate button activation.',
      whyJsNeedsIt: 'Without event listeners, a page mostly remains static after loading. With small listeners, it can respond while keeping structure, behavior, and user feedback understandable.',
      commonMisunderstandings: [
        'addEventListener accepts a function; writing save() would call it immediately instead of registering it.',
        'Several listeners can observe the same event type on one target.',
        'target and currentTarget may differ when a nested child was clicked.',
        'A click listener on a semantic button already supports keyboard activation; a clickable div does not.',
        'input usually updates while a person edits; change generally waits for a committed value.',
        'Programmatically assigning input.value does not automatically fire an input event.',
        'removeEventListener needs the same function object and matching options used at registration.',
        'preventDefault cancels a browser action only when the event is cancelable; it does not stop propagation.',
        'A submit event is associated with normal form submission, after built-in validation succeeds.',
      ],
      mentalModel: MentalModelDiagram(
        title: 'Register, receive, respond, clean up',
        caption:
            'The browser calls your listener when the selected event occurs.',
        asciiOrSteps: 'choose semantic target → register event type and function → inspect event → update state → remove when finished',
        connections: 'Level 4 forms provide the controls; this level connects user actions to behavior. Event flow and delegation come in later modules.',
        steps: [
          'Choose the event that matches the action and a semantic element that already supports it.',
          'Register a named callback with addEventListener.',
          'Read the relevant event fields and make one clear update.',
          'Remove temporary listeners when their work is complete or their component is discarded.',
        ],
      ),
      demoCode: '''const button = document.querySelector('#save');
button.addEventListener('click', (event) => {
  console.log(event.target.tagName, event.currentTarget.tagName);
  console.log(event.type, event.defaultPrevented);
});
document.querySelector('#label').click();''',
      demoLineNotes: [
        CodeLineNote(
          lineLabel: 'Line 1',
          explanation: 'The semantic button is selected.',
        ),
        CodeLineNote(
          lineLabel: 'Line 2',
          explanation:
              'A click listener is registered with a callback function.',
        ),
        CodeLineNote(
          lineLabel: 'Line 3',
          explanation:
              'target is the nested element that originated this click.',
        ),
        CodeLineNote(
          lineLabel: 'Line 4',
          explanation: 'currentTarget is the button whose listener is running.',
        ),
        CodeLineNote(
          lineLabel: 'Line 5',
          explanation:
              'The event reports its type and whether a default was canceled.',
        ),
        CodeLineNote(
          lineLabel: 'Line 6',
          explanation: 'The listener callback registration finishes.',
        ),
        CodeLineNote(
          lineLabel: 'Line 7',
          explanation: 'The nested label is activated, so the button listener observes the bubbling click.',
        ),
      ],
      demoExpectedOutput: 'SPAN BUTTON\nclick false',
      demoWhyItOccurs: 'The span is the event target, while the listener runs on its button currentTarget. The click bubbles to that listener and has not been canceled.',
      workedExamples: [
        WorkedExample(
          title: 'Cancel a link’s navigation deliberately',
          code: '''const link = document.createElement('a');
link.href = '#next';
link.addEventListener('click', (event) => {
  event.preventDefault();
  console.log(event.defaultPrevented);
});
const click = new MouseEvent('click', { bubbles: true, cancelable: true });
console.log(link.dispatchEvent(click));
console.log(click.defaultPrevented);''',
          expectedOutput: 'true\ntrue\ntrue',
          explanation: 'The listener prevents the cancelable click default. dispatchEvent returns false when a cancelable event was prevented; the event records that state too.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'An anchor node is created for the local example.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'The href would normally give the anchor a navigation action.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'The listener receives the click event object.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'The browser’s default action is canceled.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'The event now reports that it was canceled.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: 'A cancelable bubbling click event is prepared.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation: 'dispatchEvent runs listeners and returns false because cancellation happened.',
            ),
            CodeLineNote(
              lineLabel: 'Line 8',
              explanation:
                  'The same event object still shows the cancellation flag.',
            ),
          ],
        ),
        WorkedExample(
          title: 'Read a key and remove a one-time listener',
          code: '''const input = document.createElement('input');
input.addEventListener('keydown', (event) => {
  console.log(event.key);
}, { once: true });
input.dispatchEvent(new KeyboardEvent('keydown', { key: 'Enter' }));
input.dispatchEvent(new KeyboardEvent('keydown', { key: 'x' }));''',
          expectedOutput: 'Enter',
          explanation: 'The once option removes this listener after its first event, so the second dispatched key does not call it.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'An input node is the keyboard-event target.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation:
                  'A keydown listener receives each matching key event.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'The key property gives the readable key value.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation:
                  'The once option requests automatic removal after one call.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation:
                  'The first event prints Enter and consumes the listener.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: 'No listener remains to print the second key.',
            ),
          ],
        ),
      ],
      prediction: PredictionPrompt(
        question:
            'A child span is clicked. In which order do these listeners run?',
        code: '''const parent = document.createElement('div');
const child = document.createElement('button');
parent.append(child);
parent.addEventListener('click', () => console.log('parent'));
child.addEventListener('click', () => console.log('child'));
child.click();''',
        options: [
          'parent, then child',
          'child, then parent',
          'Only parent',
          'Only child',
        ],
        correctIndex: 1,
        whyItOccurs: 'A click first reaches its target listener. In a later module we will look more closely at the capture and bubble phases that allow the parent listener to run afterward.',
        wrongOptionFeedback: {
          0: 'The target’s listener runs before the bubbling parent listener.',
          2: 'A bubbling click can reach listeners on ancestors.',
          3: 'The event bubbles, so the parent listener also runs.',
        },
      ),
      experiment: ExperimentPrompt(
        instructions: 'Type into the search box and watch the count update. Use the clear button, then press Tab and Space or Enter on it. The semantic button supports keyboard activation.',
        starterHtml: '<label for="query">Search words</label><input id="query" type="search"><button id="clear" type="button">Clear</button><p id="count" role="status"></p>',
        starterCss: 'body { font: 16px sans-serif; padding: 16px; } input, button { min-height: 44px; margin: 6px; } #count { color: #2455a4; }',
        starterJs: '''const field = document.querySelector('#query');
const count = document.querySelector('#count');
field.addEventListener('input', () => {
  count.textContent = `\${field.value.length} characters`;
});
document.querySelector('#clear').addEventListener('click', () => {
  field.value = '';
  field.dispatchEvent(new Event('input', { bubbles: true }));
  field.focus();
});''',
        thingsToTry: [
          'Type and delete characters. Compare input’s immediate updates with the change event after leaving the field.',
          'Temporarily remove dispatchEvent from the clear listener. Notice that assigning value alone does not run the input listener.',
        ],
      ),
      explanationSummary: 'Register listeners for the event that describes the action, read the event object, and respond with one focused update. Prefer semantic elements and clean up temporary listeners.',
      underlyingRule: 'An EventTarget invokes registered callbacks when an event of the matching type is dispatched to it or reaches it. Event fields describe the dispatch; canceling a default action and stopping propagation are separate operations.',
      legacyComparison: LegacyComparison(
        bookChapter: 'Chapters 10–11, Dynamic Menus and Forms',
        legacyCode: r'''// Book-era style (paraphrased)
// <INPUT TYPE="button" VALUE="Next" onClick="MoveNext()">
// <FORM NAME="order" onSubmit="return checkForm()">
function checkForm() {
  if (document.order.qty.value == "") {
    alert("Please enter a quantity");
    return false;
  }
  return true;
}''',
        modernCode: r'''// Today
// <button id="next" type="button">Next</button>
// <form id="order"><input name="qty" type="number" min="1" required> …
document.querySelector('#next').addEventListener('click', moveNext);
const form = document.querySelector('#order');
form.addEventListener('submit', (event) => {
  if (!form.checkValidity()) {
    event.preventDefault();
    form.reportValidity(); // accessible built-in messages
  }
});''',
        whatChanged: [
          'Inline onClick="…" mixes behavior into markup, allows only one handler, and is blocked by strict Content Security Policies. addEventListener supports several listeners and options like once.',
          'return false from an inline handler is a special case. event.preventDefault() is the explicit, standard way to cancel a default action.',
          'A real <button> element is focusable and works with Enter and Space. Old image or link "buttons" needed extra code for keyboards.',
          'required, min and type="number" let the browser validate before your code runs, and reportValidity shows accessible messages instead of alert().',
        ],
      ),
      howToApplyElsewhere: 'Use input for live text feedback, change for committed selections, submit/reset for form actions, and button click for explicit commands. Keep feedback accessible and make keyboard behavior work through native controls.',
      exercises: [
        LessonExercise(
          id: 'l5_events_ex1',
          type: AssessmentType.multipleChoice,
          conceptTag: 'input_vs_change',
          learningObjective: 'Select an event for live text updates.',
          instructions: 'A character counter should update while a person types. Which event fits best?',
          options: ['input', 'reset', 'submit', 'load'],
          correctOptionIndex: 0,
          wrongOptionFeedback: {
            1: 'reset runs when form controls are being returned to defaults.',
            2: 'submit runs for a form submission attempt, not each typed character.',
            3: 'load describes resource/document loading.',
          },
          hints: [
            'Choose the event raised as a text control’s value is edited.',
            'The event is named input.',
          ],
          explanation: 'The input event fires as the user changes a text-like control and supports live feedback.',
        ),
        LessonExercise(
          id: 'l5_events_ex2',
          type: AssessmentType.codeCompletion,
          conceptTag: 'event_listener_lifecycle',
          learningObjective:
              'Register a click callback without calling it early.',
          instructions: 'Complete watch(button, onSave) so a click runs the supplied callback.',
          starterCode:
              'function watch(button, onSave) {\n  // register the callback\n}',
          behavioralTests: [
            BehavioralTestCase(
              description: 'callback runs only after a click',
              assertionScript: 'let calls = 0; const button = document.createElement("button"); watch(button, () => calls++); const before = calls; button.click(); return before === 0 && calls === 1;',
            ),
          ],
          hints: [
            'Use addEventListener with the click event type.',
            'Pass onSave as a function value; do not add parentheses after it.',
          ],
          referenceSolution: 'function watch(button, onSave) {\n  button.addEventListener("click", onSave);\n}',
          explanation: 'The callback reference is registered and is called by the browser when the button receives a click.',
        ),
      ],
    ),
  ],
);
