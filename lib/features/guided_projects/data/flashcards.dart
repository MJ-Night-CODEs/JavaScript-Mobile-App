import '../../learning/domain/curriculum_models.dart';
import '../domain/guided_project.dart';

const _cards = r'''// Flashcards: each card has a question and an answer.
const cards = [
  { question: 'What does typeof null give?', answer: '"object"' },
  { question: 'Which keyword makes a binding that cannot be reassigned?', answer: 'const' },
  { question: 'What does [1, 2, 3].map((n) => n * 2) return?', answer: '[2, 4, 6]' },
  { question: 'Which runs first: a promise callback or a setTimeout(…, 0) callback?', answer: 'The promise callback, because microtasks run first' },
];
const $ = (selector) => document.querySelector(selector);''';

const _render1 = r'''
let index = 0;

function render() {
  const card = cards[index];
  $('#question').textContent = card.question;
  $('#answer').textContent = card.answer;
  $('#answer').hidden = true;
  $('#progress').textContent = `Card ${index + 1} of ${cards.length}`;
}''';

const _step1 = '$_cards\n$_render1\n\nrender();';

const _render2 = r'''
let index = 0;

function render() {
  const card = cards[index];
  $('#question').textContent = card.question;
  $('#answer').textContent = card.answer;
  $('#answer').hidden = true;
  $('#flip').textContent = 'Show answer';
  $('#progress').textContent = `Card ${index + 1} of ${cards.length}`;
}

$('#flip').addEventListener('click', () => {
  const answer = $('#answer');
  answer.hidden = !answer.hidden;
  $('#flip').textContent = answer.hidden ? 'Show answer' : 'Hide answer';
});''';

const _step2 = '$_cards\n$_render2\n\nrender();';

const _move = r'''

function move(step) {
  // Adding cards.length first keeps the result positive when going back.
  index = (index + step + cards.length) % cards.length;
  render();
}

$('#next').addEventListener('click', () => move(1));
$('#prev').addEventListener('click', () => move(-1));''';

const _step3 = '$_cards\n$_render2$_move\n\nrender();';

const _render4 = r'''
let index = 0;
const known = new Set(); // positions of the cards the learner knows

function render() {
  const card = cards[index];
  $('#question').textContent = card.question;
  $('#answer').textContent = card.answer;
  $('#answer').hidden = true;
  $('#flip').textContent = 'Show answer';
  $('#progress').textContent = `Card ${index + 1} of ${cards.length}`;
  $('#score').textContent = known.size === cards.length
    ? `All ${cards.length} known. Well done!`
    : `Known: ${known.size} of ${cards.length}`;
}

$('#flip').addEventListener('click', () => {
  const answer = $('#answer');
  answer.hidden = !answer.hidden;
  $('#flip').textContent = answer.hidden ? 'Show answer' : 'Hide answer';
});''';

const _score = r'''

$('#knew').addEventListener('click', () => {
  known.add(index);
  move(1);
});
$('#again').addEventListener('click', () => {
  known.delete(index);
  move(1);
});
$('#reset').addEventListener('click', () => {
  known.clear();
  index = 0;
  render();
});''';

const _step4 = '$_cards\n$_render4$_move$_score\n\nrender();';

const _storage = r'''

const STORAGE_KEY = 'flashcards.v1';

function save() {
  localStorage.setItem(STORAGE_KEY, JSON.stringify({ index, known: [...known] }));
}

function load() {
  try {
    const saved = JSON.parse(localStorage.getItem(STORAGE_KEY));
    if (!saved) return;
    const valid = (n) => Number.isInteger(n) && n >= 0 && n < cards.length;
    if (valid(saved.index)) index = saved.index;
    if (Array.isArray(saved.known)) saved.known.filter(valid).forEach((n) => known.add(n));
  } catch {
    // Damaged data: start fresh instead of breaking the page.
  }
}
''';

const _render5 = r'''
let index = 0;
const known = new Set(); // positions of the cards the learner knows

function render() {
  const card = cards[index];
  $('#question').textContent = card.question;
  $('#answer').textContent = card.answer;
  $('#answer').hidden = true;
  $('#flip').textContent = 'Show answer';
  $('#progress').textContent = `Card ${index + 1} of ${cards.length}`;
  $('#score').textContent = known.size === cards.length
    ? `All ${cards.length} known. Well done!`
    : `Known: ${known.size} of ${cards.length}`;
  save(); // render() runs after every change, so this saves every change
}

$('#flip').addEventListener('click', () => {
  const answer = $('#answer');
  answer.hidden = !answer.hidden;
  $('#flip').textContent = answer.hidden ? 'Show answer' : 'Hide answer';
});''';

