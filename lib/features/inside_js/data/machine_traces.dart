import '../domain/machine_trace.dart';

const _u = Binding.uninitialized;

const _values = MachineTrace(
  id: 'values_references',
  title: 'Values and references',
  summary:
      'Why changing a copy of a number is safe, but changing a copy of '
      'an object is not.',
  lessonId: 'l1_primitives_types',
  code: '''let a = 1;
let b = a;
b = 2;
const p = { n: 1 };
const q = p;
q.n = 2;
console.log(a, b, p.n);''',
  steps: [
    MachineStep(
      line: 1,
      note:
          '`a` holds the number 1 itself. Primitive values such as numbers '
          'and strings sit right inside the name.',
      stack: [
        Frame('Global', [Binding('a', '1')]),
      ],
    ),
    MachineStep(
      line: 2,
      note: '`b = a` copies the value. `a` and `b` each hold their own 1.',
      stack: [
        Frame('Global', [Binding('a', '1'), Binding('b', '1')]),
      ],
    ),
    MachineStep(
      line: 3,
      note: 'Changing `b` cannot touch `a`: nothing was shared.',
      stack: [
        Frame('Global', [Binding('a', '1'), Binding('b', '2')]),
      ],
    ),
    MachineStep(
      line: 4,
      note:
          'The object is made in memory. `p` does not hold the object: it '
          'holds a reference, an arrow pointing at it.',
      stack: [
        Frame('Global', [
          Binding('a', '1'),
          Binding('b', '2'),
          Binding('p', '@o1'),
        ]),
      ],
      heap: [
        HeapObject('o1', 'Object', [Binding('n', '1')]),
      ],
    ),
    MachineStep(
      line: 5,
      note:
          '`q = p` copies the arrow, not the object. Both names now point '
          'at the same single object.',
      stack: [
        Frame('Global', [
          Binding('a', '1'),
          Binding('b', '2'),
          Binding('p', '@o1'),
          Binding('q', '@o1'),
        ]),
      ],
      heap: [
        HeapObject('o1', 'Object', [Binding('n', '1')]),
      ],
    ),
    MachineStep(
      line: 6,
      note:
          '`q.n = 2` follows the arrow and changes the shared object, so '
          '`p` sees the change too.',
      stack: [
        Frame('Global', [
          Binding('a', '1'),
          Binding('b', '2'),
          Binding('p', '@o1'),
          Binding('q', '@o1'),
        ]),
      ],
      heap: [
        HeapObject('o1', 'Object', [Binding('n', '2')]),
      ],
    ),
    MachineStep(
      line: 7,
      note:
          '`a` is still 1 and `b` is 2, but `p.n` is 2: `p` and `q` were '
          'never two objects.',
      stack: [
        Frame('Global', [
          Binding('a', '1'),
          Binding('b', '2'),
          Binding('p', '@o1'),
          Binding('q', '@o1'),
        ]),
      ],
      heap: [
        HeapObject('o1', 'Object', [Binding('n', '2')]),
      ],
      console: ['1 2 2'],
    ),
  ],
);

const _stackGlobals = [
  Binding('square', 'ƒ square'),
  Binding('sumOfSquares', 'ƒ sumOfSquares'),
];

