import '../domain/qa_models.dart';

const qaCategories = [
  'Basics',
  'Functions & scope',
  'Objects & classes',
  'Async',
  'DOM & browser',
  'Career & tools',
];

const qaEntries = <QaEntry>[
  // ------------------------------------------------------------------ Basics
  QaEntry(
    id: 'what-is-js',
    category: 'Basics',
    question: 'What is JavaScript, and where does it run?',
    answer:
        'JavaScript is the programming language of the web. Every browser has '
        'a JavaScript engine (V8 in Chrome and Android, SpiderMonkey in '
        'Firefox, JavaScriptCore in Safari) that runs the scripts a page '
        'loads, so pages can react to clicks, update content and talk to '
        'servers.\n\n'
        'It also runs outside the browser: Node.js and similar runtimes use '
        'the same engines for servers, command-line tools and build tools. '
        'The language is standardized as ECMAScript; a new edition comes out '
        'every year.',
    keywords: ['ecmascript', 'v8', 'engine', 'node'],
  ),
  QaEntry(
    id: 'var-let-const',
    category: 'Basics',
    question: 'What is the difference between var, let and const?',
    answer:
        'let and const are block scoped: they exist only inside the nearest '
        '{ }. var is function scoped and ignores blocks, which causes bugs in '
        'loops and if statements.\n\n'
        'const cannot be reassigned, but an object stored in a const can '
        'still be changed. let can be reassigned.\n\n'
        'Rule of thumb: use const by default, let when the value must change, '
        'and avoid var in new code.',
    code: r'''const scores = [1, 2];
scores.push(3); // allowed: the array changes, the binding does not
let count = 0;
count = count + 1; // allowed: let can be reassigned
if (true) {
  var leaked = 'var ignores blocks';
  let hidden = 'let stays inside';
}
console.log(scores.length, count, leaked, typeof hidden);''',
    output: '3 1 var ignores blocks undefined',
    keywords: ['scope', 'block', 'reassign'],
  ),
  QaEntry(
    id: 'double-triple-equals',
    category: 'Basics',
    question: 'What is the difference between == and ===?',
    answer:
        '=== (strict equality) compares value and type without converting '
        'anything. == (loose equality) converts the values to a common type '
        'first, which gives surprising results.\n\n'
        'Use === and !== everywhere. The one common exception is '
        'value == null, which checks for both null and undefined.',
    code: r'''console.log(0 == '', 0 === '');
console.log('1' == 1, '1' === 1);
console.log(null == undefined, null === undefined);''',
    output: '''true false
true false
true false''',
    keywords: ['equality', 'strict', 'coercion'],
  ),
  QaEntry(
    id: 'types',
    category: 'Basics',
    question: 'What data types does JavaScript have?',
    answer:
        'Seven primitive types: string, number, bigint, boolean, undefined, '
        'symbol and null. Primitives are immutable and compared by value.\n\n'
        'Everything else is an object: plain objects, arrays, functions, '
        'dates, maps and so on. Objects are compared by reference.\n\n'
        'typeof tells you the type, with two quirks: typeof null is "object" '
        'and typeof of a function is "function".',
    code: r'''const values = ['hi', 42, 10n, true, undefined, Symbol('id'), null, {}, [], () => {}];
console.log(values.map((v) => typeof v).join(', '));''',
    output:
        'string, number, bigint, boolean, undefined, symbol, object, object, '
        'object, function',
    keywords: ['primitive', 'typeof', 'object'],
  ),
  QaEntry(
    id: 'null-undefined',
    category: 'Basics',
    question: 'What is the difference between null and undefined?',
    answer:
        'undefined means "no value has been given": an unassigned variable, '
        'a missing property, a missing argument, or a function without '
        'return.\n\n'
        'null means "intentionally empty" and is only there when someone sets '
        'it.\n\n'
        'The ?? operator and value == null treat both the same way.',
    code: r'''let notSet;
const user = { middleName: null };
console.log(notSet, user.age, user.middleName);
console.log(user.middleName ?? 'none', user.age ?? 'unknown');''',
    output: '''undefined undefined null
none unknown''',
    keywords: ['empty', 'nullish'],
  ),
  QaEntry(
    id: 'nan',
    category: 'Basics',
    question: 'What is NaN, and how do I check for it?',
    answer:
        'NaN ("not a number") is the result of a failed number operation, '
        'such as Number("abc") or 0 / 0. Its type is still number.\n\n'
        'NaN is the only value that is not equal to itself, so value === NaN '
        'is always false. Use Number.isNaN(value). The older global isNaN() '
        'converts its argument first, so isNaN("abc") is also true.',
    code: r'''const result = Number('abc');
console.log(result, result === NaN, Number.isNaN(result));
console.log(isNaN('abc'), Number.isNaN('abc'));''',
    output: '''NaN false true
true false''',
    keywords: ['number', 'isNaN'],
  ),
  // ------------------------------------------------------- Functions & scope
  QaEntry(
    id: 'closure',
    category: 'Functions & scope',
    question: 'What is a closure?',
    answer:
        'A closure is a function together with the variables it can see '
        'where it was created. The inner function keeps those variables alive '
        'even after the outer function has returned.\n\n'
        'Closures are how JavaScript creates private state, and they power '
        'callbacks, event handlers and modules.',
    code: r'''function makeCounter() {
  let count = 0; // private: only the returned functions can reach it
  return {
    increment: () => ++count,
    current: () => count,
  };
}
const counter = makeCounter();
counter.increment();
counter.increment();
console.log(counter.current(), typeof count);''',
    output: '2 undefined',
    keywords: ['private', 'scope', 'lexical'],
  ),
  QaEntry(
    id: 'hoisting',
    category: 'Functions & scope',
    question: 'What is hoisting?',
    answer:
        'Before running a scope, JavaScript registers all the declarations in '
        'it. Function declarations are hoisted with their body, so you can '
        'call them before the line where they are written. var declarations '
        'are hoisted but start as undefined.\n\n'
        'let, const and class are hoisted too, but cannot be used before '
        'their line runs (the temporal dead zone).',
    code: r'''console.log(sayHi());
console.log(typeof later);
function sayHi() { return 'hi'; }
var later = 'assigned later';''',
    output: '''hi
undefined''',
    keywords: ['declaration', 'var', 'tdz'],
  ),
  QaEntry(
    id: 'arrow-vs-function',
    category: 'Functions & scope',
    question: 'How are arrow functions different from normal functions?',
    answer:
        'Arrow functions are shorter and have no this, arguments or '
        'prototype of their own: they use this from the code around them. '
        'That makes them ideal for callbacks inside methods.\n\n'
        'They cannot be used with new, and they make poor object methods '
        'because this would not be the object.',
    code: r'''const team = {
  name: 'Rockets',
  members: ['Ana', 'Ben'],
  list() {
    return this.members.map((m) => `${m} (${this.name})`).join(', ');
  },
};
console.log(team.list());''',
    output: 'Ana (Rockets), Ben (Rockets)',
    keywords: ['this', 'lambda', '=>'],
  ),
  QaEntry(
    id: 'callback',
    category: 'Functions & scope',
    question: 'What is a callback?',
    answer:
        'A callback is a function you pass to another function so it can '
        'call it later: when an array method visits each item, when a timer '
        'fires, or when a click happens.\n\n'
        'Functions are values in JavaScript, so they can be passed around '
        'like numbers or strings.',
    code: r'''function repeat(times, action) {
  for (let i = 1; i <= times; i++) action(i);
}
repeat(3, (n) => console.log(`Step ${n}`));''',
    output: '''Step 1
Step 2
Step 3''',
    keywords: ['higher-order', 'function'],
  ),
  QaEntry(
    id: 'tdz',
    category: 'Functions & scope',
    question: 'What is the temporal dead zone?',
    answer:
        'It is the time between the start of a block and the line where a '
        'let, const or class is declared. The variable exists but cannot be '
        'read or written there; doing so throws a ReferenceError.\n\n'
        'This catches bugs that var would hide by silently giving you '
        'undefined.',
    code: r'''try {
  console.log(total);
  let total = 5;
} catch (error) {
  console.log(error.name);
}''',
    output: 'ReferenceError',
    keywords: ['let', 'const', 'hoisting', 'referenceerror'],
  ),
  QaEntry(
    id: 'pure-function',
    category: 'Functions & scope',
    question: 'What is a pure function, and why does it matter?',
    answer:
        'A pure function always returns the same result for the same '
        'arguments and changes nothing outside itself (no side effects).\n\n'
        'Pure functions are easy to test and reason about. Keep calculations '
        'pure and push side effects (DOM updates, network, storage) to the '
        'edges of your program.',
    code: r'''// Pure: depends only on its input and returns a new array.
const addTax = (prices, rate) => prices.map((p) => p * (1 + rate));

const prices = [10, 20];
console.log(addTax(prices, 0.5).join(', '), '|', prices.join(', '));''',
    output: '15, 30 | 10, 20',
    keywords: ['side effect', 'immutable', 'functional'],
  ),
  // ------------------------------------------------------- Objects & classes
  QaEntry(
    id: 'prototypes',
    category: 'Objects & classes',
    question: 'How does prototypal inheritance work?',
    answer:
        'Every object has a hidden link to another object, its prototype. '
        'When a property is missing, JavaScript follows that link, and the '
        'next one, until it finds the property or reaches null.\n\n'
        'Methods are usually stored once on a shared prototype instead of on '
        'every object. Classes are built on exactly this mechanism.',
    code: r'''const animal = { describe() { return `${this.name} says ${this.sound}`; } };
const cat = Object.create(animal);
cat.name = 'Tom';
cat.sound = 'meow';
console.log(cat.describe(), Object.hasOwn(cat, 'describe'));''',
    output: 'Tom says meow false',
    keywords: ['prototype chain', 'inheritance', 'Object.create'],
  ),
  QaEntry(
    id: 'this',
    category: 'Objects & classes',
    question: 'What does this refer to?',
    answer:
        'this is decided by how a function is called, not where it is '
        'written:\n\n'
        '• obj.method() — this is obj.\n'
        '• A plain call fn() — undefined in strict mode and modules.\n'
        '• new Fn() — the new object.\n'
        '• fn.call(x) / fn.apply(x) / fn.bind(x) — x.\n'
        '• Event listeners — the element the listener is on.\n\n'
        'Arrow functions ignore all of these and use the surrounding this.',
    code: r''''use strict';
function whoAmI() { return this?.name ?? 'nobody'; }
const ada = { name: 'Ada', whoAmI };
console.log(ada.whoAmI(), whoAmI(), whoAmI.call({ name: 'Lin' }));''',
    output: 'Ada nobody Lin',
    keywords: ['call', 'apply', 'bind', 'context'],
  ),
  QaEntry(
    id: 'copy-objects',
    category: 'Objects & classes',
    question: 'What is the difference between a shallow and a deep copy?',
    answer:
        'A shallow copy ({ ...obj }, [...arr], Object.assign) creates a new '
        'outer object, but nested objects are still shared with the '
        'original.\n\n'
        'A deep copy duplicates everything. Modern browsers and Node have '
        'structuredClone(value) for that; it also handles dates, maps and '
        'sets, but not functions.',
    code: r'''const original = { name: 'Kit', tags: ['new'] };
const shallow = { ...original };
const deep = structuredClone(original);
shallow.tags.push('shared');
deep.tags.push('separate');
console.log(original.tags.join(', '));''',
    output: 'new, shared',
    keywords: ['structuredClone', 'spread', 'clone', 'reference'],
  ),
  QaEntry(
    id: 'classes',
    category: 'Objects & classes',
    question: 'Are JavaScript classes like classes in Java or C#?',
    answer:
        'They look similar, but a class is a cleaner syntax for the prototype '
        'system: methods go on the prototype, and extends links prototypes '
        'together. typeof a class is "function".\n\n'
        'Classes support constructors, extends and super, static members, '
        'getters/setters and truly private #fields.',
    code: r'''class Account {
  #balance = 0;
  deposit(amount) {
    if (amount <= 0) throw new Error('Deposit must be positive');
    this.#balance += amount;
    return this;
  }
  get balance() { return this.#balance; }
}
const account = new Account().deposit(50).deposit(25);
console.log(account.balance, typeof Account);''',
    output: '75 function',
    keywords: ['class', 'private', 'oop', 'extends'],
  ),
  QaEntry(
    id: 'spread-rest',
    category: 'Objects & classes',
    question: 'What do the three dots (...) mean?',
    answer:
        'The same syntax does two opposite jobs.\n\n'
        'Spread expands values: in an array [...a, ...b], in an object '
        '{ ...defaults, ...options } or in a call Math.max(...numbers).\n\n'
        'Rest collects values: in parameters function f(...args) or when '
        'destructuring const [first, ...others] = list.',
    code: r'''const defaults = { theme: 'light', size: 14 };
const settings = { ...defaults, size: 16 }; // spread: later keys win
const [first, ...others] = [3, 1, 2]; // rest
console.log(settings.theme, settings.size, first, others.join(','));''',
    output: 'light 16 3 1,2',
    keywords: ['spread', 'rest', 'destructuring'],
  ),
  QaEntry(
    id: 'array-methods',
    category: 'Objects & classes',
    question: 'When should I use map, filter, reduce or forEach?',
    answer:
        '• map: transform every item into a new array of the same length.\n'
        '• filter: keep the items that pass a test.\n'
        '• reduce: combine all items into one value (a sum, an object…).\n'
        '• forEach: do something for each item when you need no result.\n'
        '• find / some / every: get one item, or a yes/no answer.\n\n'
        'map, filter and reduce return new values and leave the original '
        'array unchanged.',
    code: r'''const orders = [{ total: 20, paid: true }, { total: 35, paid: false }, { total: 15, paid: true }];
const paidTotals = orders.filter((o) => o.paid).map((o) => o.total);
const revenue = paidTotals.reduce((sum, t) => sum + t, 0);
console.log(paidTotals.join(' + '), '=', revenue);
console.log(orders.some((o) => !o.paid), orders.every((o) => o.total > 10));''',
    output: '''20 + 15 = 35
true true''',
    keywords: ['map', 'filter', 'reduce', 'forEach', 'find'],
  ),
  // ------------------------------------------------------------------- Async
  QaEntry(
    id: 'event-loop',
    category: 'Async',
    question: 'What is the event loop?',
    answer:
        'JavaScript runs one piece of code at a time on a single thread. '
        'Slow work (timers, network, user input) is handled by the browser, '
        'which queues a callback when it is done.\n\n'
        'The event loop repeats: run one task from the task queue, then run '
        'every waiting microtask (promise callbacks), then let the browser '
        'repaint. That is why long loops freeze a page: nothing else can run '
        'until they finish.',
    code: r'''console.log('1: sync');
setTimeout(() => console.log('4: task (timer)'));
Promise.resolve().then(() => console.log('3: microtask (promise)'));
console.log('2: sync');''',
    output: '''1: sync
2: sync
3: microtask (promise)
4: task (timer)''',
    keywords: ['single thread', 'queue', 'microtask', 'task'],
  ),
  QaEntry(
    id: 'promise',
    category: 'Async',
    question: 'What is a Promise?',
    answer:
        'A Promise is an object that stands for a result that is not ready '
        'yet. It starts pending, then becomes fulfilled with a value or '
        'rejected with an error, exactly once.\n\n'
        'You react with .then(onValue), .catch(onError) and .finally(), or '
        'with await inside an async function. fetch, timers wrapped in '
        'promises and most modern APIs return promises.',
    code: r'''const delay = (ms) => new Promise((resolve) => setTimeout(resolve, ms));
delay(100)
  .then(() => 'ready')
  .then((value) => console.log(value))
  .finally(() => console.log('cleanup'));''',
    output: '''ready
cleanup''',
    keywords: ['then', 'catch', 'pending', 'resolve'],
  ),
  QaEntry(
    id: 'async-await',
    category: 'Async',
    question: 'How do async and await work?',
    answer:
        'async before a function makes it return a promise. Inside it, await '
        'pauses that function until a promise settles and gives you its '
        'value, so asynchronous code reads top to bottom.\n\n'
        'A rejected promise makes await throw, so you handle errors with '
        'try/catch. Other code keeps running while the function waits.',
    code: r'''const fetchScore = (name) => Promise.resolve({ name, score: 88 });

async function showScore() {
  const result = await fetchScore('Ada');
  return `${result.name}: ${result.score}`;
}
showScore().then(console.log);
console.log('This line runs first');''',
    output: '''This line runs first
Ada: 88''',
    keywords: ['async', 'await', 'promise'],
  ),
  QaEntry(
    id: 'microtasks',
    category: 'Async',
    question: 'What is the difference between microtasks and tasks?',
    answer:
        'Tasks (macrotasks) include timers, events and network callbacks; the '
        'event loop runs one at a time. Microtasks include promise callbacks, '
        'await continuations and queueMicrotask.\n\n'
        'After each task, all microtasks run before the next task, even ones '
        'queued while the queue is being emptied. So promise code always '
        'runs before a setTimeout(…, 0) that was scheduled earlier.',
    code: r'''setTimeout(() => console.log('timeout'));
queueMicrotask(() => {
  console.log('micro 1');
  queueMicrotask(() => console.log('micro 2'));
});
console.log('sync');''',
    output: '''sync
micro 1
micro 2
timeout''',
    keywords: ['macrotask', 'queueMicrotask', 'event loop'],
  ),
  QaEntry(
    id: 'debounce',
    category: 'Async',
    question: 'What is debouncing?',
    answer:
        'Debouncing waits until something has stopped happening for a while '
        'before acting: for example, searching only when the user pauses '
        'typing, instead of on every keystroke.\n\n'
        'Each new call cancels the previous timer and starts a new one, so '
        'only the last call in a burst runs.',
    code: r'''function debounce(fn, ms) {
  let timer;
  return (...args) => {
    clearTimeout(timer);
    timer = setTimeout(() => fn(...args), ms);
  };
}
const search = debounce((text) => console.log('Searching for', text), 50);
search('j');
search('ja');
search('java');''',
    output: 'Searching for java',
    keywords: ['throttle', 'setTimeout', 'performance', 'search'],
  ),
  QaEntry(
    id: 'async-errors',
    category: 'Async',
    question: 'How do I handle errors in asynchronous code?',
    answer:
        'With async/await, wrap the awaits in try/catch (and use finally for '
        'cleanup such as hiding a spinner). With promise chains, add a '
        '.catch at the end.\n\n'
        'For fetch, also check response.ok: a 404 or 500 response does not '
        'reject. Unhandled rejections are reported as errors in the '
        'console.',
    code: r'''async function loadProfile() {
  try {
    await Promise.reject(new Error('Server unavailable'));
  } catch (error) {
    console.log('Showing message:', error.message);
  } finally {
    console.log('Hiding spinner');
  }
}
loadProfile();''',
    output: '''Showing message: Server unavailable
Hiding spinner''',
    keywords: ['try', 'catch', 'finally', 'rejection'],
  ),
  // ----------------------------------------------------------- DOM & browser
  QaEntry(
    id: 'dom',
    category: 'DOM & browser',
    question: 'What is the DOM?',
    answer:
        'The Document Object Model is the browser\'s live tree of objects '
        'built from the HTML. Each tag becomes an element node that '
        'JavaScript can find, read, change, add or remove; the screen updates '
        'to match.\n\n'
        'The HTML file is only the starting point: after scripts run, the DOM '
        'can look very different from the source.',
    code: r'''const heading = document.querySelector('h1');
heading.textContent = 'Updated by JavaScript';
heading.classList.add('highlight');

const item = document.createElement('li');
item.textContent = 'New item';
document.querySelector('ul').append(item);''',
    keywords: ['document', 'tree', 'element', 'node'],
  ),
  QaEntry(
    id: 'bubbling',
    category: 'DOM & browser',
    question: 'What are event bubbling and capturing?',
    answer:
        'An event travels in three phases: capturing (from the window down '
        'to the target), the target itself, then bubbling (back up to the '
        'window).\n\n'
        'Listeners run in the bubbling phase by default, so a click on a '
        'button also reaches its parent elements. Pass { capture: true } to '
        'listen on the way down, and call event.stopPropagation() to stop '
        'the journey.',
    code: r'''document.querySelector('.card').addEventListener('click', () => {
  console.log('card (runs second)');
});
document.querySelector('.card button').addEventListener('click', (event) => {
  console.log('button (runs first)');
  // event.stopPropagation(); would stop the card listener
});''',
    keywords: ['propagation', 'capture', 'stopPropagation'],
  ),
  QaEntry(
    id: 'delegation',
    category: 'DOM & browser',
    question: 'What is event delegation?',
    answer:
        'Instead of adding a listener to every child, add one listener to a '
        'parent and use event.target to see which child was clicked. Thanks '
        'to bubbling, it also works for children added later, and it uses '
        'less memory.\n\n'
        'event.target.closest(selector) finds the relevant element even when '
        'the click landed on something inside it.',
    code: r'''document.querySelector('#todo-list').addEventListener('click', (event) => {
  const item = event.target.closest('li');
  if (!item) return; // the click was not on an item
  item.classList.toggle('done');
});''',
    keywords: ['closest', 'target', 'listener'],
  ),
  QaEntry(
    id: 'storage',
    category: 'DOM & browser',
    question: 'localStorage, sessionStorage or cookies?',
    answer:
        '• localStorage: about 5 MB of strings per site, kept until cleared. '
        'Good for preferences and drafts.\n'
        '• sessionStorage: the same, but cleared when the tab closes.\n'
        '• Cookies: tiny (about 4 KB) and sent to the server with every '
        'request; used for sessions. Mark them HttpOnly, Secure and SameSite.\n'
        '• IndexedDB: for large or structured data.\n\n'
        'Never store passwords or tokens in localStorage: any script on the '
        'page can read it.',
    code: r'''const settings = { theme: 'dark', fontSize: 18 };
localStorage.setItem('settings', JSON.stringify(settings));
const saved = JSON.parse(localStorage.getItem('settings') ?? '{}');
console.log(saved.theme);''',
    keywords: ['cookie', 'indexeddb', 'persist', 'save'],
  ),
  QaEntry(
    id: 'innerhtml-xss',
    category: 'DOM & browser',
    question: 'Why is innerHTML dangerous?',
    answer:
        'innerHTML parses its string as HTML. If any part of that string '
        'comes from a user or a server, an attacker can inject markup such as '
        '<img src=x onerror="stealCookies()"> and run their code in your page '
        '(cross-site scripting, XSS).\n\n'
        'Use textContent for text, and createElement plus append to build '
        'structure. Only use innerHTML with fixed strings you wrote yourself.',
    code: r'''const comment = '<img src=x onerror="alert(1)">';
// Unsafe: the browser would create the <img> and run its onerror code.
// box.innerHTML = comment;
// Safe: shown as plain text.
document.querySelector('#box').textContent = comment;''',
    keywords: ['xss', 'security', 'textContent', 'injection'],
  ),
  QaEntry(
    id: 'defer-async',
    category: 'DOM & browser',
    question: 'What do defer and async do on a script tag?',
    answer:
        'A plain <script src> stops HTML parsing while the script downloads '
        'and runs.\n\n'
        '• defer: downloads in parallel and runs after the HTML is parsed, '
        'in order. The best default for app code.\n'
        '• async: downloads in parallel and runs as soon as it arrives, in '
        'any order. Good for independent scripts such as analytics.\n'
        '• type="module" scripts are deferred automatically.',
    code: r'''<!-- In the <head>: -->
<script src="app.js" defer></script>
<script src="analytics.js" async></script>
<script type="module" src="main.js"></script>''',
    keywords: ['script', 'loading', 'performance', 'module'],
  ),
  // ---------------------------------------------------------- Career & tools
  QaEntry(
    id: 'practice',
    category: 'Career & tools',
    question: 'How should I practise JavaScript every day?',
    answer:
        '• Predict, then run: before running an example, guess the output. '
        'Every wrong guess teaches you something.\n'
        '• Type code, do not just read it. Change one thing and run it '
        'again.\n'
        '• Build small, complete projects: a calculator, a to-do list, a '
        'quiz, a weather page.\n'
        '• Keep your daily streak with one quiz or the daily challenge; 20 '
        'focused minutes a day beats one long session a week.\n'
        '• Read error messages fully: they name the problem and the line.',
    keywords: ['learn', 'study', 'habit', 'streak'],
  ),
  QaEntry(
    id: 'node-npm',
    category: 'Career & tools',
    question: 'What are Node.js and npm?',
    answer:
        'Node.js runs JavaScript outside the browser, on your computer or a '
        'server. It is used for web servers, APIs and the tools that build '
        'websites.\n\n'
        'npm is Node\'s package manager: npm install adds libraries written '
        'by others to your project and records them in package.json. The '
        'same JavaScript skills work in both places; only the available APIs '
        'differ (no DOM in Node, no file system in the browser).',
    keywords: ['package', 'server', 'backend', 'install'],
  ),
  QaEntry(
    id: 'strict-mode',
    category: 'Career & tools',
    question: 'What is "use strict"?',
    answer:
        'Strict mode turns some silent mistakes into errors: assigning to an '
        'undeclared variable throws instead of creating a global, this is '
        'undefined in plain function calls, and some confusing old features '
        'are forbidden.\n\n'
        'ES modules and class bodies are always strict, so in modern code you '
        'rarely need to write "use strict" yourself.',
    code: r''''use strict';
try {
  undeclared = 5; // a typo would silently create a global without strict mode
} catch (error) {
  console.log(error.name);
}''',
    output: 'ReferenceError',
    keywords: ['strict', 'mode', 'modules'],
  ),
  QaEntry(
    id: 'modules',
    category: 'Career & tools',
    question: 'What are ES modules (import and export)?',
    answer:
        'A module is a file with its own scope. It shares values with export '
        'and uses other modules with import, so large programs can be split '
        'into small files with clear dependencies.\n\n'
        'In a browser, load the entry file with <script type="module">. Try '
        'it in the JS Compiler: open the "DOM counter (ES modules)" example, '
        'or add a file and import from it.',
    code: r'''// math.js
export const add = (a, b) => a + b;
export default function square(n) { return n * n; }

// main.js
import square, { add } from './math.js';
console.log(add(2, 3), square(4));''',
    keywords: ['import', 'export', 'esm', 'files'],
  ),
  QaEntry(
    id: 'debugging',
    category: 'Career & tools',
    question: 'How do I debug JavaScript?',
    answer:
        '1. Read the whole error: its name (TypeError, ReferenceError…), '
        'message and line number. In the JS Compiler, tap "Go to file:line".\n'
        '2. Log what you assume: console.log the values right before the '
        'failing line. console.table is great for arrays of objects.\n'
        '3. In desktop browsers, open DevTools (F12), set breakpoints or add '
        'the debugger; statement, and step through line by line.\n'
        '4. Shrink the problem: remove code until the bug disappears; the '
        'last thing you removed is involved.',
    code: r'''const cart = [{ item: 'Pen', price: 2 }, { item: 'Book' }];
const total = cart.reduce((sum, line) => sum + line.price, 0);
console.log(total); // NaN: which line is missing a price?
console.log(cart.filter((line) => typeof line.price !== 'number').map((l) => l.item).join(', '));''',
    output: '''NaN
Book''',
    keywords: ['error', 'devtools', 'breakpoint', 'console'],
  ),
  QaEntry(
    id: 'next-steps',
    category: 'Career & tools',
    question: 'What should I learn after the JavaScript basics?',
    answer:
        '1. The DOM and events: build interactive pages without libraries.\n'
        '2. Asynchronous code and fetch: load real data from APIs.\n'
        '3. Git and GitHub: save your work and show it to employers.\n'
        '4. A framework such as React, Vue or Svelte, once plain JavaScript '
        'feels comfortable.\n'
        '5. Node.js, or TypeScript for larger projects.\n\n'
        'Build a portfolio of 3–5 small, finished projects; they matter more '
        'than certificates.',
    keywords: ['roadmap', 'react', 'typescript', 'job', 'portfolio'],
  ),
];
