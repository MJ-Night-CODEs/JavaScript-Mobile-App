import '../../domain/curriculum_models.dart';

/// Level 4, Module 2: DOM selection, traversal, and collection behavior.
final CurriculumModule level4Module2 = CurriculumModule(
  id: 'l4_m2_finding_traversing_nodes',
  level: CurriculumLevel.level4Dom,
  title: 'Module 2: Finding and Traversing Nodes',
  description:
      'Select nodes by CSS selectors and move through their relationships.',
  lessons: const [
    Lesson(
      id: 'l4_finding_traversing_nodes',
      contentVersion: 1,
      level: CurriculumLevel.level4Dom,
      moduleId: 'l4_m2_finding_traversing_nodes',
      moduleTitle: 'Module 2: Finding and Traversing Nodes',
      orderIndex: 21,
      title: 'Find a Node, Then Follow Its Neighbors',
      subtitle: 'Use selectors, ancestors, siblings, and the right collection',
      estimatedMinutes: 15,
      analogy: 'A selector is like a set of directions for finding a room in a building. Once inside, parent, child, and sibling links help you move through nearby rooms. A static collection is a snapshot; a live collection is like a guest list that updates as people arrive.',
      tokenDefinitions: {
        'querySelector': 'Document or element method: returns the first matching element, or null.',
        'querySelectorAll':
            'Method: returns a static NodeList containing all current matches.',
        'getElementsByClassName': 'Method: returns a live HTMLCollection that updates when matching classes change.',
        'getElementsByTagName':
            'Method: returns a live HTMLCollection of matching tag elements.',
        'closest': 'Element method: checks this element and then ancestors for the nearest selector match.',
        'parentElement':
            'Property: returns the parent when that parent is an element.',
        'children': 'Property: lists an element’s child elements.',
        'nextElementSibling':
            'Property: returns the next sibling that is an element.',
        'document': 'Browser object: represents the current page’s DOM tree.',
        'window': 'Browser global: represents the current browsing context and exposes its document.',
      },
      keyTerms: {
        'Selector': 'A CSS pattern used to find matching elements.',
        'querySelector': 'Returns the first matching element or null.',
        'NodeList': 'A collection of nodes; querySelectorAll returns a static NodeList.',
        'HTMLCollection': 'A collection of elements; many document getElementsBy methods return a live collection.',
        'Traversal': 'Moving through parent, child, and sibling relationships in the DOM.',
        'Live collection':
            'A collection whose members change as the document changes.',
      },
      introduction: 'The document and its elements provide selector methods. querySelector finds the first match; querySelectorAll returns all current matches. DOM properties such as parentElement, children, and nextElementSibling support traversal. Some older getElementsBy methods return live collections that reflect later changes.',
      problemSolved: 'Selectors locate relevant elements without manually scanning every node. Traversal is useful when an event begins on a child but the code needs a surrounding component or a related sibling.',
      whyJsNeedsIt: 'DOM scripts often need to find the right element, check whether it exists, and navigate from it to related content. Knowing whether a collection is live or static avoids confusing behavior while changing the page.',
      commonMisunderstandings: [
        'querySelector returns only the first match; querySelectorAll returns all matches at the time it is called.',
        'querySelectorAll is static; getElementsByClassName and getElementsByTagName return live HTMLCollections.',
        'A selector that finds no element returns null, so code should check before reading its properties.',
        'parentElement skips non-element parents; parentNode can return other node kinds such as a Document.',
        'Live collections can change while code is looping over them if the DOM is modified.',
      ],
      mentalModel: MentalModelDiagram(
        title: 'Select a starting point, then traverse',
        caption: 'Know both what matches and when the collection updates.',
        asciiOrSteps: 'document/element + selector → match or collection → parent/children/sibling/closest',
        connections: 'The DOM tree from Module 1 supplies the relationships used for traversal.',
        steps: [
          'Start from document or a known element subtree.',
          'Use a CSS selector to find the first match or a group of matches.',
          'Check that a single result is not null before using it.',
          'Traverse related nodes and remember whether the collection is static or live.',
        ],
      ),
      demoCode:
          '''const doc = document.implementation.createHTMLDocument('Lessons');
const list = doc.createElement('ul');
list.id = 'lessons';
for (const name of ['DOM', 'Events', 'Storage']) {
  const item = doc.createElement('li');
  item.className = name === 'Events' ? 'lesson active' : 'lesson';
  item.textContent = name;
  list.append(item);
}
doc.body.append(list);
console.log(doc.querySelectorAll('#lessons > .lesson').length);
console.log(doc.querySelector('#lessons .active').textContent);''',
      demoLineNotes: [
        CodeLineNote(
          lineLabel: 'Line 1',
          explanation: 'A separate document is created so the example can query its own tree.',
        ),
        CodeLineNote(
          lineLabel: 'Line 2',
          explanation: 'An unordered list element is created.',
        ),
        CodeLineNote(
          lineLabel: 'Line 3',
          explanation:
              'The list receives an id that can be used by a selector.',
        ),
        CodeLineNote(
          lineLabel: 'Line 4',
          explanation:
              'The loop supplies three lesson names to turn into list items.',
        ),
        CodeLineNote(
          lineLabel: 'Line 5',
          explanation: 'Each loop creates one li element.',
        ),
        CodeLineNote(
          lineLabel: 'Line 6',
          explanation: 'Events gets the active class; each item also has the lesson class.',
        ),
        CodeLineNote(
          lineLabel: 'Line 7',
          explanation: 'The current name becomes literal text inside the item.',
        ),
        CodeLineNote(
          lineLabel: 'Line 8',
          explanation: 'The item becomes a child of the list.',
        ),
        CodeLineNote(
          lineLabel: 'Line 9',
          explanation: 'This brace ends the loop.',
        ),
        CodeLineNote(
          lineLabel: 'Line 10',
          explanation: 'The completed list is attached to the document body.',
        ),
        CodeLineNote(
          lineLabel: 'Line 11',
          explanation: 'querySelectorAll finds all three lesson items and returns a static list.',
        ),
        CodeLineNote(
          lineLabel: 'Line 12',
          explanation:
              'querySelector finds the active item; textContent reads Events.',
        ),
      ],
      demoExpectedOutput: '3\nEvents',
      demoWhyItOccurs: 'The loop builds three li elements inside the list. The first selector matches all three lesson children; the second finds the one marked active.',
      workedExamples: [
        WorkedExample(
          title: 'Find a containing component and its next element',
          code: '''const doc = new DOMParser().parseFromString('<article id="card"><h2>Map</h2><button>Open</button><p>Details</p></article>', 'text/html');
const button = doc.querySelector('button');
console.log(button.closest('article').id);
console.log(button.parentElement.tagName);
console.log(button.nextElementSibling.tagName);''',
          expectedOutput: 'card\nARTICLE\nP',
          explanation: 'closest travels from the button upward to its article. parentElement finds its direct parent, and nextElementSibling skips to the following element.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'The browser parses an article with a heading, button, and paragraph.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'The selector finds the button element.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation:
                  'closest finds the article ancestor and reads its id.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'The button’s direct element parent is article.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'The next element sibling after button is p; whitespace text nodes are skipped.',
            ),
          ],
        ),
        WorkedExample(
          title: 'A static snapshot and a live collection differ',
          code: '''const doc = document.implementation.createHTMLDocument('Collections');
const list = doc.createElement('ul');
doc.body.append(list);
list.append(doc.createElement('li'));
const snapshot = list.querySelectorAll('li');
const live = list.getElementsByTagName('li');
list.append(doc.createElement('li'));
console.log(snapshot.length, live.length);''',
          expectedOutput: '1 2',
          explanation: 'querySelectorAll keeps the one match it found earlier. The tag-name HTMLCollection is live and includes the newly added item.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation:
                  'This creates a separate document for the collection test.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'An empty list element is created.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'The list is attached to the document.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'The list receives its first li child.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'The static NodeList captures the one item currently present.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation:
                  'The live HTMLCollection will reflect future matching items.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation: 'A second item is appended after both collections were obtained.',
            ),
            CodeLineNote(
              lineLabel: 'Line 8',
              explanation: 'The snapshot stays at one while the live collection now contains two.',
            ),
          ],
        ),
      ],
      prediction: PredictionPrompt(
        question: 'What do the static and live collections report after adding a second item?',
        code: '''const doc = document.implementation.createHTMLDocument('Demo');
const list = doc.createElement('ul');
list.append(doc.createElement('li'));
const fixed = list.querySelectorAll('li');
const updating = list.getElementsByTagName('li');
list.append(doc.createElement('li'));
console.log(fixed.length, updating.length);''',
        options: ['2 2', '1 2', '1 1', '2 1'],
        correctIndex: 1,
        whyItOccurs: 'The querySelectorAll result remains a snapshot of one item; the live tag-name collection reflects the second item.',
        wrongOptionFeedback: {
          0: 'The fixed NodeList does not update after it is created.',
          2: 'The live HTMLCollection sees the newly appended element.',
          3: 'The fixed and live collections update in opposite ways from this choice.',
        },
      ),
      experiment: ExperimentPrompt(
        instructions: 'Tap a lesson row. The listener uses closest to find the row from the nested button, then selects a matching group and updates a count.',
        starterHtml: '<ul id="lessons"><li class="lesson"><span>DOM basics</span><button type="button">Select</button></li><li class="lesson"><span>Events</span><button type="button">Select</button></li></ul><p id="count">Selected: none</p>',
        starterCss: 'body { font-family: sans-serif; padding: 16px; } .lesson { padding: 8px; border-bottom: 1px solid #9aa; } button { min-height: 48px; } .selected { background: #dce8ff; }',
        starterJs: '''const lessons = document.querySelectorAll('.lesson');
document.querySelector('#lessons').addEventListener('click', event => {
  const row = event.target.closest('.lesson');
  if (!row) return;
  lessons.forEach(item => item.classList.remove('selected'));
  row.classList.add('selected');
  document.querySelector('#count').textContent = `Selected: \${row.querySelector('span').textContent}`;
});''',
        thingsToTry: [
          'Click each button and inspect how closest finds its containing li.',
          'Add a lesson after obtaining the querySelectorAll result and check whether the saved list length changes.',
        ],
      ),
      explanationSummary: 'Use CSS selectors to find elements, then traverse their parent, child, and sibling links. querySelectorAll gives a static snapshot; many getElementsBy methods return live HTMLCollections.',
      underlyingRule: 'A selector method scopes its search to document or the element on which it is called. A static collection does not change after creation; a live collection reflects subsequent DOM changes.',
      howToApplyElsewhere: 'Guard against a null single match, scope selectors to a component when possible, use closest for event delegation, and convert a live collection to an array before modifying the DOM in a loop.',
      exercises: [
        LessonExercise(
          id: 'l4_traversal_ex1',
          type: AssessmentType.multipleChoice,
          conceptTag: 'static_live_collection',
          learningObjective:
              'Identify which DOM collection updates after insertion.',
          instructions: 'Which collection returned by these APIs is static?',
          options: [
            'querySelectorAll results',
            'getElementsByClassName results',
            'getElementsByTagName results',
            'All of them update live',
          ],
          correctOptionIndex: 0,
          wrongOptionFeedback: {
            1: 'getElementsByClassName returns a live HTMLCollection.',
            2: 'getElementsByTagName returns a live HTMLCollection.',
            3: 'querySelectorAll returns a static NodeList.',
          },
          hints: [
            'Static means the result does not refresh after later DOM changes.',
            'querySelectorAll returns a snapshot of current matches.',
          ],
          explanation: 'The NodeList from querySelectorAll is static; the named getElementsBy collections are live.',
        ),
        LessonExercise(
          id: 'l4_traversal_ex2',
          type: AssessmentType.codeCompletion,
          conceptTag: 'dom_selector_guard',
          learningObjective:
              'Select a matching element and handle no match safely.',
          instructions: 'Complete `readTitle(root)` to find the first h2 inside root and return its text, or an empty string if no h2 exists.',
          starterCode: 'function readTitle(root) {\n  // select h2 and guard against no match\n}',
          behavioralTests: [
            BehavioralTestCase(
              description: 'reads the selected heading text',
              assertionScript: 'const root = document.createElement("div"); const heading = document.createElement("h2"); heading.textContent = "Map"; root.append(heading); return readTitle(root) === "Map";',
            ),
            BehavioralTestCase(
              description: 'returns empty text when missing',
              assertionScript:
                  'return readTitle(document.createElement("div")) === "";',
            ),
          ],
          hints: [
            'querySelector returns null when there is no matching element.',
            'Check the result before reading textContent.',
          ],
          referenceSolution: 'function readTitle(root) {\n  const heading = root.querySelector("h2");\n  return heading ? heading.textContent : "";\n}',
          explanation: 'The selector is scoped to root. The null guard prevents code from reading textContent from a missing element.',
        ),
      ],
    ),
  ],
);