const _callStack = MachineTrace(
  id: 'call_stack',
  title: 'The call stack',
  summary:
      'Each call gets its own frame on top of the stack, and leaves '
      'when it returns.',
  lessonId: 'l2_source_processing_call_stack',
  code: '''function square(n) {
  return n * n;
}
function sumOfSquares(a, b) {
  const total = square(a) + square(b);
  return total;
}
const result = sumOfSquares(2, 3);
console.log(result);''',
  steps: [
    MachineStep(
      note:
          'Before any line runs, the engine makes the global frame. Both '
          'functions are ready to call; `result` exists but cannot be used '
          'yet.',
      stack: [
        Frame('Global', [..._stackGlobals, Binding('result', _u)]),
      ],
    ),
    MachineStep(
      line: 8,
      note:
          'Calling `sumOfSquares(2, 3)` pushes a new frame on top, with its '
          'own `a` and `b`.',
      stack: [
        Frame('Global', [..._stackGlobals, Binding('result', _u)]),
        Frame('sumOfSquares', [
          Binding('a', '2'),
          Binding('b', '3'),
          Binding('total', _u),
        ]),
      ],
    ),
    MachineStep(
      line: 5,
      note:
          '`square(a)` pushes another frame. Only the top frame runs; '
          '`sumOfSquares` waits underneath.',
      stack: [
        Frame('Global', [..._stackGlobals, Binding('result', _u)]),
        Frame('sumOfSquares', [
          Binding('a', '2'),
          Binding('b', '3'),
          Binding('total', _u),
        ]),
        Frame('square', [Binding('n', '2')]),
      ],
    ),
    MachineStep(
      line: 2,
      note:
          '`return n * n` hands back 4. The `square` frame is popped off, '
          'and its `n` is gone.',
      stack: [
        Frame('Global', [..._stackGlobals, Binding('result', _u)]),
        Frame('sumOfSquares', [
          Binding('a', '2'),
          Binding('b', '3'),
          Binding('total', _u),
        ]),
      ],
    ),
    MachineStep(
      line: 5,
      note: '`square(b)` pushes a fresh frame: a new `n`, holding 3.',
      stack: [
        Frame('Global', [..._stackGlobals, Binding('result', _u)]),
        Frame('sumOfSquares', [
          Binding('a', '2'),
          Binding('b', '3'),
          Binding('total', _u),
        ]),
        Frame('square', [Binding('n', '3')]),
      ],
    ),
    MachineStep(
      line: 2,
      note: 'It returns 9 and is popped.',
      stack: [
        Frame('Global', [..._stackGlobals, Binding('result', _u)]),
        Frame('sumOfSquares', [
          Binding('a', '2'),
          Binding('b', '3'),
          Binding('total', _u),
        ]),
      ],
    ),
    MachineStep(
      line: 5,
      note: '4 + 9 is stored in `total`.',
      stack: [
        Frame('Global', [..._stackGlobals, Binding('result', _u)]),
        Frame('sumOfSquares', [
          Binding('a', '2'),
          Binding('b', '3'),
          Binding('total', '13'),
        ]),
      ],
    ),
    MachineStep(
      line: 6,
      note: '`return total` pops `sumOfSquares`, and 13 lands in `result`.',
      stack: [
        Frame('Global', [..._stackGlobals, Binding('result', '13')]),
      ],
    ),
    MachineStep(
      line: 9,
      note:
          '`console.log` runs from the global frame. The stack is back to '
          'where it started.',
      stack: [
        Frame('Global', [..._stackGlobals, Binding('result', '13')]),
      ],
      console: ['13'],
    ),
  ],
);

