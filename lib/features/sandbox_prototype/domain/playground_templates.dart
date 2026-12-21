import 'package:material_ui/material_ui.dart';

/// Which output view a template is best seen in after it runs.
enum PlaygroundOutput { console, preview }

/// A ready-made starting point for the JS Compiler.
@immutable
class PlaygroundTemplate {
  const PlaygroundTemplate({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.files,
    this.output = PlaygroundOutput.console,
  });

  final String id;
  final String title;
  final String description;
  final IconData icon;

  /// File path to content, in display order. Always contains `main.js`,
  /// `index.html` and `styles.css`.
  final Map<String, String> files;
  final PlaygroundOutput output;

  /// Whether [saved] is this template as it came, now or in an earlier
  /// version, so switching away from it needs no "replace your edits?".
  bool isUntouched(Map<String, String> saved) =>
      saved.length == files.length &&
      saved.entries.every((e) {
        final current = files[e.key];
        return current != null &&
            (e.value == current || e.value == _beforeEmerald(current));
      });
}

/// Template text from before the emerald palette, which used raspberry.
String _beforeEmerald(String text) => text.replaceAll('#0f5c45', '#ad1457');

const _plainHtml = '''<main>
  <h1>Output</h1>
  <p>Open the Console tab to see what your code logs.</p>
</main>''';

const _plainCss = '''body {
  font-family: system-ui, sans-serif;
  margin: 16px;
  color: #1f1f1f;
}''';

