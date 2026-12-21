import '../../learning/domain/curriculum_models.dart';
import '../domain/guided_project.dart';

const _faces = r'''const $ = (selector) => document.querySelector(selector);''';

const _step1 = '''$_faces

function rollDie() {
  return Math.floor(Math.random() * 6) + 1;
}

\$('#roll').addEventListener('click', () => {
  const value = rollDie();
  \$('#die').textContent = value;
  \$('#status').textContent = `Rolled a \${value}`;
});''';

const _state = r'''
const scores = [0, 0];
let current = 0;
let turnTotal = 0;

function render() {
  $('#score0').textContent = scores[0];
  $('#score1').textContent = scores[1];
  $('#turn').textContent = turnTotal;
  $('#p0').classList.toggle('active', current === 0);
  $('#p1').classList.toggle('active', current === 1);
}

function nextPlayer() {
  turnTotal = 0;
  current = 1 - current;
  $('#status').textContent = `Player ${current + 1}’s turn`;
}''';

const _step2 =
    '''$_faces

function rollDie() {
  return Math.floor(Math.random() * 6) + 1;
}
$_state

\$('#roll').addEventListener('click', () => {
  const value = rollDie();
  \$('#die').textContent = value;
  turnTotal += value;
  \$('#status').textContent = `Player \${current + 1} rolled a \${value}`;
  render();
});

\$('#hold').addEventListener('click', () => {
  scores[current] += turnTotal;
  nextPlayer();
  render();
});

\$('#status').textContent = 'Player 1’s turn';
render();''';

const _rollWithOne = r'''
$('#roll').addEventListener('click', () => {
  const value = rollDie();
  $('#die').textContent = value;
  if (value === 1) {
    const who = current + 1;
    nextPlayer();
    $('#status').textContent = `Player ${who} rolled a 1 and lost the turn. Player ${current + 1}’s turn`;
  } else {
    turnTotal += value;
    $('#status').textContent = `Player ${current + 1} rolled a ${value}`;
  }
  render();
});''';

const _step3 =
    '''$_faces

function rollDie() {
  return Math.floor(Math.random() * 6) + 1;
}
$_state
$_rollWithOne

\$('#hold').addEventListener('click', () => {
  scores[current] += turnTotal;
  nextPlayer();
  render();
});

\$('#status').textContent = 'Player 1’s turn';
render();''';

const _winning = r'''
$('#hold').addEventListener('click', () => {
  scores[current] += turnTotal;
  if (scores[current] >= TARGET) {
    turnTotal = 0;
    $('#status').textContent = `Player ${current + 1} wins with ${scores[current]}!`;
    $('#roll').disabled = true;
    $('#hold').disabled = true;
    render();
    return;
  }
  nextPlayer();
  render();
});

function newGame() {
  scores[0] = 0;
  scores[1] = 0;
  current = 0;
  turnTotal = 0;
  $('#roll').disabled = false;
  $('#hold').disabled = false;
  $('#die').textContent = '–';
  $('#status').textContent = 'Player 1’s turn';
  render();
}

$('#newGame').addEventListener('click', newGame);
newGame();''';

const _step4 =
    '''$_faces
const TARGET = 20;

function rollDie() {
  return Math.floor(Math.random() * 6) + 1;
}
$_state
$_rollWithOne
$_winning''';

const _keyboard = r'''

// Keyboard: R rolls, H holds, N starts a new game.
document.addEventListener('keydown', (event) => {
  const typing = event.target instanceof Element && event.target.closest('input, textarea');
  if (typing || event.repeat) return;
  const key = event.key.toLowerCase();
  if (key === 'r' && !$('#roll').disabled) $('#roll').click();
  if (key === 'h' && !$('#hold').disabled) $('#hold').click();
  if (key === 'n') newGame();
});''';

const _step5 = '$_step4$_keyboard';