const _hoisting = MachineTrace(
  id: 'hoisting_tdz',
  title: 'Hoisting and the dead zone',
  summary:
      'Every name exists before its line runs, but `var` and `let` '
      'behave differently until then.',
  lessonId: 'l2_bindings_scope_hoisting',
  code: '''console.log(early);
var early = 'set';
console.log(early);
try {
  console.log(later);
} catch (error) {
  console.log(error.name);
}
let later = 'ready';
console.log(later);''',
  steps: [
    MachineStep(
      note:
          'Before running, the engine sets up every name in the scope. '
          '`var early` starts as `undefined`; `let later` exists but is '
          'uninitialized, in its temporal dead zone.',
      stack: [
        Frame('Global', [Binding('early', 'undefined'), Binding('later', _u)]),
      ],
    ),
    MachineStep(
      line: 1,
      note:
          'Reading `early` works, but gives `undefined`: its assignment has '
          'not run yet.',
      stack: [
        Frame('Global', [Binding('early', 'undefined'), Binding('later', _u)]),
      ],
      console: ['undefined'],
    ),
    MachineStep(
      line: 2,
      note: 'Now the assignment runs.',
      stack: [
        Frame('Global', [Binding('early', "'set'"), Binding('later', _u)]),
      ],
      console: ['undefined'],
    ),
    MachineStep(
      line: 3,
      note: '`early` holds its value.',
      stack: [
        Frame('Global', [Binding('early', "'set'"), Binding('later', _u)]),
      ],
      console: ['undefined', 'set'],
    ),
    MachineStep(
      line: 5,
      note:
          '`later` is still in its dead zone, so reading it throws a '
          '`ReferenceError` instead of giving `undefined`.',
      stack: [
        Frame('Global', [Binding('early', "'set'"), Binding('later', _u)]),
      ],
      console: ['undefined', 'set'],
    ),
    MachineStep(
      line: 7,
      note: 'The `catch` block receives the error in its own scope.',
      stack: [
        Frame('Global', [Binding('early', "'set'"), Binding('later', _u)]),
        Frame('catch block', [Binding('error', 'ReferenceError')]),
      ],
      console: ['undefined', 'set', 'ReferenceError'],
    ),
    MachineStep(
      line: 9,
      note: 'The `let` line runs: `later` leaves the dead zone with its value.',
      stack: [
        Frame('Global', [
          Binding('early', "'set'"),
          Binding('later', "'ready'"),
        ]),
      ],
      console: ['undefined', 'set', 'ReferenceError'],
    ),
    MachineStep(
      line: 10,
      note: 'From here on, `later` reads like any other name.',
      stack: [
        Frame('Global', [
          Binding('early', "'set'"),
          Binding('later', "'ready'"),
        ]),
      ],
      console: ['undefined', 'set', 'ReferenceError', 'ready'],
    ),
  ],
);

const _closureScope = HeapObject('s1', "makeCounter's scope", [
  Binding('count', '0'),
]);
const _next = HeapObject('f1', 'ƒ next', [Binding('[[Scope]]', '@s1')]);

const _closures = MachineTrace(
  id: 'closures',
  title: 'A closure keeps its scope',
  summary: 'Why `count` survives after `makeCounter` has returned.',
  lessonId: 'l2_functions_callbacks_closures',
  code: '''function makeCounter() {
  let count = 0;
  return function next() {
    count += 1;
    return count;
  };
}
const counter = makeCounter();
console.log(counter());
console.log(counter());''',
  steps: [
    MachineStep(
      note:
          'The global frame holds `makeCounter`, ready to call, and '
          '`counter`, not yet usable.',
      stack: [
        Frame('Global', [
          Binding('makeCounter', 'ƒ makeCounter'),
          Binding('counter', _u),
        ]),
      ],
    ),
    MachineStep(
      line: 2,
      note:
          'Calling `makeCounter()` pushes its frame. Its variable `count` '
          'lives in a scope made for this one call.',
      stack: [
        Frame('Global', [
          Binding('makeCounter', 'ƒ makeCounter'),
          Binding('counter', _u),
        ]),
        Frame('makeCounter', [Binding('scope', '@s1')]),
      ],
      heap: [_closureScope],
    ),
    MachineStep(
      line: 3,
      note:
          'The function `next` is created with a hidden link, `[[Scope]]`, '
          'to the scope it was made in.',
      stack: [
        Frame('Global', [
          Binding('makeCounter', 'ƒ makeCounter'),
          Binding('counter', _u),
        ]),
        Frame('makeCounter', [Binding('scope', '@s1')]),
      ],
      heap: [_closureScope, _next],
    ),
    MachineStep(
      line: 8,
      note:
          'The frame is popped. Normally its scope would be thrown away, '
          'but `next` still links to it, so it stays in memory. `counter` '
          'now points at `next`.',
      stack: [
        Frame('Global', [
          Binding('makeCounter', 'ƒ makeCounter'),
          Binding('counter', '@f1'),
        ]),
      ],
      heap: [_closureScope, _next],
    ),
    MachineStep(
      line: 4,
      note:
          '`counter()` runs `next`. `count` is not in its own frame, so the '
          'lookup follows `[[Scope]]` to the kept scope and adds 1 there.',
      stack: [
        Frame('Global', [
          Binding('makeCounter', 'ƒ makeCounter'),
          Binding('counter', '@f1'),
        ]),
        Frame('next'),
      ],
      heap: [
        HeapObject('s1', "makeCounter's scope", [Binding('count', '1')]),
        _next,
      ],
    ),
    MachineStep(
      line: 9,
      note:
          '`next` returns 1 and is popped. The scope, with `count` at 1, '
          'is still there.',
      stack: [
        Frame('Global', [
          Binding('makeCounter', 'ƒ makeCounter'),
          Binding('counter', '@f1'),
        ]),
      ],
      heap: [
        HeapObject('s1', "makeCounter's scope", [Binding('count', '1')]),
        _next,
      ],
      console: ['1'],
    ),
    MachineStep(
      line: 4,
      note: 'The second call finds the same remembered `count` and makes it 2.',
      stack: [
        Frame('Global', [
          Binding('makeCounter', 'ƒ makeCounter'),
          Binding('counter', '@f1'),
        ]),
        Frame('next'),
      ],
      heap: [
        HeapObject('s1', "makeCounter's scope", [Binding('count', '2')]),
        _next,
      ],
      console: ['1'],
    ),
    MachineStep(
      line: 10,
      note:
          'Each `makeCounter()` call would make a fresh scope, so two '
          'counters would never share a count.',
      stack: [
        Frame('Global', [
          Binding('makeCounter', 'ƒ makeCounter'),
          Binding('counter', '@f1'),
        ]),
      ],
      heap: [
        HeapObject('s1', "makeCounter's scope", [Binding('count', '2')]),
        _next,
      ],
      console: ['1', '2'],
    ),
  ],
);

