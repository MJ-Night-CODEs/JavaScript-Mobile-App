import '../../domain/curriculum_models.dart';

/// Level 4, Module 1: semantic HTML parsing into a browser DOM tree.
final CurriculumModule level4Module1 = CurriculumModule(
  id: 'l4_m1_markup_dom_tree',
  level: CurriculumLevel.level4Dom,
  title: 'Module 1: From Markup to a DOM Tree',
  description:
      'Connect semantic HTML source to elements, attributes, and text nodes.',
  lessons: const [
    Lesson(
      id: 'l4_markup_dom_tree',
      contentVersion: 1,
      level: CurriculumLevel.level4Dom,
      moduleId: 'l4_m1_markup_dom_tree',
      moduleTitle: 'Module 1: From Markup to a DOM Tree',
      orderIndex: 20,
      title: 'HTML Becomes a Tree of Nodes',
      subtitle: 'Read elements, attributes, text, and parent-child links',
      estimatedMinutes: 14,
      analogy: 'HTML is like a set of packing instructions. The browser reads the tags and builds a nested tree of labeled containers and text. CSS is a separate set of appearance rules, while JavaScript can inspect and update the live tree.',
      tokenDefinitions: {
        'DOMParser': 'Browser constructor: parses a markup string into a separate Document tree.',
        'parseFromString':
            'Method: parses the provided HTML text and returns a Document.',
        'article': 'Semantic HTML element: represents self-contained content.',
        'h2': 'Heading element: gives a section a heading in the document structure.',
        'children':
            'Element property: returns child elements, excluding text nodes.',
        'childNodes':
            'Node property: returns child elements and text/comment nodes.',
        'textContent': 'Node property: reads or writes the text inside a node.',
        'getAttribute': 'Element method: reads an attribute value from markup.',
        'createElement': 'Document method: creates a new element node.',
        'textContent =': 'Safe text update: inserts text as text instead of parsing it as markup.',
      },
      keyTerms: {
        'HTML markup': 'Text with tags and attributes that describes document structure and meaning.',
        'DOM': 'The browser object model of a document, represented as connected nodes.',
        'Document': 'The node that represents a parsed HTML document.',
        'Element node': 'A node for a tag such as main, article, h2, or p.',
        'Attribute':
            'A name/value setting written on an element, such as class or id.',
        'Text node': 'A node containing text between or inside elements.',
        'Semantic HTML': 'Elements chosen for their meaning and role, not only for their appearance.',
      },
      introduction: 'HTML source is parsed by the browser into a Document Object Model tree. Tags become element nodes, attributes become values on those elements, and text becomes text nodes. CSS controls presentation and JavaScript can inspect the resulting document. The tree is related to the source but is not simply the original source string.',
      problemSolved: 'A tree makes it possible to describe relationships such as a heading inside an article or text inside a paragraph. Browser APIs use these relationships for styling, accessibility, interaction, and script updates.',
      whyJsNeedsIt: 'DOM code becomes easier to reason about when the document is seen as connected parent and child nodes. Semantic elements also give browsers and assistive technology useful structure.',
      commonMisunderstandings: [
        'The DOM is a tree of objects, not a string of HTML characters.',
        'CSS rules describe appearance; they are not normally child nodes in the document tree.',
        '`children` lists element children, while `childNodes` can also include whitespace text nodes.',
        'A browser can repair malformed markup while parsing, so the resulting DOM may differ from the exact source text.',
        'A class name has no built-in meaning unless CSS, JavaScript, or another tool uses it.',
      ],
      mentalModel: MentalModelDiagram(
        title: 'Tags nest to form parent and child nodes',
        caption: 'The browser parser turns markup into connected objects.',
        asciiOrSteps: 'HTML text → Document → elements + attributes + text nodes → parent/child tree',
        connections: 'The browser host from Level 1 supplies document parsing and DOM APIs to JavaScript.',
        steps: [
          'The browser reads HTML tokens such as start tags, end tags, and text.',
          'It creates a Document and adds element, attribute, and text data.',
          'Nested tags become parent and child element relationships.',
          'CSS and JavaScript can use the resulting structure for display and interaction.',
        ],
      ),
      demoCode: '''const markup = '<article><h2>Welcome</h2><p>Read the guide.</p></article>';
const doc = new DOMParser().parseFromString(markup, 'text/html');
const title = doc.querySelector('h2');
console.log(title.parentElement.tagName);
console.log(title.textContent);
console.log(title.parentElement.children.length);''',
      demoLineNotes: [
        CodeLineNote(
          lineLabel: 'Line 1',
          explanation: '`markup` is HTML source text with an article containing a heading and a paragraph.',
        ),
        CodeLineNote(
          lineLabel: 'Line 2',
          explanation: 'DOMParser reads the source and builds a separate HTML Document tree.',
        ),
        CodeLineNote(
          lineLabel: 'Line 3',
          explanation: 'The selector finds the heading element node in that parsed document.',
        ),
        CodeLineNote(
          lineLabel: 'Line 4',
          explanation: 'The heading’s parent is the article element, so its tag name is ARTICLE.',
        ),
        CodeLineNote(
          lineLabel: 'Line 5',
          explanation:
              'textContent reads the text node content inside the heading.',
        ),
        CodeLineNote(
          lineLabel: 'Line 6',
          explanation: 'The article has two element children: h2 and p.',
        ),
      ],
      demoExpectedOutput: 'ARTICLE\nWelcome\n2',
      demoWhyItOccurs: 'The parser turns the nested markup into element objects. The h2 is a child of article; its text becomes a text node, and its article parent has two element children.',
      workedExamples: [
        WorkedExample(
          title: 'Attributes and text nodes are different',
          code: '''const doc = new DOMParser().parseFromString('<p class="tip">Read <strong>carefully</strong>.</p>', 'text/html');
const paragraph = doc.querySelector('p');
console.log(paragraph.getAttribute('class'));
console.log(paragraph.children.length, paragraph.childNodes.length);
console.log(paragraph.querySelector('strong').textContent);''',
          expectedOutput: 'tip\n1 3\ncarefully',
          explanation: 'The class value is an attribute. The paragraph has one element child but three child nodes: text, strong element, and trailing text.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'The browser parser reads one paragraph with a class attribute, text, a nested strong element, and more text.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'The selector finds the paragraph element.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'getAttribute reads the class attribute value tip.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'children counts only the strong element; childNodes also counts the two text nodes.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation:
                  'The nested strong element contains its own text node.',
            ),
          ],
        ),
        WorkedExample(
          title: 'Create a semantic element and add safe text',
          code:
              '''const doc = document.implementation.createHTMLDocument('Demo');
const main = doc.createElement('main');
const heading = doc.createElement('h1');
heading.textContent = 'Daily notes';
main.append(heading);
doc.body.append(main);
console.log(doc.querySelector('main h1').textContent);''',
          expectedOutput: 'Daily notes',
          explanation: 'The code creates DOM nodes, places them in a parent-child structure, and assigns ordinary text. textContent does not parse its value as HTML.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation:
                  'This creates a separate HTML Document for the example.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'A main element node is created to hold the page’s central content.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation:
                  'An h1 element node is created for the main heading.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'The heading receives a text node through the safe textContent property.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'append makes heading a child of main.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: 'append makes main a child of the document body.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation: 'The combined selector finds the nested heading and reads its text.',
            ),
          ],
        ),
      ],
      prediction: PredictionPrompt(
        question: 'What do children and childNodes count for this paragraph?',
        code: '''const doc = new DOMParser().parseFromString('<p>A <em>B</em> C</p>', 'text/html');
const paragraph = doc.querySelector('p');
console.log(paragraph.children.length, paragraph.childNodes.length);''',
        options: ['1 1', '3 1', '1 3', '3 3'],
        correctIndex: 2,
        whyItOccurs: 'There is one child element, em. The text before and after it are separate text nodes, giving three child nodes total.',
        wrongOptionFeedback: {
          0: 'childNodes includes the text around em as well as the element.',
          1: 'children skips text nodes and returns only element children.',
          3: 'Only the childNodes collection includes the two text nodes.',
        },
      ),
      experiment: ExperimentPrompt(
        instructions: 'Tap the button to create and append a semantic list item. Change the message to include angle brackets and notice that textContent displays them as text instead of parsing new markup.',
        starterHtml: '<button id="add" type="button">Add note</button><main><h2>Notes</h2><ul id="notes"></ul></main>',
        starterCss: 'body { font-family: sans-serif; padding: 16px; } button { min-height: 48px; } main { border-left: 4px solid #3867c8; padding-left: 12px; }',
        starterJs: '''const button = document.querySelector('#add');
const list = document.querySelector('#notes');
button.addEventListener('click', () => {
  const item = document.createElement('li');
  item.textContent = 'A new note';
  list.append(item);
  console.log('list items', list.children.length);
});''',
        thingsToTry: [
          'Use createElement to add a second semantic element inside the list item.',
          'Set textContent to a string like <strong>literal</strong> and inspect whether it becomes an element.',
        ],
      ),
      explanationSummary: 'The browser parses markup into a DOM tree. Elements, attributes, and text nodes have different roles; child relationships describe structure. Semantic HTML gives structure meaning, while CSS controls visual presentation.',
      underlyingRule: 'Element nesting creates parent-child links. Property reads can distinguish element children from all child nodes, including text. The live DOM is the browser’s parsed and mutable model, not the original markup string.',
      howToApplyElsewhere: 'Choose tags for meaning, inspect the tree when a selector behaves unexpectedly, and use textContent for literal user-provided text. Keep structure, presentation, and behavior in their appropriate HTML, CSS, and JavaScript layers.',
      exercises: [
        LessonExercise(
          id: 'l4_dom_tree_ex1',
          type: AssessmentType.multipleChoice,
          conceptTag: 'dom_node_types',
          learningObjective: 'Distinguish element nodes from text nodes.',
          instructions: 'In `<p>Hello <strong>world</strong></p>`, what does `paragraph.children` contain?',
          options: [
            'Only the strong element.',
            'The text Hello and the strong element.',
            'All characters in the HTML source.',
            'The p element itself.',
          ],
          correctOptionIndex: 0,
          wrongOptionFeedback: {
            1: 'children includes element nodes only; use childNodes to include text nodes.',
            2: 'The DOM collection contains nodes, not the source markup string.',
            3: 'children lists the current element’s child elements, not itself.',
          },
          hints: [
            'Compare children with childNodes.',
            'A strong tag creates one child element; surrounding words are text nodes.',
          ],
          explanation: 'children includes only the strong element. The surrounding text appears in childNodes.',
        ),
        LessonExercise(
          id: 'l4_dom_tree_ex2',
          type: AssessmentType.codeCompletion,
          conceptTag: 'safe_dom_text',
          learningObjective: 'Create a paragraph and place literal text in it.',
          instructions: 'Complete `makeNotice(document, message)` to return a p element whose text is the message.',
          starterCode: 'function makeNotice(document, message) {\n  // create a paragraph and add text\n}',
          behavioralTests: [
            BehavioralTestCase(
              description: 'creates a paragraph with literal text',
              assertionScript: 'const notice = makeNotice(document, "<b>Read</b>"); return notice.tagName === "P" && notice.textContent === "<b>Read</b>" && notice.children.length === 0;',
            ),
          ],
          hints: [
            'Use document.createElement to make a p element.',
            'Set its textContent to message, then return the element.',
          ],
          referenceSolution: 'function makeNotice(document, message) {\n  const paragraph = document.createElement("p");\n  paragraph.textContent = message;\n  return paragraph;\n}',
          explanation: 'Assigning textContent keeps the supplied angle brackets as text instead of asking the browser to parse them as tags.',
        ),
      ],
    ),
  ],
);
