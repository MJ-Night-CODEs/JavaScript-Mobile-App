import '../../domain/curriculum_models.dart';

/// Level 4, Module 3: create, update, move, and remove browser DOM elements.
final CurriculumModule level4Module3 = CurriculumModule(
  id: 'l4_m3_creating_updating_page',
  level: CurriculumLevel.level4Dom,
  title: 'Module 3: Creating and Updating the Page',
  description: 'Change DOM structure and state with safe browser APIs.',
  lessons: const [
    Lesson(
      id: 'l4_creating_updating_page',
      contentVersion: 2,
      level: CurriculumLevel.level4Dom,
      moduleId: 'l4_m3_creating_updating_page',
      moduleTitle: 'Module 3: Creating and Updating the Page',
      orderIndex: 22,
      title: 'Build the Page with DOM Methods',
      subtitle: 'Create elements, update state, and insert text safely',
      estimatedMinutes: 15,
      analogy: 'Updating a page is like arranging cards on a board. createElement makes a card, append places it, replaceWith swaps it, and remove takes it away. Attributes and classes add labels. textContent writes a literal message instead of asking the browser to interpret it as new HTML.',
      tokenDefinitions: {
        'createElement': 'Document method: creates an element node that is not attached yet.',
        'append': 'Method: inserts one or more nodes at the end of a parent.',
        'replaceWith':
            'Method: replaces an element in its parent with another node.',
        'remove': 'Method: removes an element from its parent.',
        'setAttribute': 'Method: sets a named attribute string on an element.',
        'dataset':
            'Property: reads or writes string values from data-* attributes.',
        'classList': 'Property: provides methods for adding, removing, toggling, and checking CSS classes.',
        'style': 'Property: accesses an element’s inline style declarations.',
        'textContent':
            'Property: reads or writes text without parsing the value as HTML.',
        'innerHTML': 'Property: parses or serializes markup; never place untrusted text into it.',
      },
      keyTerms: {
        'Mutation':
            'A change to the DOM tree, node content, attributes, or state.',
        'Attribute': 'A named string value associated with an element.',
        'dataset': 'A JavaScript mapping for an element’s data-* attributes.',
        'classList': 'A token list for changing CSS classes without replacing the whole class attribute.',
        'textContent': 'A property for inserting literal text as text nodes.',
        'innerHTML': 'A property that parses a string as HTML markup and can expose injection risk.',
      },
      introduction: 'JavaScript can create elements, set text and attributes, add classes, attach children, replace nodes, and remove them. These methods work on the live DOM. To display a message, textContent treats a string as text. innerHTML parses its value as markup, so untrusted strings can become active elements or scripts and should not be inserted that way.',
      problemSolved: 'DOM methods let an interface respond to data and user actions while keeping the document structure understandable. Safe insertion avoids turning a user-controlled string into executable or unexpected markup.',
      whyJsNeedsIt: 'Interactive pages update only the part that changed: adding a list item, marking a step complete, or showing an error. Separating structure, classes, and text makes those updates easier to review and style.',
      commonMisunderstandings: [
        'A created element is not part of the visible document until it is attached to a connected parent.',
        'dataset values are strings, even when they look like numbers or Booleans.',
        'classList.toggle changes a class token; it does not replace the element’s content.',
        'textContent displays angle brackets literally rather than parsing tags.',
        'innerHTML parses markup and is unsafe for untrusted strings; prefer createElement and textContent.',
        'Inline style changes are possible, but reusable visual states usually belong in CSS classes.',
      ],
      mentalModel: MentalModelDiagram(
        title: 'Create, configure, attach, then update',
        caption: 'A node can be prepared off-page before it is inserted.',
        asciiOrSteps: 'create node → set text/attributes/classes → attach to parent → update, replace, or remove',
        connections: 'Selectors and traversal from Module 2 help locate the parent and target elements to change.',
        steps: [
          'Create an element node with document.createElement.',
          'Set literal text, data attributes, accessible attributes, and CSS classes.',
          'Append or replace the node in the right parent.',
          'Update a class or text state later, or remove the node when it is no longer needed.',
        ],
      ),
      demoCode: '''const notice = document.createElement('p');
notice.dataset.state = 'ready';
notice.classList.add('notice');
notice.setAttribute('aria-live', 'polite');
notice.textContent = 'Ready to begin';
document.body.append(notice);
notice.style.color = 'navy';
console.log(notice.dataset.state, notice.classList.contains('notice'));
console.log(notice.textContent);''',
      demoLineNotes: [
        CodeLineNote(
          lineLabel: 'Line 1',
          explanation: 'A paragraph element is created but is not attached to the page yet.',
        ),
        CodeLineNote(
          lineLabel: 'Line 2',
          explanation: 'A data-state attribute with the string value ready is set through dataset.',
        ),
        CodeLineNote(
          lineLabel: 'Line 3',
          explanation:
              'The notice class is added without replacing other classes.',
        ),
        CodeLineNote(
          lineLabel: 'Line 4',
          explanation: 'An aria-live attribute tells assistive technology that this region may update.',
        ),
        CodeLineNote(
          lineLabel: 'Line 5',
          explanation: 'textContent adds the literal message as text.',
        ),
        CodeLineNote(
          lineLabel: 'Line 6',
          explanation:
              'The configured paragraph is attached to the live document body.',
        ),
        CodeLineNote(
          lineLabel: 'Line 7',
          explanation: 'A direct inline color is set for this small demonstration; reusable styles usually belong in CSS.',
        ),
        CodeLineNote(
          lineLabel: 'Line 8',
          explanation: 'The log shows the data attribute and whether the class token is present.',
        ),
        CodeLineNote(
          lineLabel: 'Line 9',
          explanation: 'The paragraph’s text content is displayed.',
        ),
      ],
      demoExpectedOutput: 'ready true\nReady to begin',
      demoWhyItOccurs: 'The script creates and configures the paragraph, attaches it, and then reads its data and text. The DOM class API reports that notice is present.',
      workedExamples: [
        WorkedExample(
          title: 'Replace an item, then remove it',
          code: '''const root = document.createElement('div');
const oldItem = document.createElement('p');
oldItem.textContent = 'Draft';
root.append(oldItem);
const newItem = document.createElement('p');
newItem.textContent = 'Published';
oldItem.replaceWith(newItem);
console.log(root.firstElementChild.textContent);
newItem.remove();
console.log(root.children.length);''',
          expectedOutput: 'Published\n0',
          explanation: 'replaceWith swaps a node in its parent. remove detaches the replacement, leaving the root with no child elements.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'A container is created to hold the example nodes.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'The first paragraph node is created.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'The draft label is stored as literal text.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'The draft node is attached to root.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'A replacement paragraph is created.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: 'The replacement gets its text.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation: 'The old node is replaced at its current position.',
            ),
            CodeLineNote(
              lineLabel: 'Line 8',
              explanation: 'The new first child displays Published.',
            ),
            CodeLineNote(
              lineLabel: 'Line 9',
              explanation: 'The new node removes itself from the parent.',
            ),
            CodeLineNote(
              lineLabel: 'Line 10',
              explanation: 'With no children left, this displays zero.',
            ),
          ],
        ),
        WorkedExample(
          title: 'Treat a tag-looking string as text',
          code: '''const safe = document.createElement('div');
safe.textContent = '<strong>Not a tag</strong>';
console.log(safe.children.length);
console.log(safe.textContent);
const trusted = document.createElement('div');
trusted.innerHTML = '<strong>Markup</strong>';
console.log(trusted.firstElementChild.tagName);''',
          expectedOutput: '0\n<strong>Not a tag</strong>\nSTRONG',
          explanation: 'textContent keeps the angle-bracket string literal. innerHTML parses the hard-coded trusted lesson string into a strong element; never use it with untrusted input.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation:
                  'A container for the literal text example is created.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'The tag-looking value is inserted as text, not parsed into an element.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'No child elements were created by textContent.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation:
                  'The exact literal string is still readable as text.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation:
                  'A separate container is used for trusted static markup.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: 'innerHTML parses the hard-coded markup into a strong element; user input must not be inserted this way.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation:
                  'The parser-created child element has the tag name STRONG.',
            ),
          ],
        ),
      ],
      prediction: PredictionPrompt(
        question: 'How many child elements exist after assigning this string?',
        code: '''const label = document.createElement('p');
label.textContent = '<em>Study</em>';
console.log(label.children.length, label.textContent);''',
        options: ['1 <em>Study</em>', '0 <em>Study</em>', '1 Study', '0 Study'],
        correctIndex: 1,
        whyItOccurs: 'textContent stores the angle-bracket characters as text, so there is no em child element.',
        wrongOptionFeedback: {
          0: 'A tag-looking string is not parsed when assigned with textContent.',
          2: 'textContent does not strip the literal tag characters from the string.',
          3: 'The tag syntax is still part of the displayed text.',
        },
      ),
      experiment: ExperimentPrompt(
        instructions: 'Tap the button to add a status item. Tap it again to toggle its class. Inspect the text and class without replacing the list markup.',
        starterHtml: '<button id="add" type="button">Add status</button><ul id="statuses"></ul>',
        starterCss: 'body { font-family: sans-serif; padding: 16px; } button { min-height: 48px; } .status { padding: 8px; } .complete { color: #17653b; background: #dff4e7; }',
        starterJs: '''const button = document.querySelector('#add');
const list = document.querySelector('#statuses');
button.addEventListener('click', () => {
  let item = list.querySelector('.status');
  if (!item) {
    item = document.createElement('li');
    item.classList.add('status');
    item.dataset.state = 'waiting';
    item.textContent = '<strong>Waiting</strong> as text';
    list.append(item);
  } else {
    item.classList.toggle('complete');
    item.dataset.state = item.classList.contains('complete') ? 'complete' : 'waiting';
  }
  console.log(item.dataset.state, item.children.length);
});''',
        thingsToTry: [
          'Tap twice and compare classList with dataset.state.',
          'Change textContent to a real user-provided string containing angle brackets and confirm no element is created.',
        ],
      ),
      explanationSummary: 'Create nodes, configure their attributes and classes, then attach them. Use textContent for literal or user-provided text; use innerHTML only for trusted markup.',
      underlyingRule: 'DOM insertion methods move or attach node objects. textContent creates text; innerHTML parses markup. Attributes and class tokens can be changed independently of the node structure.',
      legacyComparison: LegacyComparison(
        bookChapter: 'Chapters 5–6, Background Effects and the DOM',
        legacyCode: r'''// Book-era style (paraphrased)
// <A HREF="/" onmouseover="document.bgColor='green'">Green</A>
document.bgColor = "green";
document.write("<P>Welcome, " + visitorName + "</P>");
document.myForm.myField.value = "";''',
        modernCode: r'''// Today
document.body.classList.add('theme-green');   // style lives in CSS
const message = document.createElement('p');
message.textContent = `Welcome, ${visitorName}`; // never parsed as HTML
document.querySelector('#messages').append(message);
document.querySelector('#my-field').value = '';''',
        whatChanged: [
          'document.bgColor is a deprecated leftover. Toggling a CSS class keeps colors in the stylesheet, where themes, dark mode and contrast are managed.',
          'Building markup by joining strings with document.write lets a name such as <img onerror=…> run as code (XSS). createElement plus textContent treats it as plain text.',
          'document.write after the page has loaded replaces the entire document. append changes only the element you choose.',
          'Reaching elements through document.formName.fieldName depends on old name lookups. querySelector with an id or label-linked control is explicit.',
          'Hover-only effects (onmouseover) do not exist on touch screens. Use buttons and focus styles that work for touch, mouse and keyboard.',
        ],
      ),
      howToApplyElsewhere: 'Build a small node, set accessible text and state classes, then append it. Prefer CSS classes for visual states and keep untrusted values in textContent rather than markup parsing APIs.',
      exercises: [
        LessonExercise(
          id: 'l4_mutation_ex1',
          type: AssessmentType.multipleChoice,
          conceptTag: 'safe_text_insertion',
          learningObjective: 'Choose a safe method to display untrusted text.',
          instructions: 'A name entered by a user may include angle brackets. Which API displays it literally as text?',
          options: ['textContent', 'innerHTML', 'outerHTML', 'document.write'],
          correctOptionIndex: 0,
          wrongOptionFeedback: {
            1: 'innerHTML parses the value as markup and should not receive untrusted text.',
            2: 'outerHTML parses and replaces the element markup.',
            3: 'document.write is an unsafe legacy pattern and can replace the document.',
          },
          hints: [
            'The goal is to create text, not new elements.',
            'textContent treats angle brackets as ordinary characters.',
          ],
          explanation: 'textContent inserts literal text. It does not ask the HTML parser to interpret user characters as tags.',
        ),
        LessonExercise(
          id: 'l4_mutation_ex2',
          type: AssessmentType.codeCompletion,
          conceptTag: 'create_and_append_node',
          learningObjective: 'Build and attach an item using DOM methods.',
          instructions: 'Complete `addItem(list, message)` to create an li, put message in its text, append it, and return it.',
          starterCode: 'function addItem(list, message) {\n  // create, fill, append, and return an li\n}',
          behavioralTests: [
            BehavioralTestCase(
              description: 'attaches a safe text item',
              assertionScript: 'const list = document.createElement("ul"); const item = addItem(list, "<b>Text</b>"); return list.firstElementChild === item && item.tagName === "LI" && item.textContent === "<b>Text</b>" && item.children.length === 0;',
            ),
          ],
          hints: [
            'Create the li with document.createElement.',
            'Set textContent, append it to list, and return the same node.',
          ],
          referenceSolution: 'function addItem(list, message) {\n  const item = document.createElement("li");\n  item.textContent = message;\n  list.append(item);\n  return item;\n}',
          explanation: 'The message stays literal text, and append places the new item in the requested list.',
        ),
      ],
    ),
  ],
);