const _user = HeapObject('o1', 'user', [
  Binding('name', "'Ada'"),
  Binding('hello', 'ƒ hello'),
]);
const _bound = HeapObject('f2', 'bound ƒ hello', [
  Binding('[[BoundThis]]', '@o1'),
]);

const _this = MachineTrace(
  id: 'this_binding',
  title: 'The call site sets this',
  summary:
      'The same function gets a different `this` depending on how it '
      'is called.',
  lessonId: 'l2_this_function_invocation',
  code: """'use strict';
const user = {
  name: 'Ada',
  hello() { return this === undefined ? 'no receiver' : this.name; },
};
console.log(user.hello());
const loose = user.hello;
console.log(loose());
const bound = user.hello.bind(user);
console.log(bound());""",
  steps: [
    MachineStep(
      line: 2,
      note: '`user` points at an object holding a name and a method.',
      stack: [
        Frame('Global', [
          Binding('user', '@o1'),
          Binding('loose', _u),
          Binding('bound', _u),
        ]),
      ],
      heap: [_user],
    ),
    MachineStep(
      line: 6,
      note:
          '`user.hello()` has `user` before the dot, so inside the call '
          '`this` is `user`.',
      stack: [
        Frame('Global', [
          Binding('user', '@o1'),
          Binding('loose', _u),
          Binding('bound', _u),
        ]),
        Frame('hello', [Binding('this', '@o1')]),
      ],
      heap: [_user],
    ),
    MachineStep(
      line: 6,
      note: 'So it reads `user.name`.',
      stack: [
        Frame('Global', [
          Binding('user', '@o1'),
          Binding('loose', _u),
          Binding('bound', _u),
        ]),
      ],
      heap: [_user],
      console: ['Ada'],
    ),
    MachineStep(
      line: 7,
      note:
          '`loose` holds the very same function. Nothing about the '
          'function has changed.',
      stack: [
        Frame('Global', [
          Binding('user', '@o1'),
          Binding('loose', 'ƒ hello'),
          Binding('bound', _u),
        ]),
      ],
      heap: [_user],
      console: ['Ada'],
    ),
    MachineStep(
      line: 8,
      note:
          '`loose()` has nothing before the dot. In strict mode, `this` is '
          'then `undefined`: the function forgot nothing, it was simply '
          'called without a receiver.',
      stack: [
        Frame('Global', [
          Binding('user', '@o1'),
          Binding('loose', 'ƒ hello'),
          Binding('bound', _u),
        ]),
        Frame('hello', [Binding('this', 'undefined')]),
      ],
      heap: [_user],
      console: ['Ada'],
    ),
    MachineStep(
      line: 8,
      note: 'So it reports that there was no receiver.',
      stack: [
        Frame('Global', [
          Binding('user', '@o1'),
          Binding('loose', 'ƒ hello'),
          Binding('bound', _u),
        ]),
      ],
      heap: [_user],
      console: ['Ada', 'no receiver'],
    ),
    MachineStep(
      line: 9,
      note:
          '`bind` makes a new function that remembers `user` as its '
          '`this`.',
      stack: [
        Frame('Global', [
          Binding('user', '@o1'),
          Binding('loose', 'ƒ hello'),
          Binding('bound', '@f2'),
        ]),
      ],
      heap: [_user, _bound],
      console: ['Ada', 'no receiver'],
    ),
    MachineStep(
      line: 10,
      note:
          'However it is called, a bound function calls the original with '
          'the `this` it was given.',
      stack: [
        Frame('Global', [
          Binding('user', '@o1'),
          Binding('loose', 'ƒ hello'),
          Binding('bound', '@f2'),
        ]),
        Frame('hello', [Binding('this', '@o1')]),
      ],
      heap: [_user, _bound],
      console: ['Ada', 'no receiver'],
    ),
    MachineStep(
      line: 10,
      note: 'Same function three times; three call sites decided `this`.',
      stack: [
        Frame('Global', [
          Binding('user', '@o1'),
          Binding('loose', 'ƒ hello'),
          Binding('bound', '@f2'),
        ]),
      ],
      heap: [_user, _bound],
      console: ['Ada', 'no receiver', 'Ada'],
    ),
  ],
);