const _step5 = '$_cards\n$_render5$_move$_score$_storage\n\nload();\nrender();';

final flashcards = GuidedProject(
  id: 'flashcards',
  title: 'Flashcards',
  summary: 'A study deck that flips cards, keeps score of what you know, and remembers where you stopped, even after the app closes.',
  afterLevel: CurriculumLevel.level6BrowserApis,
  concepts: const [
    'Updating the page',
    'Click events',
    'State in variables',
    'Set',
    'localStorage and JSON',
  ],
  html: r'''<main>
  <h1>Flashcards</h1>
  <p id="progress" aria-live="polite"></p>
  <article class="card">
    <p id="question" class="question"></p>
    <p id="answer" class="answer" hidden></p>
  </article>
  <div class="row">
    <button id="flip" type="button">Show answer</button>
  </div>
  <div class="row">
    <button id="prev" type="button">Previous</button>
    <button id="next" type="button">Next</button>
  </div>
  <div class="row">
    <button id="knew" type="button">I knew it</button>
    <button id="again" type="button">Not yet</button>
  </div>
  <p id="score" aria-live="polite"></p>
  <button id="reset" type="button">Start over</button>
</main>''',
  css: r'''body { font: 16px system-ui, sans-serif; margin: 16px; color: #1f2937; }
.card { border: 2px solid #0f5c45; border-radius: 16px; padding: 16px; min-height: 120px; background: #e6f4ee; }
.question { font-size: 20px; font-weight: 600; margin: 0 0 12px; }
.answer { font-size: 18px; color: #0f5c45; margin: 0; }
.row { display: flex; flex-wrap: wrap; gap: 8px; margin-top: 12px; }
button { min-height: 44px; padding: 0 16px; font: inherit; border-radius: 8px; }''',
  starterJs:
      '$_cards\n\n// Step 1: show the first card’s question and where you are in the deck.',
  steps: const [
    ProjectStep(
      title: 'Show the first card',
      goal: 'The page shows the first question, “Card 1 of 4”, and keeps the answer hidden.',
      instructions: [
        'Keep the position of the current card in a variable: let index = 0.',
        'Write render() that puts cards[index].question in #question and its answer in #answer.',
        'Hide the answer by setting the hidden property of #answer to true.',
        'Show “Card 1 of 4” in #progress, built from index and cards.length, then call render() once.',
      ],
      hints: [
        'Use textContent, so the text is shown exactly as written.',
        'A template literal helps: `Card \${index + 1} of \${cards.length}`.',
      ],
      js: _step1,
      checks: [
        BehavioralTestCase(
          description: 'the first question is shown',
          assertionScript: r"return document.querySelector('#question').textContent === cards[0].question;",
        ),
        BehavioralTestCase(
          description: 'it shows Card 1 of 4 and hides the answer',
          assertionScript: r"return document.querySelector('#progress').textContent === 'Card 1 of 4' && document.querySelector('#answer').hidden === true;",
        ),
      ],
    ),
    ProjectStep(
      title: 'Flip the card',
      goal: 'Show answer reveals the answer and becomes Hide answer; tapping again hides it.',
      instructions: [
        'Listen for clicks on #flip.',
        'Each click switches the answer between hidden and shown: answer.hidden = !answer.hidden.',
        'Change the button’s text to match: “Hide answer” while the answer shows, “Show answer” otherwise.',
        'In render(), set the button back to “Show answer”, so every new card starts hidden.',
      ],
      hints: [
        'The ! operator turns true into false and false into true.',
        'A conditional expression picks the label: answer.hidden ? "Show answer" : "Hide answer".',
      ],
      js: _step2,
      checks: [
        BehavioralTestCase(
          description: 'Show answer reveals the answer',
          assertionScript: r"const flip = document.querySelector('#flip'); flip.click(); const answer = document.querySelector('#answer'); return answer.hidden === false && answer.textContent === cards[0].answer && flip.textContent === 'Hide answer';",
        ),
        BehavioralTestCase(
          description: 'tapping again hides it',
          assertionScript: r"const flip = document.querySelector('#flip'); flip.click(); return document.querySelector('#answer').hidden === true && flip.textContent === 'Show answer';",
        ),
      ],
    ),
    ProjectStep(
      title: 'Move through the deck',
      goal: 'Next and Previous change the card, wrapping around at both ends.',
      instructions: [
        'Write move(step) that adds step (1 or -1) to index and calls render().',
        'Wrap around: after the last card comes the first, and before the first comes the last.',
        'Call move(1) when #next is tapped and move(-1) when #prev is tapped.',
        'Because render() hides the answer, a new card always starts with its answer hidden.',
      ],
      hints: [
        'The remainder operator % wraps numbers: (index + step + cards.length) % cards.length.',
        'Adding cards.length first stops the result going negative when index is 0 and step is -1.',
      ],
      js: _step3,
      checks: [
        BehavioralTestCase(
          description: 'Next shows the next card',
          assertionScript: r"document.querySelector('#next').click(); return document.querySelector('#question').textContent === cards[1].question && document.querySelector('#progress').textContent === 'Card 2 of 4';",
        ),
        BehavioralTestCase(
          description: 'Previous wraps from the first card to the last',
          assertionScript: r"const prev = document.querySelector('#prev'); prev.click(); prev.click(); return document.querySelector('#progress').textContent === 'Card 4 of 4' && document.querySelector('#question').textContent === cards[3].question;",
        ),
        BehavioralTestCase(
          description: 'a new card starts with its answer hidden',
          assertionScript: r"document.querySelector('#flip').click(); document.querySelector('#next').click(); return document.querySelector('#answer').hidden === true && document.querySelector('#flip').textContent === 'Show answer';",
        ),
      ],
    ),
    ProjectStep(
      title: 'Keep score',
      goal: '“I knew it” and “Not yet” record the card and move on; the score updates; Start over resets.',
      instructions: [
        'Keep the positions of known cards in a Set: const known = new Set().',
        '“I knew it” (#knew) adds index to the set and moves to the next card; “Not yet” (#again) removes it and moves on.',
        'In render(), show “Known: 1 of 4” in #score, or “All 4 known. Well done!” once every card is known.',
        '“Start over” (#reset) clears the set, goes back to the first card and renders.',
      ],
      hints: [
        'A Set ignores duplicates, so knowing a card twice still counts once. known.size gives the count.',
        'Your move(1) from step 3 already renders, so the score updates with it.',
      ],
      js: _step4,
      checks: [
        BehavioralTestCase(
          description: 'it starts with no cards known',
          assertionScript: r"return document.querySelector('#score').textContent === 'Known: 0 of 4';",
        ),
        BehavioralTestCase(
          description: '“I knew it” counts the card and moves on',
          assertionScript: r"document.querySelector('#knew').click(); return document.querySelector('#score').textContent === 'Known: 1 of 4' && document.querySelector('#progress').textContent === 'Card 2 of 4';",
        ),
        BehavioralTestCase(
          description: '“Not yet” moves on without counting',
          assertionScript: r"document.querySelector('#again').click(); return document.querySelector('#score').textContent === 'Known: 1 of 4' && document.querySelector('#progress').textContent === 'Card 3 of 4';",
        ),
        BehavioralTestCase(
          description:
              'knowing every card shows a message, and Start over resets',
          assertionScript: r"const reset = document.querySelector('#reset'); reset.click(); const fresh = document.querySelector('#score').textContent === 'Known: 0 of 4' && document.querySelector('#progress').textContent === 'Card 1 of 4'; for (let i = 0; i < 4; i++) document.querySelector('#knew').click(); const done = document.querySelector('#score').textContent === 'All 4 known. Well done!'; reset.click(); return fresh && done && document.querySelector('#score').textContent === 'Known: 0 of 4';",
        ),
      ],
    ),
    ProjectStep(
      title: 'Remember where you stopped',
      goal: 'Progress is saved after every change and restored when the page opens again.',
      instructions: [
        'Save { index, known: [...known] } as JSON in localStorage under the key flashcards.v1 after every change.',
        'Before the first render, read that key back, and use the saved position and known cards.',
        'Only accept numbers that are real card positions, and if the saved text is not valid JSON, start fresh instead of crashing.',
        'Test it: answer a few cards, tap Run again, and the deck should carry on where you were.',
      ],
      hints: [
        'JSON.stringify turns the object into text; JSON.parse turns it back. A Set must become an array first: [...known].',
        'Wrap JSON.parse in try … catch, because saved text can be damaged or edited by hand.',
      ],
      setup: r"localStorage.setItem('flashcards.v1', JSON.stringify({ index: 2, known: [0, 1] }));",
      js: _step5,
      checks: [
        BehavioralTestCase(
          description: 'it opens where the learner stopped',
          assertionScript: r"return document.querySelector('#progress').textContent === 'Card 3 of 4' && document.querySelector('#score').textContent === 'Known: 2 of 4';",
        ),
        BehavioralTestCase(
          description: 'it saves after every answer',
          assertionScript: r"document.querySelector('#knew').click(); const saved = JSON.parse(localStorage.getItem('flashcards.v1')); return saved.index === 3 && saved.known.length === 3 && saved.known.includes(2);",
        ),
      ],
    ),
  ],
);
