import '../../domain/curriculum_models.dart';

/// Level 4, Module 4: accessible form input, validation, and safe updates.
final CurriculumModule level4Module4 = CurriculumModule(
  id: 'l4_m4_forms_rendering',
  level: CurriculumLevel.level4Dom,
  title: 'Module 4: Forms, Rendering & Safe Updates',
  description: 'Collect input, explain validation, and update the page safely.',
  lessons: const [
    Lesson(
      id: 'l4_forms_rendering',
      contentVersion: 1,
      level: CurriculumLevel.level4Dom,
      moduleId: 'l4_m4_forms_rendering',
      moduleTitle: 'Module 4: Forms, Rendering & Safe Updates',
      orderIndex: 23,
      title: 'Forms That Respond Clearly',
      subtitle: 'Validate input and update a page without losing meaning',
      estimatedMinutes: 16,
      analogy: 'A form is like a helpful front desk: labels explain each question, rules catch missing details, and a clear reply tells the visitor what happened. Rendering is the browser arranging the updated page; JavaScript can request a change, but the browser chooses when to paint it.',
      tokenDefinitions: {
        'label':
            'Visible text programmatically associated with a form control.',
        'name': 'A control key used when form data is collected or submitted.',
        'value': 'The current string held by a form control.',
        'required': 'An HTML constraint that rejects an empty value.',
        'checkValidity': 'Checks constraints and returns true or false without showing browser feedback.',
        'reportValidity': 'Checks constraints and asks the browser to present validation feedback.',
        'submit event': 'An event fired when a form is submitted through its normal interaction.',
        'preventDefault': 'Stops the browser’s default action for this event, such as navigating on submit.',
        'FormData': 'A browser object that gathers successful named controls from a form.',
        'textContent': 'A safe way to put a string into an element as text.',
        'DocumentFragment': 'A lightweight node container used to assemble children before attaching them.',
        'requestAnimationFrame': 'Asks the browser to run a callback before a future repaint; it is not a fixed-delay timer.',
      },
      keyTerms: {
        'Constraint validation': 'Browser checks based on rules such as required, type, min, and max.',
        'Accessible name': 'The name assistive technology can use to identify a control, often supplied by its label.',
        'Render': 'The browser’s work to calculate layout and draw visible pixels after page state changes.',
        'Batch update': 'Prepare several nodes, then attach them together to keep code and tree changes organized.',
      },
      introduction: 'Forms turn user input into useful page state. Give every control a real label and a name, choose suitable input types, and let built-in constraints handle common checks. JavaScript can add custom rules and a helpful inline response, but client-side validation is not a security boundary: a server must validate data it receives too.',
      problemSolved: 'A clear form prevents avoidable mistakes and tells people what to fix. Safe, small DOM updates keep the feedback understandable and avoid treating typed text as markup.',
      whyJsNeedsIt: 'Apps often collect search terms, settings, or short messages. JavaScript reads the submitted controls, validates any extra rules, and updates the interface while preserving the user’s context.',
      commonMisunderstandings: [
        'A placeholder is an example value, not a lasting replacement for a visible label.',
        'A control needs a name to be included in FormData; an id alone does not provide the submitted key.',
        'checkValidity reports a Boolean; reportValidity asks the browser to show its constraint feedback.',
        'preventDefault only cancels the browser action for that event; it does not validate or save data by itself.',
        'Client validation helps users but can be bypassed, so trusted servers validate again.',
        'Changing the DOM does not mean pixels are painted immediately. Avoid claiming a fixed paint time.',
        'DocumentFragment helps stage nodes, but it is not a magic speed switch for every page.',
        'Never put user input into innerHTML just to make a page update.',
      ],
      mentalModel: MentalModelDiagram(
        title: 'Input to helpful response',
        caption: 'Keep each step visible so errors are understandable and recoverable.',
        asciiOrSteps: 'labelled controls → browser constraints → submit handler → safe status update → browser renders',
        connections: 'Module 3 creates and changes nodes. This module applies those APIs to form input and feedback.',
        steps: [
          'Give each control a visible label, a stable name, and an appropriate type.',
          'Use required, type, min, or max for common constraints; add custom rules only when needed.',
          'Handle submit, read named values, and prevent navigation only when the page handles the action itself.',
          'Show a clear result with textContent or prepared nodes, then let the browser render the changed state.',
        ],
      ),
      demoCode: '''const form = document.querySelector('#join');
const nameField = form.elements.namedItem('displayName');
const status = document.querySelector('#status');
form.addEventListener('submit', (event) => {
  event.preventDefault();
  const data = new FormData(form);
  status.textContent = `Welcome, \${data.get('displayName').trim()}!`;
});
console.log(nameField.required, form.checkValidity());''',
      demoLineNotes: [
        CodeLineNote(
          lineLabel: 'Line 1',
          explanation: 'The form is selected by its id.',
        ),
        CodeLineNote(
          lineLabel: 'Line 2',
          explanation:
              'The named control is retrieved from the form’s controls.',
        ),
        CodeLineNote(
          lineLabel: 'Line 3',
          explanation: 'A nearby live status element will receive feedback.',
        ),
        CodeLineNote(
          lineLabel: 'Line 4',
          explanation:
              'The handler runs when normal form submission is attempted.',
        ),
        CodeLineNote(
          lineLabel: 'Line 5',
          explanation:
              'The demo handles the response itself instead of navigating.',
        ),
        CodeLineNote(
          lineLabel: 'Line 6',
          explanation: 'FormData collects controls that have names.',
        ),
        CodeLineNote(
          lineLabel: 'Line 7',
          explanation: 'The value is trimmed and inserted as text, not HTML.',
        ),
        CodeLineNote(
          lineLabel: 'Line 8',
          explanation:
              'The required flag and current form validity are printed.',
        ),
      ],
      demoExpectedOutput: 'true false',
      demoWhyItOccurs: 'The fixture starts with an empty required field. The browser reports the control as required and the form as invalid. For a real submit attempt, built-in constraint validation runs before the submit event; only valid input reaches this handler, which prevents navigation and shows inline feedback.',
      workedExamples: [
        WorkedExample(
          title: 'Read submitted values by name',
          code: '''const form = document.createElement('form');
const field = document.createElement('input');
field.name = 'topic';
field.value = '  DOM trees  ';
form.append(field);
const values = new FormData(form);
console.log(values.has('topic'));
console.log(values.get('topic').trim());''',
          expectedOutput: 'true\nDOM trees',
          explanation: 'FormData uses the control name as a key. Trimming is an explicit data-cleaning choice; it does not change the input until assigned back.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'An unattached form provides a local example.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'An input control is created.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'The name makes the control eligible for FormData.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'The current value includes surrounding spaces.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'The control is placed inside its form.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: 'FormData snapshots successful named controls.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation: 'has checks whether the key was collected.',
            ),
            CodeLineNote(
              lineLabel: 'Line 8',
              explanation: 'The retrieved string is trimmed for this display.',
            ),
          ],
        ),
        WorkedExample(
          title: 'Stage a list before attaching it',
          code: '''const list = document.createElement('ul');
const batch = document.createDocumentFragment();
for (const label of ['Read', 'Practice', 'Review']) {
  const item = document.createElement('li');
  item.textContent = label;
  batch.append(item);
}
list.append(batch);
console.log(list.children.length, list.textContent);''',
          expectedOutput: '3 ReadPracticeReview',
          explanation: 'The items are prepared in a fragment, then appended to the list. Appending moves its children into the list; the fragment itself becomes empty.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'A destination list is created.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'The fragment is a temporary container for nodes.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'The loop visits each short label.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'A list item is created for the current label.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'The label becomes literal text.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: 'The item is staged in the fragment.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation: 'The loop body ends before the next label.',
            ),
            CodeLineNote(
              lineLabel: 'Line 8',
              explanation:
                  'The staged children move into the destination list.',
            ),
            CodeLineNote(
              lineLabel: 'Line 9',
              explanation:
                  'The log shows the child count and concatenated text.',
            ),
          ],
        ),
      ],
      prediction: PredictionPrompt(
        question: 'What does FormData.get return for a control with no name?',
        code: '''const form = document.createElement('form');
const field = document.createElement('input');
field.value = 'hello';
form.append(field);
console.log(new FormData(form).get('message'));''',
        options: ['hello', 'null', 'undefined', 'An empty string'],
        correctIndex: 1,
        whyItOccurs: 'FormData only collects successful named controls. This control has a value but no name, so the requested key is absent and get returns null.',
        wrongOptionFeedback: {
          0: 'A value alone does not create a FormData key; controls need names.',
          2: 'FormData.get returns null when that key is missing.',
          3: 'A missing key is different from a named control with an empty value.',
        },
      ),
      experiment: ExperimentPrompt(
        instructions: 'Enter a short name and submit. Try an empty value, then a name containing angle brackets. The required rule blocks the empty case; the reply displays typed characters as text.',
        starterHtml: '<form id="join"><label for="name">Your name</label><input id="name" name="displayName" required><button>Join</button></form><p id="status" role="status"></p>',
        starterCss: 'body { font: 16px sans-serif; padding: 16px; } input, button { min-height: 44px; margin: 6px; } #status { padding: 8px; }',
        starterJs: '''const form = document.querySelector('#join');
const status = document.querySelector('#status');
form.addEventListener('submit', (event) => {
  event.preventDefault();
  const data = new FormData(form);
  status.textContent = `Welcome, \${data.get('displayName').trim()}!`;
});''',
        thingsToTry: [
          'Submit without typing. Compare the browser’s required-field feedback with the JavaScript success message.',
          'Submit <b>Sam</b>. Inspect the status text and confirm the b element was not created.',
        ],
      ),
      explanationSummary: 'Label controls, give them names, use browser constraints for ordinary checks, and handle submit deliberately. Update the page with text or prepared nodes. The browser schedules layout and paint after DOM changes.',
      underlyingRule: 'FormData gathers successful named controls. Constraint validation reports whether declared rules pass. DOM changes update the document model, while rendering and painting are scheduled by the browser rather than guaranteed at a fixed JavaScript line.',
      howToApplyElsewhere: 'For a search, settings screen, or signup, keep labels visible, explain errors near the relevant control, preserve what the user typed, and validate again wherever data is trusted or stored.',
      exercises: [
        LessonExercise(
          id: 'l4_forms_ex1',
          type: AssessmentType.multipleChoice,
          conceptTag: 'form_accessibility',
          learningObjective: 'Choose a reliable label for a form control.',
          instructions: 'Which markup connects visible text to the input so clicking the text focuses the control?',
          options: [
            '<label for="email">Email</label><input id="email">',
            '<input placeholder="Email">',
            '<div>Email</div><input>',
            '<label>Email</label><input id="email">',
          ],
          correctOptionIndex: 0,
          wrongOptionFeedback: {
            1: 'Placeholder text can disappear and is not a substitute for a label.',
            2: 'A nearby div has no programmatic relationship to the input.',
            3: 'The label needs a matching for value or must wrap the input.',
          },
          hints: [
            'The label needs a programmatic association, not only visual proximity.',
            'Match the label for attribute to the input id.',
          ],
          explanation: 'The matching for/id pair associates the visible label with the control and makes the label clickable.',
        ),
        LessonExercise(
          id: 'l4_forms_ex2',
          type: AssessmentType.codeCompletion,
          conceptTag: 'safe_form_rendering',
          learningObjective: 'Append user text as a safe list item.',
          instructions: 'Complete addChoice(list, value): create an li, put value in it as text, append it, and return it.',
          starterCode: 'function addChoice(list, value) {\n  // create, fill safely, append, return\n}',
          behavioralTests: [
            BehavioralTestCase(
              description: 'keeps submitted text literal',
              assertionScript: 'const list = document.createElement("ul"); const item = addChoice(list, "<i>Choice</i>"); return item === list.firstElementChild && item.textContent === "<i>Choice</i>" && item.children.length === 0;',
            ),
          ],
          hints: [
            'Create an li node and assign its textContent.',
            'Append the node, then return the same item.',
          ],
          referenceSolution: 'function addChoice(list, value) {\n  const item = document.createElement("li");\n  item.textContent = value;\n  list.append(item);\n  return item;\n}',
          explanation: 'textContent preserves the user string as text, and append adds the completed item to the requested list.',
        ),
      ],
    ),
  ],
);