const _animal = HeapObject('o1', 'animal', [
  Binding('describe', 'ƒ describe'),
  Binding('[[Prototype]]', 'Object.prototype'),
]);

const _prototypes = MachineTrace(
  id: 'prototype_chain',
  title: 'Following the prototype chain',
  summary:
      'An object can use a method it does not have, by following a '
      'hidden link.',
  lessonId: 'l2_prototypes_classes_memory',
  code: r'''const animal = {
  describe() {
    return `${this.name} says ${this.sound}`;
  },
};
const cat = Object.create(animal);
cat.name = 'Tom';
cat.sound = 'meow';
console.log(cat.describe());
console.log(Object.hasOwn(cat, 'describe'));''',
  steps: [
    MachineStep(
      line: 1,
      note:
          '`animal` holds one method. Like every plain object, it links to '
          '`Object.prototype`.',
      stack: [
        Frame('Global', [Binding('animal', '@o1'), Binding('cat', _u)]),
      ],
      heap: [_animal],
    ),
    MachineStep(
      line: 6,
      note:
          '`Object.create(animal)` makes an empty object whose hidden '
          '`[[Prototype]]` link points at `animal`.',
      stack: [
        Frame('Global', [Binding('animal', '@o1'), Binding('cat', '@o2')]),
      ],
      heap: [
        _animal,
        HeapObject('o2', 'cat', [Binding('[[Prototype]]', '@o1')]),
      ],
    ),
    MachineStep(
      line: 8,
      note:
          '`name` and `sound` are added to `cat` itself: its own '
          'properties.',
      stack: [
        Frame('Global', [Binding('animal', '@o1'), Binding('cat', '@o2')]),
      ],
      heap: [
        _animal,
        HeapObject('o2', 'cat', [
          Binding('[[Prototype]]', '@o1'),
          Binding('name', "'Tom'"),
          Binding('sound', "'meow'"),
        ]),
      ],
    ),
    MachineStep(
      line: 9,
      note:
          'Looking up `cat.describe`: it is not on `cat`, so the engine '
          'follows `[[Prototype]]` to `animal` and finds it there. The call '
          'site is `cat.`, so `this` is `cat`.',
      stack: [
        Frame('Global', [Binding('animal', '@o1'), Binding('cat', '@o2')]),
        Frame('describe', [Binding('this', '@o2')]),
      ],
      heap: [
        _animal,
        HeapObject('o2', 'cat', [
          Binding('[[Prototype]]', '@o1'),
          Binding('name', "'Tom'"),
          Binding('sound', "'meow'"),
        ]),
      ],
    ),
    MachineStep(
      line: 9,
      note: '`this.name` and `this.sound` are found on `cat` itself.',
      stack: [
        Frame('Global', [Binding('animal', '@o1'), Binding('cat', '@o2')]),
      ],
      heap: [
        _animal,
        HeapObject('o2', 'cat', [
          Binding('[[Prototype]]', '@o1'),
          Binding('name', "'Tom'"),
          Binding('sound', "'meow'"),
        ]),
      ],
      console: ['Tom says meow'],
    ),
    MachineStep(
      line: 10,
      note:
          '`describe` was borrowed through the link, never copied: `cat` '
          'does not own it.',
      stack: [
        Frame('Global', [Binding('animal', '@o1'), Binding('cat', '@o2')]),
      ],
      heap: [
        _animal,
        HeapObject('o2', 'cat', [
          Binding('[[Prototype]]', '@o1'),
          Binding('name', "'Tom'"),
          Binding('sound', "'meow'"),
        ]),
      ],
      console: ['Tom says meow', 'false'],
    ),
  ],
);