/// Starter projects. Each one runs under the sandbox CSP: scripts come from
/// project files only, so there are no inline `<script>` blocks or
/// `onclick="..."` attributes.
const playgroundTemplates = <PlaygroundTemplate>[
  PlaygroundTemplate(
    id: 'hello',
    title: 'Hello, JavaScript',
    description:
        'Variables, template strings, arrays and objects in the console.',
    icon: Icons.waving_hand_outlined,
    files: {
      'main.js': r'''// Tap Run to execute this file.
const name = 'Ada';
const year = new Date().getFullYear();
console.log(`Hello, ${name}! It is ${year}.`);

const scores = [72, 95, 88, 61];
const passed = scores.filter((score) => score >= 70);
const average = scores.reduce((sum, s) => sum + s, 0) / scores.length;

console.log('Passed:', passed);
console.log('Average:', average.toFixed(1));

const student = { name, scores, passed: passed.length };
console.log(student);
console.warn('Try changing a score and run again.');
''',
      'index.html': _plainHtml,
      'styles.css': _plainCss,
    },
  ),
  PlaygroundTemplate(
    id: 'dom_counter',
    title: 'DOM counter (ES modules)',
    description: 'Three files that import each other and update the page.',
    icon: Icons.touch_app_outlined,
    output: PlaygroundOutput.preview,
    files: {
      'main.js': r'''import { increment, reset } from './state.js';
import { setText } from './dom.js';

const button = document.querySelector('#add');
const resetButton = document.querySelector('#reset');

button.addEventListener('click', () => {
  const count = increment();
  setText('#count', count);
  console.log('Clicked, count is now', count);
});

resetButton.addEventListener('click', () => {
  setText('#count', reset());
  console.info('Counter reset');
});

console.log('Modules loaded. Tap the buttons in Preview.');
''',
      'state.js': r'''let count = 0;

export function increment() {
  count += 1;
  return count;
}

export function reset() {
  count = 0;
  return count;
}
''',
      'dom.js': r'''export function setText(selector, value) {
  const element = document.querySelector(selector);
  if (element) element.textContent = String(value);
}
''',
      'index.html': '''<main class="card">
  <h1>Counter</h1>
  <p class="count" id="count">0</p>
  <div class="row">
    <button id="add" type="button">Add one</button>
    <button id="reset" type="button" class="ghost">Reset</button>
  </div>
</main>''',
      'styles.css': '''body {
  font-family: system-ui, sans-serif;
  margin: 0;
  padding: 16px;
  background: #fafafa;
  color: #1f1f1f;
}
.card {
  border: 2px solid #0f5c45;
  border-radius: 12px;
  padding: 16px;
  background: #fff;
}
.count { font-size: 48px; font-weight: 700; margin: 8px 0; }
.row { display: flex; gap: 8px; }
button {
  min-height: 44px;
  padding: 8px 16px;
  border: 0;
  border-radius: 22px;
  background: #0f5c45;
  color: #fff;
  font-weight: 600;
}
button.ghost { background: #fff; color: #0f5c45; border: 2px solid #0f5c45; }''',
    },
  ),
  PlaygroundTemplate(
    id: 'event_loop',
    title: 'Event loop order',
    description: 'Predict the order of sync code, promises and timers.',
    icon: Icons.sync_outlined,
    files: {
      'main.js': r'''// Predict the order before you run it.
console.log('1. script start');

setTimeout(() => console.log('5. timeout (task)'), 0);

Promise.resolve().then(() => console.log('3. promise (microtask)'));

queueMicrotask(() => console.log('4. queueMicrotask'));

(async () => {
  console.log('2. async function runs synchronously until await');
  await null;
  console.log('4b. after await (microtask)');
})();

console.log('2b. script end');
''',
      'index.html': _plainHtml,
      'styles.css': _plainCss,
    },
  ),
  PlaygroundTemplate(
    id: 'form',
    title: 'Live form validation',
    description: 'Read input values and show errors as the user types.',
    icon: Icons.fact_check_outlined,
    output: PlaygroundOutput.preview,
    files: {
      'main.js': r'''const form = document.querySelector('#signup');
const email = document.querySelector('#email');
const message = document.querySelector('#message');

function check() {
  const value = email.value.trim();
  const ok = /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(value);
  message.textContent = ok ? 'Looks good.' : 'Enter an address like ana@example.com';
  message.className = ok ? 'ok' : 'error';
  return ok;
}

email.addEventListener('input', check);

form.addEventListener('submit', (event) => {
  event.preventDefault();
  if (check()) console.log('Would send:', email.value.trim());
  else console.warn('Form blocked: invalid email');
});
''',
      'index.html': '''<form id="signup" novalidate>
  <label for="email">Email</label>
  <input id="email" type="email" autocomplete="off" placeholder="ana@example.com">
  <p id="message" aria-live="polite"></p>
  <button type="submit">Sign up</button>
</form>''',
      'styles.css':
          '''body { font-family: system-ui, sans-serif; padding: 16px; }
label { display: block; font-weight: 600; margin-bottom: 6px; }
input {
  width: 100%;
  box-sizing: border-box;
  font-size: 16px;
  padding: 10px;
  border: 2px solid #999;
  border-radius: 8px;
}
.ok { color: #15803d; }
.error { color: #b91c1c; }
button {
  min-height: 44px;
  padding: 8px 18px;
  border: 0;
  border-radius: 22px;
  background: #0f5c45;
  color: #fff;
  font-weight: 600;
}''',
    },
  ),
  PlaygroundTemplate(
    id: 'canvas',
    title: 'Canvas animation',
    description: 'Draw with requestAnimationFrame; respects reduced motion.',
    icon: Icons.animation_outlined,
    output: PlaygroundOutput.preview,
    files: {
      'main.js': r'''const canvas = document.querySelector('#stage');
const ctx = canvas.getContext('2d');
const reduceMotion = matchMedia('(prefers-reduced-motion: reduce)').matches;

const ball = { x: 40, y: 40, dx: 2.4, dy: 1.8, r: 14 };

function draw() {
  ctx.fillStyle = '#fff';
  ctx.fillRect(0, 0, canvas.width, canvas.height);
  ctx.beginPath();
  ctx.arc(ball.x, ball.y, ball.r, 0, Math.PI * 2);
  ctx.fillStyle = '#0f5c45';
  ctx.fill();
}

function step() {
  if (ball.x < ball.r || ball.x > canvas.width - ball.r) ball.dx *= -1;
  if (ball.y < ball.r || ball.y > canvas.height - ball.r) ball.dy *= -1;
  ball.x += ball.dx;
  ball.y += ball.dy;
  draw();
  requestAnimationFrame(step);
}

if (reduceMotion) {
  draw();
  console.info('Reduced motion is on, so the ball stays still.');
} else {
  requestAnimationFrame(step);
  console.log('Animating with requestAnimationFrame');
}
''',
      'index.html': '''<h1>Bouncing ball</h1>
<canvas id="stage" width="300" height="180"></canvas>''',
      'styles.css':
          '''body { font-family: system-ui, sans-serif; padding: 16px; }
canvas { border: 2px solid #0f5c45; border-radius: 8px; max-width: 100%; }''',
    },
  ),
  PlaygroundTemplate(
    id: 'fetch',
    title: 'fetch() and the offline firewall',
    description: 'Load a project JSON file; internet requests are blocked.',
    icon: Icons.cloud_off_outlined,
    files: {
      'main.js': r'''// Files in this project are served locally, so fetch() can load them.
const response = await fetch('./data.json');
const books = await response.json();
console.log('Loaded', books.length, 'books from data.json');
for (const book of books) {
  console.log(`${book.title} (${book.year})`);
}

// The sandbox is offline: requests to the internet are refused.
try {
  await fetch('https://example.com/api');
} catch (error) {
  console.error('Internet request blocked:', error.message);
}
''',
      'data.json': '''[
  { "title": "Learn JavaScript", "year": 2002 },
  { "title": "Eloquent JavaScript", "year": 2018 }
]''',
      'index.html': _plainHtml,
      'styles.css': _plainCss,
    },
  ),
  PlaygroundTemplate(
    id: 'infinite_loop',
    title: 'Infinite loop rescue',
    description: 'Freeze the page on purpose and watch the watchdog recover.',
    icon: Icons.all_inclusive,
    files: {
      'main.js':
          r'''// This loop never ends. The watchdog stops it after a few seconds
// and gives you a fresh sandbox. Your code is kept.
console.log('Starting a loop that never ends...');
let ticks = 0;
while (true) {
  ticks++;
}
''',
      'index.html': _plainHtml,
      'styles.css': _plainCss,
    },
  ),
  PlaygroundTemplate(
    id: 'blank',
    title: 'Blank project',
    description: 'Empty main.js, index.html and styles.css.',
    icon: Icons.note_add_outlined,
    files: {
      'main.js': '// Write JavaScript here, then tap Run.\n',
      'index.html': '<main></main>',
      'styles.css': '',
    },
  ),
];

PlaygroundTemplate playgroundTemplateById(String id) => playgroundTemplates
    .firstWhere((t) => t.id == id, orElse: () => playgroundTemplates.first);