final raceTo20 = GuidedProject(
  id: 'race_to_20',
  title: 'Race to 20',
  summary: 'A two-player dice game for one phone. Roll to build up points, hold to bank them, and lose the turn on a 1.',
  afterLevel: CurriculumLevel.level5Events,
  concepts: const [
    'Math.random',
    'Click events',
    'Game state',
    'classList',
    'Keyboard events',
  ],
  html: r'''<main>
  <h1>Race to 20</h1>
  <p class="rules">Roll to build up points this turn. Hold to bank them. Roll a 1 and you lose this turn’s points. First to 20 wins.</p>
  <div class="players">
    <section id="p0" class="player"><h2>Player 1</h2><p>Banked: <span id="score0">0</span></p></section>
    <section id="p1" class="player"><h2>Player 2</h2><p>Banked: <span id="score1">0</span></p></section>
  </div>
  <p id="die" class="die" aria-hidden="true">–</p>
  <p id="status" role="status"></p>
  <p>This turn: <span id="turn">0</span></p>
  <div class="row">
    <button id="roll" type="button">Roll</button>
    <button id="hold" type="button">Hold</button>
    <button id="newGame" type="button">New game</button>
  </div>
</main>''',
  css: r'''body { font: 16px system-ui, sans-serif; margin: 16px; color: #1f2937; }
.rules { color: #4b5563; }
.players { display: flex; gap: 12px; }
.player { flex: 1; border: 2px solid #d1d5db; border-radius: 12px; padding: 4px 12px; }
.player.active { border-color: #0f5c45; background: #e6f4ee; }
.die { width: 72px; height: 72px; margin: 12px auto; border: 3px solid #1f2937; border-radius: 14px; font-size: 40px; font-weight: 700; display: flex; align-items: center; justify-content: center; }
.row { display: flex; flex-wrap: wrap; gap: 8px; }
button { min-height: 44px; padding: 0 16px; font: inherit; border-radius: 8px; }
button:disabled { opacity: 0.5; }''',
  starterJs: '''$_faces

// Step 1: when Roll is tapped, pick a number from 1 to 6 and show it.''',
  steps: const [
    ProjectStep(
      title: 'Roll a die',
      goal: 'Tapping Roll shows a random number from 1 to 6 on the die and says what was rolled.',
      instructions: [
        'Write rollDie() that returns a whole number from 1 to 6, using Math.random() and Math.floor().',
        'Listen for clicks on the Roll button (#roll).',
        'Show the number in #die, which the page styles as a die.',
        'Put a sentence such as “Rolled a 4” in #status.',
      ],
      hints: [
        'Math.random() gives a number from 0 up to (but not including) 1. Multiply by 6, round down, then add 1.',
        'Math.floor(Math.random() * 6) is 0 to 5, so add 1 to get 1 to 6.',
      ],
      js: _step1,
      checks: [
        BehavioralTestCase(
          description: 'the highest random number shows a six',
          assertionScript: r"Math.random = () => 0.999; document.querySelector('#roll').click(); return document.querySelector('#die').textContent === '6' && document.querySelector('#status').textContent.includes('6');",
        ),
        BehavioralTestCase(
          description: 'the lowest random number shows a one',
          assertionScript: r"Math.random = () => 0; document.querySelector('#roll').click(); return document.querySelector('#die').textContent === '1' && document.querySelector('#status').textContent.includes('1');",
        ),
      ],
    ),
    ProjectStep(
      title: 'Take turns',
      goal: 'Rolls add up during a turn; Hold banks them for the current player and passes the turn.',
      instructions: [
        'Keep the game in variables: scores = [0, 0], current = 0 (the player whose turn it is) and turnTotal = 0.',
        'Write render() to copy those values into #score0, #score1 and #turn, and to add the class active to #p0 or #p1 for the current player.',
        'On Roll, add the value to turnTotal and call render().',
        'On Hold (#hold), add turnTotal to the current player’s score, reset turnTotal, switch current between 0 and 1, and render.',
      ],
      hints: [
        'element.classList.toggle("active", condition) adds the class when the condition is true and removes it when false.',
        '1 - current switches between 0 and 1.',
      ],
      js: _step2,
      checks: [
        BehavioralTestCase(
          description: 'rolls add up during a turn',
          assertionScript: r"Math.random = () => 0.999; const roll = document.querySelector('#roll'); roll.click(); roll.click(); return document.querySelector('#turn').textContent === '12';",
        ),
        BehavioralTestCase(
          description: 'Hold banks the points and passes the turn',
          assertionScript: r"document.querySelector('#hold').click(); return document.querySelector('#score0').textContent === '12' && document.querySelector('#turn').textContent === '0' && document.querySelector('#p1').classList.contains('active') && !document.querySelector('#p0').classList.contains('active');",
        ),
      ],
    ),
    ProjectStep(
      title: 'Rolling a 1',
      goal: 'A 1 wipes out the points built up this turn and passes the turn without banking anything.',
      instructions: [
        'In the Roll handler, check whether the value is 1.',
        'If it is, set turnTotal back to 0 and pass the turn to the other player.',
        'Otherwise add the value to turnTotal as before.',
        'Say what happened in #status, for example “Player 1 rolled a 1 and lost the turn. Player 2’s turn”.',
      ],
      hints: [
        'An if … else inside the click handler keeps both cases together.',
        'Your function that passes the turn from step 2 can be reused here.',
      ],
      js: _step3,
      checks: [
        BehavioralTestCase(
          description: 'a 1 loses the points from this turn',
          assertionScript: r"const roll = document.querySelector('#roll'); Math.random = () => 0.999; roll.click(); const before = document.querySelector('#turn').textContent; Math.random = () => 0; roll.click(); return before === '6' && document.querySelector('#turn').textContent === '0' && document.querySelector('#score0').textContent === '0';",
        ),
        BehavioralTestCase(
          description: 'and passes the turn to the other player',
          assertionScript: r"return document.querySelector('#p1').classList.contains('active') && document.querySelector('#status').textContent.includes('Player 2');",
        ),
      ],
    ),
    ProjectStep(
      title: 'Win and start again',
      goal: 'Banking 20 or more wins: the game says who won and stops, and New game starts over.',
      instructions: [
        'Add const TARGET = 20 at the top.',
        'After banking in Hold, if the score has reached TARGET, show “Player 1 wins with 24!” (with the real numbers) and disable #roll and #hold.',
        'Write newGame() that resets the scores, the turn, the die and the status, enables the buttons and renders.',
        'Call newGame() when #newGame is tapped, and once when the page starts.',
      ],
      hints: [
        'button.disabled = true stops taps, and the CSS greys it out.',
        'return after showing the winner, so the turn does not pass.',
      ],
      js: _step4,
      checks: [
        BehavioralTestCase(
          description: 'reaching 20 wins and stops the game',
          assertionScript: r"Math.random = () => 0.999; const roll = document.querySelector('#roll'); for (let i = 0; i < 4; i++) roll.click(); document.querySelector('#hold').click(); return document.querySelector('#score0').textContent === '24' && document.querySelector('#status').textContent.includes('wins') && roll.disabled && document.querySelector('#hold').disabled;",
        ),
        BehavioralTestCase(
          description: 'New game starts again from zero',
          assertionScript: r"document.querySelector('#newGame').click(); return document.querySelector('#score0').textContent === '0' && document.querySelector('#score1').textContent === '0' && document.querySelector('#turn').textContent === '0' && !document.querySelector('#roll').disabled && document.querySelector('#p0').classList.contains('active');",
        ),
      ],
    ),
    ProjectStep(
      title: 'Play from the keyboard',
      goal: 'With a keyboard, R rolls, H holds and N starts a new game, and keys do nothing once the game is over.',
      instructions: [
        'Listen for keydown on document.',
        'Read event.key in lower case, so R and r both work.',
        'R and H should only act when their button is enabled: reuse the buttons with button.click() so the rules live in one place.',
        'N starts a new game. Ignore held-down keys (event.repeat).',
      ],
      hints: [
        'if (key === "r" && !rollButton.disabled) rollButton.click();',
        'Calling click() runs the same listeners as a tap.',
      ],
      js: _step5,
      checks: [
        BehavioralTestCase(
          description: 'R rolls the die',
          assertionScript: r"Math.random = () => 0.999; document.body.dispatchEvent(new KeyboardEvent('keydown', { key: 'r', bubbles: true })); return document.querySelector('#turn').textContent === '6';",
        ),
        BehavioralTestCase(
          description: 'H holds and passes the turn',
          assertionScript: r"document.body.dispatchEvent(new KeyboardEvent('keydown', { key: 'H', bubbles: true })); return document.querySelector('#score0').textContent === '6' && document.querySelector('#p1').classList.contains('active');",
        ),
        BehavioralTestCase(
          description: 'keys do nothing after a win, and N starts again',
          assertionScript: r"const key = (k) => document.body.dispatchEvent(new KeyboardEvent('keydown', { key: k, bubbles: true })); for (let i = 0; i < 4; i++) key('r'); key('h'); const won = document.querySelector('#status').textContent.includes('wins'); key('r'); const ignored = document.querySelector('#turn').textContent === '0'; key('n'); return won && ignored && document.querySelector('#score1').textContent === '0';",
        ),
      ],
    ),
  ],
);