const _eventLoop = MachineTrace(
  id: 'event_loop',
  title: 'The event loop',
  summary: 'Why a 0 ms timer still runs after a promise callback.',
  lessonId: 'l3_event_loop_scheduling',
  code: '''console.log('A: script starts');
setTimeout(() => {
  console.log('D: timer task');
}, 0);
Promise.resolve().then(() => {
  console.log('C: promise job');
});
console.log('B: script ends');''',
  steps: [
    MachineStep(
      line: 1,
      note: 'The whole script runs as one piece of work on the stack.',
      stack: [Frame('script')],
      console: ['A: script starts'],
    ),
    MachineStep(
      line: 2,
      note:
          '`setTimeout` hands the callback to the timer. Even with 0 ms it '
          'only joins the task queue, and tasks wait for an empty stack.',
      stack: [Frame('script')],
      tasks: ['timer callback'],
      console: ['A: script starts'],
    ),
    MachineStep(
      line: 5,
      note:
          'The promise is already resolved, so its `then` callback joins '
          'the microtask queue.',
      stack: [Frame('script')],
      microtasks: ['then callback'],
      tasks: ['timer callback'],
      console: ['A: script starts'],
    ),
    MachineStep(
      line: 8,
      note: 'The script keeps going: nothing waiting can interrupt it.',
      stack: [Frame('script')],
      microtasks: ['then callback'],
      tasks: ['timer callback'],
      console: ['A: script starts', 'B: script ends'],
    ),
    MachineStep(
      note:
          'The script has finished and the stack is empty. The event loop '
          'now runs every waiting microtask before anything else.',
      microtasks: ['then callback'],
      tasks: ['timer callback'],
      console: ['A: script starts', 'B: script ends'],
    ),
    MachineStep(
      line: 6,
      note: 'The promise callback runs.',
      stack: [Frame('then callback')],
      tasks: ['timer callback'],
      console: ['A: script starts', 'B: script ends', 'C: promise job'],
    ),
    MachineStep(
      note:
          'No microtasks are left. Only now does the loop take the next '
          'task.',
      tasks: ['timer callback'],
      console: ['A: script starts', 'B: script ends', 'C: promise job'],
    ),
    MachineStep(
      line: 3,
      note: 'The timer callback runs last, although its delay was 0.',
      stack: [Frame('timer callback')],
      console: [
        'A: script starts',
        'B: script ends',
        'C: promise job',
        'D: timer task',
      ],
    ),
  ],
);

const _await = MachineTrace(
  id: 'async_await',
  title: 'What await really does',
  summary: '`await` pauses one function, not the page.',
  lessonId: 'l3_async_await_data_loading',
  code: r'''async function load() {
  console.log('2: load starts');
  const value = await Promise.resolve('data');
  console.log(`4: got ${value}`);
}
console.log('1: before');
load();
console.log('3: after');''',
  steps: [
    MachineStep(
      line: 6,
      note: 'The script starts on the stack.',
      stack: [
        Frame('script', [Binding('load', 'ƒ load')]),
      ],
      console: ['1: before'],
    ),
    MachineStep(
      line: 2,
      note:
          'Calling `load()` pushes its frame, and it runs like any other '
          'function, up to the first `await`.',
      stack: [
        Frame('script', [Binding('load', 'ƒ load')]),
        Frame('load', [Binding('value', _u)]),
      ],
      console: ['1: before', '2: load starts'],
    ),
    MachineStep(
      line: 3,
      note:
          '`await` pauses `load`: its frame is set aside, and the rest of '
          'it is queued to resume once the promise settles, as a microtask.',
      stack: [
        Frame('script', [Binding('load', 'ƒ load')]),
      ],
      microtasks: ['resume load'],
      console: ['1: before', '2: load starts'],
    ),
    MachineStep(
      line: 8,
      note: 'Back in the script, which carries on: nothing was blocked.',
      stack: [
        Frame('script', [Binding('load', 'ƒ load')]),
      ],
      microtasks: ['resume load'],
      console: ['1: before', '2: load starts', '3: after'],
    ),
    MachineStep(
      note: 'The stack is empty, so the waiting microtask runs.',
      microtasks: ['resume load'],
      console: ['1: before', '2: load starts', '3: after'],
    ),
    MachineStep(
      line: 4,
      note:
          '`load` resumes where it stopped, with `value` set to the '
          "promise's result.",
      stack: [
        Frame('load', [Binding('value', "'data'")]),
      ],
      console: ['1: before', '2: load starts', '3: after', '4: got data'],
    ),
  ],
);

const _page = [
  DomNode('document', 0),
  DomNode('<html>', 1),
  DomNode('<head>', 2),
  DomNode('<body>', 2),
  DomNode('<h1>', 3),
  DomNode('"Shopping"', 4),
];

const _domTree = MachineTrace(
  id: 'dom_tree',
  title: 'Building part of the page',
  summary:
      'New elements live off the page until they are attached to the '
      'tree.',
  lessonId: 'l4_markup_dom_tree',
  runsInNode: false,
  code: '''const list = document.createElement('ul');
const item = document.createElement('li');
item.textContent = 'Milk';
list.append(item);
document.body.append(list);
console.log(document.body.lastElementChild.tagName);''',
  steps: [
    MachineStep(
      note:
          'The parser has already turned `<h1>Shopping</h1>` into a tree '
          'of nodes: elements, with a text node inside.',
      stack: [Frame('script')],
      dom: _page,
    ),
    MachineStep(
      line: 1,
      note:
          '`createElement` makes a new element, but it is not in the page: '
          'nothing on screen changes.',
      stack: [
        Frame('script', [Binding('list', '<ul>')]),
      ],
      dom: _page,
      offPage: [DomNode('<ul>', 0)],
    ),
    MachineStep(
      line: 2,
      note: 'Another element, also off the page, on its own.',
      stack: [
        Frame('script', [Binding('list', '<ul>'), Binding('item', '<li>')]),
      ],
      dom: _page,
      offPage: [DomNode('<ul>', 0), DomNode('<li>', 0)],
    ),
    MachineStep(
      line: 3,
      note: '`textContent` gives the `<li>` a text node child.',
      stack: [
        Frame('script', [Binding('list', '<ul>'), Binding('item', '<li>')]),
      ],
      dom: _page,
      offPage: [DomNode('<ul>', 0), DomNode('<li>', 0), DomNode('"Milk"', 1)],
    ),
    MachineStep(
      line: 4,
      note: '`append` puts the item inside the list. Still off the page.',
      stack: [
        Frame('script', [Binding('list', '<ul>'), Binding('item', '<li>')]),
      ],
      dom: _page,
      offPage: [DomNode('<ul>', 0), DomNode('<li>', 1), DomNode('"Milk"', 2)],
    ),
    MachineStep(
      line: 5,
      note:
          'Appending to `body` attaches the whole little tree at once: one '
          'change to the page, then the browser can draw it.',
      stack: [
        Frame('script', [Binding('list', '<ul>'), Binding('item', '<li>')]),
      ],
      dom: [
        ..._page,
        DomNode('<ul>', 3),
        DomNode('<li>', 4),
        DomNode('"Milk"', 5),
      ],
    ),
    MachineStep(
      line: 6,
      note:
          'The `<ul>` is now the last element in `body`. Its item and text '
          'came with it: they went in as one piece.',
      stack: [
        Frame('script', [Binding('list', '<ul>'), Binding('item', '<li>')]),
      ],
      dom: [
        ..._page,
        DomNode('<ul>', 3),
        DomNode('<li>', 4),
        DomNode('"Milk"', 5),
      ],
      console: ['UL'],
    ),
  ],
);

List<DomNode> _card({String? at}) => [
  DomNode('document', 0, focus: at == 'document'),
  DomNode('<html>', 1, focus: at == 'html'),
  DomNode('<body>', 2, focus: at == 'body'),
  DomNode('<div id="card">', 3, focus: at == 'card'),
  DomNode('<button id="buy">', 4, focus: at == 'buy'),
  const DomNode('"Buy"', 5),
];

final _eventFlow = MachineTrace(
  id: 'event_flow',
  title: 'An event travels the tree',
  summary: 'A click goes down to its target, then bubbles back up.',
  lessonId: 'l5_event_flow',
  runsInNode: false,
  code: '''const card = document.querySelector('#card');
const buy = document.querySelector('#buy');
card.addEventListener('click', () => console.log('card (capture)'), true);
buy.addEventListener('click', () => console.log('button (target)'));
card.addEventListener('click', () => console.log('card (bubble)'));
buy.click();''',
  steps: [
    MachineStep(
      line: 5,
      note:
          'Three listeners are waiting: one on the card for the capture '
          'phase, one on the button, and one on the card for bubbling.',
      stack: [Frame('script')],
      dom: _card(),
    ),
    MachineStep(
      line: 6,
      note:
          '`buy.click()` sends a click. It starts at the top of the tree '
          'and travels down toward the button: the capture phase.',
      stack: [Frame('script')],
      dom: _card(at: 'document'),
    ),
    MachineStep(
      line: 3,
      note:
          "On the way down it reaches the card, whose capture listener "
          'runs first.',
      stack: [Frame('script'), Frame('card capture listener')],
      dom: _card(at: 'card'),
      console: ['card (capture)'],
    ),
    MachineStep(
      line: 4,
      note: "At the target, the button's own listener runs.",
      stack: [Frame('script'), Frame('button listener')],
      dom: _card(at: 'buy'),
      console: ['card (capture)', 'button (target)'],
    ),
    MachineStep(
      line: 5,
      note:
          "Then it bubbles back up, and the card's normal listener runs on "
          'the way.',
      stack: [Frame('script'), Frame('card bubble listener')],
      dom: _card(at: 'card'),
      console: ['card (capture)', 'button (target)', 'card (bubble)'],
    ),
    MachineStep(
      note:
          'It keeps bubbling past `body`, `html` and `document`. No '
          'listeners there, so nothing more is logged.',
      dom: _card(at: 'document'),
      console: ['card (capture)', 'button (target)', 'card (bubble)'],
    ),
  ],
);

/// Every walkthrough, in course order.
final machineTraces = <MachineTrace>[
  _values,
  _callStack,
  _hoisting,
  _closures,
  _this,
  _prototypes,
  _eventLoop,
  _await,
  _domTree,
  _eventFlow,
];

/// The walkthrough for a lesson, if it has one.
MachineTrace? traceForLesson(String lessonId) {
  for (final trace in machineTraces) {
    if (trace.lessonId == lessonId) return trace;
  }
  return null;
}
