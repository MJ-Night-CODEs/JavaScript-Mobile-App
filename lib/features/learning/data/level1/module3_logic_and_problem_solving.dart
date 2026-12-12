import '../../domain/curriculum_models.dart';

/// Additional Level 1 lessons, grouped into focused modules below.
final _level1AdditionalLessons = <Lesson>[
  _lesson(
    id: 'l1_operators_coercion',
    title: 'Operators, Comparisons & Coercion',
    contentVersion: 2,
    subtitle: 'How JavaScript turns operands into values and decisions',
    order: 5,
    minutes: 10,
    analogy: 'An operator is like a small machine that follows one rule. The same `+` machine adds numbers or joins text depending on what goes in. A comparison machine checks its inputs and returns yes or no.',
    tokenDefinitions: const {
      'console':
          'Host-provided object used to send diagnostic output to the console.',
      'log': 'Console method that displays the values passed to it.',
      'Boolean': 'Built-in function that makes a value’s truthiness visible as true or false.',
      '===': 'Strict equality operator: checks type and value without converting the operands first.',
      '==': 'Loose equality operator: may convert operand types before comparing.',
      '||': 'Logical OR: returns the first truthy operand, or the last operand if none are truthy.',
      '??': 'Nullish coalescing operator: uses its right operand only when the left is null or undefined.',
    },
    terms: const {
      'Operator': 'A symbol or keyword that combines or transforms values.',
      'Coercion':
          'Automatic conversion of a value to another type for an operation.',
      'Strict equality':
          '`===` compares without converting unlike types first.',
      'Truthy value': 'A value treated as true in a Boolean test; falsy values include `false`, `0`, `""`, `null`, and `undefined`.',
    },
    intro: 'Operators do not all behave like arithmetic. `+` can add numbers or join strings, while `===` compares both type and value. JavaScript also converts values in conditions, so knowing the conversion rule helps explain surprising results.',
    problem: 'Explicit comparisons and conversions prevent bugs such as treating the string `"0"` like the number `0` or relying on loose equality.',
    why: 'JavaScript runs on many kinds of input, including text from forms. Its conversion rules let programs combine values, but those rules should be made visible when the result matters.',
    misunderstandings: const [
      '`==` may convert types; `===` does not.',
      '`&&` and `||` return one of their operands, not always a Boolean.',
      '`"0"` is truthy even though the numeric value `0` is falsy.',
    ],
    modelTitle: 'An operator evaluates its operands first',
    modelCaption: 'The result depends on the operator and the operand types.',
    model: 'Operands → operator rule → converted or compared values → result',
    connections: 'These same truthiness rules control `if`, loops, and default values with `||` and `??`.',
    modelSteps: const [
      'Read the operator and the values on its left and right.',
      'Check their types. For plus, a string operand can turn the operation into joining text.',
      'Apply the operator rule: compare, convert, combine, or choose an operand.',
      'Use the resulting value; a later condition may convert it to true or false.',
    ],
    demo: '''
console.log(2 + 3);          // numeric addition
console.log('2' + 3);        // string concatenation
console.log('2' === 2);      // strict comparison
console.log(Boolean('0'));   // non-empty strings are truthy
console.log(0 || 10);        // || returns the first truthy operand''',
    notes: const [
      CodeLineNote(
        lineLabel: 'Line 1',
        explanation: '`2 + 3` produces the number `5`.',
      ),
      CodeLineNote(
        lineLabel: 'Line 2',
        explanation: 'When either `+` operand is a string, JavaScript converts the other operand to text and concatenates.',
      ),
      CodeLineNote(
        lineLabel: 'Line 3',
        explanation: '`===` compares both type and value, so a string 2 does not equal a number 2.',
      ),
      CodeLineNote(
        lineLabel: 'Line 4',
        explanation: '`Boolean` converts the non-empty string 0 to true. Truthiness is not the same as numeric meaning.',
      ),
      CodeLineNote(
        lineLabel: 'Line 5',
        explanation: '`0` is falsy, so `||` returns the other operand, 10. It returns an operand rather than forcing a Boolean.',
      ),
    ],
    output: '5\n23\nfalse\ntrue\n10',
    demoWhy: 'The `+` operator is overloaded for numbers and strings. The other examples apply strict equality and Boolean conversion rules.',
    workedExamples: const [
      WorkedExample(
        title: 'Convert form text before calculating',
        code: '''const typedPrice = '12';
const price = Number(typedPrice);
const total = price + 3;
console.log(total, typeof total);''',
        expectedOutput: '15 number',
        explanation: 'Form fields provide text. Convert that text deliberately before doing arithmetic so plus does not join strings.',
        lineNotes: [
          CodeLineNote(
            lineLabel: 'Line 1',
            explanation: '`typedPrice` contains the string 12, like text read from an input field.',
          ),
          CodeLineNote(
            lineLabel: 'Line 2',
            explanation:
                '`Number` converts the numeric string to the number 12.',
          ),
          CodeLineNote(
            lineLabel: 'Line 3',
            explanation:
                'Both operands are numbers, so plus adds them and stores 15.',
          ),
          CodeLineNote(
            lineLabel: 'Line 4',
            explanation: 'The log shows both the result and its type, confirming this was arithmetic.',
          ),
        ],
      ),
      WorkedExample(
        title: 'Keep a real zero while choosing a fallback',
        code: '''const savedVolume = 0;
const volumeWithOr = savedVolume || 5;
const volumeWithNullish = savedVolume ?? 5;
console.log(volumeWithOr, volumeWithNullish);''',
        expectedOutput: '5 0',
        explanation: '`||` treats zero as missing because zero is falsy. `??` only treats null and undefined as missing, so it preserves zero.',
        lineNotes: [
          CodeLineNote(
            lineLabel: 'Line 1',
            explanation: '`savedVolume` is a valid numeric value, even though zero is falsy.',
          ),
          CodeLineNote(
            lineLabel: 'Line 2',
            explanation: '`||` sees a falsy left operand and selects 5.',
          ),
          CodeLineNote(
            lineLabel: 'Line 3',
            explanation: '`??` sees that zero is neither null nor undefined, so it keeps zero.',
          ),
          CodeLineNote(
            lineLabel: 'Line 4',
            explanation:
                'The two fallback rules produce different values: 5 and 0.',
          ),
        ],
      ),
    ],
    question: 'What do these comparisons and fallback expression produce?',
    predictionCode: '''
console.log('5' == 5, '5' === 5);
console.log('' || 'fallback');''',
    options: const [
      'true true, then an empty string',
      'true false, then fallback',
      'false false, then fallback',
      'true false, then false',
    ],
    answer: 1,
    predictionWhy: '`==` converts the number to text, `===` compares types too, and the empty string is falsy so `||` returns `fallback`.',
    wrong: const {
      0: 'Strict equality does not coerce types, and the empty string is falsy.',
      2: 'Loose equality converts these values, so the first comparison is true.',
      3: '`||` returns one of its operands. Here that operand is the fallback string.',
    },
    experimentInstructions: 'Change one operand at a time and compare `==`, `===`, `Boolean(value)`, `||`, and `??` in the console.',
    html: '<p>Open the console to compare JavaScript operator results.</p>',
    css: 'body { font-family: sans-serif; padding: 16px; }',
    js: '''
console.log('0 || 10:', 0 || 10);
console.log('0 ?? 10:', 0 ?? 10);
console.log('"0" truthy:', Boolean('0'));''',
    tryItems: const [
      'Replace `||` with `??`; notice that `0` is kept because it is not nullish.',
      'Compare `Number("12")`, `Number("hello")`, and `String(12)`.',
    ],
    summary: 'Use strict equality by default and make conversions explicit when input types may vary.',
    rule: 'Operators follow ECMAScript conversion rules; `&&` and `||` return operands, while comparison operators produce Booleans.',
    elsewhere: 'Validate form input before calculations and distinguish a missing value from a valid falsy value such as zero.',
    exercises: const [
      LessonExercise(
        id: 'l1_operators_ex1',
        type: AssessmentType.multipleChoice,
        conceptTag: 'truthiness',
        learningObjective:
            'Identify falsy values without guessing from their spelling.',
        instructions: 'Which value is falsy in JavaScript?',
        options: ['"0"', '[]', '0', '{}'],
        correctOptionIndex: 2,
        wrongOptionFeedback: {
          0: 'A non-empty string is truthy.',
          1: 'Arrays are objects, and objects are truthy.',
          3: 'Plain objects are truthy.',
        },
        hints: [
          'JavaScript has a small, specific set of falsy values.',
          'The number zero is falsy; the string containing zero is truthy.',
        ],
        explanation: 'The number `0` is falsy. The string `"0"`, an empty array, and an empty object are truthy.',
      ),
      LessonExercise(
        id: 'l1_operators_ex2',
        type: AssessmentType.codeCompletion,
        conceptTag: 'strict_comparison',
        learningObjective: 'Write a guard that accepts only a positive number.',
        instructions: 'Complete `isPositiveNumber(value)` so it returns true only for a number greater than zero.',
        starterCode: 'function isPositiveNumber(value) {\n  // Check both type and value\n}',
        behavioralTests: [
          BehavioralTestCase(
            description: 'accepts 3',
            assertionScript: 'return isPositiveNumber(3) === true;',
          ),
          BehavioralTestCase(
            description: 'rejects "3"',
            assertionScript: 'return isPositiveNumber("3") === false;',
          ),
          BehavioralTestCase(
            description: 'rejects zero',
            assertionScript: 'return isPositiveNumber(0) === false;',
          ),
        ],
        hints: [
          'Use `typeof value` to check its type.',
          'Combine `typeof value === "number"` with `value > 0`.',
        ],
        referenceSolution: 'function isPositiveNumber(value) {\n  return typeof value === "number" && value > 0;\n}',
        explanation: 'Checking type and value separately avoids accepting numeric strings through coercion.',
      ),
    ],
  ),
  _lesson(
    id: 'l1_conditions_loops',
    contentVersion: 2,
    title: 'Conditionals & Loops',
    subtitle: 'Choose a path and repeat work with a clear stopping rule',
    order: 6,
    minutes: 10,
    analogy: 'A condition is like a traffic signal: its value decides which road the program takes. A loop is like checking a checklist repeatedly; it needs a clear finish rule and a step that moves toward it.',
    tokenDefinitions: const {
      'scores': 'Variable name: refers to the array of scores that the loop will inspect.',
      'total': 'Variable name: stores the running sum and changes when a score qualifies.',
      'for': 'Loop keyword that groups an initialization, a repeat condition, and an update.',
      'i': 'Loop variable: the current array index, beginning at zero.',
      'length':
          'Array property that reports how many items the array contains.',
      'if': 'Conditional keyword: runs its body only when the condition is truthy.',
      '>=': 'Greater-than-or-equal operator: true when the left number is at least the right number.',
      '+=': 'Addition assignment: adds the right operand to the current value and stores the sum.',
    },
    terms: const {
      'Condition': 'An expression converted to true or false to choose a path.',
      'Iteration': 'One repetition of a loop body.',
      'Loop invariant': 'A fact that remains true while a loop progresses toward its stopping condition.',
    },
    intro: 'Programs use `if` and `else` to choose between paths. Loops repeat a block while a condition remains true. A useful loop has an initialization, a condition, and an update that moves toward stopping.',
    problem: 'Conditions express decisions; loops handle repeated work without copying the same statements many times.',
    why: 'JavaScript executes statements in order, but real programs need to respond to different values and process collections of unknown length.',
    misunderstandings: const [
      'An `else if` branch runs only when earlier conditions were false.',
      'A `for` loop update runs after the body, including after `continue`.',
      'A loop that never changes its condition can run forever.',
    ],
    modelTitle: 'A loop repeats until its condition changes',
    modelCaption: 'Trace the state on every iteration.',
    model: 'initialize → test condition → run body → update state ↺ → test again → stop',
    connections: 'Arrays provide `forEach`, `map`, and other methods for common forms of iteration.',
    modelSteps: const [
      'Set the starting state, such as an index of zero.',
      'Test the condition before each pass; stop when it becomes false.',
      'Run the body, including any if decision inside it.',
      'Update the state so the next pass makes progress toward stopping.',
    ],
    demo: '''
const scores = [4, 7, 2];
let total = 0;
for (let i = 0; i < scores.length; i++) {
  if (scores[i] >= 5) total += scores[i];
}
console.log(total);''',
    notes: const [
      CodeLineNote(
        lineLabel: 'Line 1',
        explanation: 'The array contains three values to inspect.',
      ),
      CodeLineNote(
        lineLabel: 'Line 2',
        explanation: '`total` starts at zero and will hold the sum of scores that pass the test.',
      ),
      CodeLineNote(
        lineLabel: 'Line 3',
        explanation: '`i` starts at zero, increases by one, and the loop stops when it reaches the array length.',
      ),
      CodeLineNote(
        lineLabel: 'Line 4',
        explanation: 'The loop checks the current score. Only values at least 5 contribute to total.',
      ),
      CodeLineNote(
        lineLabel: 'Line 5',
        explanation: 'This brace ends the loop body; execution then applies the update and checks the condition again.',
      ),
      CodeLineNote(
        lineLabel: 'Line 6',
        explanation: 'After all three items have been checked, the console displays the final total.',
      ),
    ],
    output: '7',
    demoWhy: 'The loop visits 4, 7, and 2. Only 7 is at least 5, so the final total is 7.',
    workedExamples: const [
      WorkedExample(
        title: 'Choose one result with if and else',
        code: '''const temperature = 31;
let message;
if (temperature >= 30) {
  message = 'hot';
} else {
  message = 'mild';
}
console.log(message);''',
        expectedOutput: 'hot',
        explanation: 'The condition is true because 31 is at least 30. JavaScript runs the first block and skips the else block.',
        lineNotes: [
          CodeLineNote(
            lineLabel: 'Line 1',
            explanation: '`temperature` is bound to the number 31.',
          ),
          CodeLineNote(
            lineLabel: 'Line 2',
            explanation: '`message` is declared now and will receive a value in one branch.',
          ),
          CodeLineNote(
            lineLabel: 'Line 3',
            explanation: 'The comparison `31 >= 30` evaluates to true.',
          ),
          CodeLineNote(
            lineLabel: 'Line 4',
            explanation: 'Because the condition is true, this statement stores hot in message.',
          ),
          CodeLineNote(
            lineLabel: 'Line 5',
            explanation: 'This brace ends the true branch.',
          ),
          CodeLineNote(
            lineLabel: 'Line 6',
            explanation: 'The else branch is the alternate path, used only when the condition is false.',
          ),
          CodeLineNote(
            lineLabel: 'Line 7',
            explanation:
                'This assignment is skipped because the if condition was true.',
          ),
          CodeLineNote(
            lineLabel: 'Line 8',
            explanation: 'This brace ends the alternate branch.',
          ),
          CodeLineNote(
            lineLabel: 'Line 9',
            explanation: 'The selected message is sent to the console.',
          ),
        ],
      ),
      WorkedExample(
        title: 'Count matching items in a list',
        code: '''const values = [-2, 0, 4, 7];
let positiveCount = 0;
for (const value of values) {
  if (value > 0) positiveCount++;
}
console.log(positiveCount);''',
        expectedOutput: '2',
        explanation: '`for...of` visits each value. The if condition increases the count for 4 and 7, but not for -2 or 0.',
        lineNotes: [
          CodeLineNote(
            lineLabel: 'Line 1',
            explanation: '`values` contains four numbers to inspect.',
          ),
          CodeLineNote(
            lineLabel: 'Line 2',
            explanation: 'The count starts at zero before the loop begins.',
          ),
          CodeLineNote(
            lineLabel: 'Line 3',
            explanation: '`for...of` gives `value` each item in order, once per iteration.',
          ),
          CodeLineNote(
            lineLabel: 'Line 4',
            explanation: 'Only a value greater than zero passes this condition and increments the count.',
          ),
          CodeLineNote(
            lineLabel: 'Line 5',
            explanation:
                'The loop ends after every array value has been visited.',
          ),
          CodeLineNote(
            lineLabel: 'Line 6',
            explanation: 'Two values were positive, so the final count is 2.',
          ),
        ],
      ),
    ],
    question: 'Which values are logged, and how many loop iterations occur?',
    predictionCode: '''
for (let i = 0; i < 5; i += 2) {
  console.log(i);
}''',
    options: const [
      '0, 2, 4 — three iterations',
      '0, 2, 4, 5 — four iterations',
      '2, 4 — two iterations',
      'The loop never stops',
    ],
    answer: 0,
    predictionWhy: '`i` takes the values 0, 2, and 4. After the update to 6, the condition `6 < 5` is false.',
    wrong: const {
      1: 'The update adds two, so 5 is never assigned to `i`.',
      2: 'The loop starts with `i = 0`, which satisfies the condition.',
      3: 'The update increases `i`, so it eventually fails the `< 5` condition.',
    },
    experimentInstructions: 'Change the initial value, condition, and update separately. Predict how many times the body runs before you execute it.',
    html: '<p>Use the console to trace each loop iteration.</p>',
    css: 'body { font-family: sans-serif; padding: 16px; }',
    js: '''
for (let step = 1; step <= 3; step++) {
  console.log('step', step);
}''',
    tryItems: const [
      'Change `step <= 3` to `step < 3`.',
      'Remove `step++` only after enabling the sandbox loop guard and knowing how to stop the run.',
    ],
    summary: 'A condition chooses a branch, and a loop repeats while its condition remains true.',
    rule: 'The engine tests loop conditions before each iteration; a `for` update runs after the body.',
    elsewhere: 'Write down the loop variable, condition, and update when debugging off-by-one errors.',
    exercises: const [
      LessonExercise(
        id: 'l1_control_ex1',
        type: AssessmentType.predictOutput,
        conceptTag: 'loop_trace',
        learningObjective: 'Trace a loop with a conditional branch.',
        instructions: 'What is logged?',
        codeSnippet: 'for (let n = 1; n <= 4; n++) {\n  if (n % 2 === 0) console.log(n);\n}',
        options: ['1, 3', '2, 4', '0, 2, 4', '1, 2, 3, 4'],
        correctOptionIndex: 1,
        wrongOptionFeedback: {
          0: 'The condition logs even values, not odd values.',
          2: 'The loop starts at 1 and does not include 0.',
          3: 'The `if` condition filters out odd values.',
        },
        hints: [
          '`%` gives the remainder after division.',
          'A number is even when `n % 2 === 0`.',
        ],
        explanation: 'Only 2 and 4 have a remainder of zero when divided by 2.',
      ),
      LessonExercise(
        id: 'l1_control_ex2',
        type: AssessmentType.codeCompletion,
        conceptTag: 'loop_condition',
        learningObjective:
            'Use a loop and a conditional to count positive values.',
        instructions: 'Complete `countPositive(values)` and return how many values are greater than zero.',
        starterCode: 'function countPositive(values) {\n  let count = 0;\n  // inspect each value\n  return count;\n}',
        behavioralTests: [
          BehavioralTestCase(
            description: 'counts mixed values',
            assertionScript: 'return countPositive([-1, 2, 0, 4]) === 2;',
          ),
          BehavioralTestCase(
            description: 'handles an empty array',
            assertionScript: 'return countPositive([]) === 0;',
          ),
        ],
        hints: [
          'Loop while the index is less than `values.length`.',
          'Increment `count` only when the current value is greater than zero.',
        ],
        referenceSolution: 'function countPositive(values) {\n  let count = 0;\n  for (let i = 0; i < values.length; i++) {\n    if (values[i] > 0) count++;\n  }\n  return count;\n}',
        explanation: 'The loop visits each element once, and the condition increments the count only for positive values.',
      ),
    ],
  ),
  _lesson(
    id: 'l1_functions',
    contentVersion: 2,
    title: 'Functions, Parameters & Return Values',
    subtitle: 'Package behavior and send results back to the caller',
    order: 7,
    minutes: 9,
    analogy: 'A function is like a small machine with an instruction card. Arguments are the ingredients handed in, parameters are the machine’s input names, and `return` is the result sent back to the person who called it.',
    tokenDefinitions: const {
      'rectangleArea': 'Function name: names reusable work that calculates a rectangle area.',
      'width':
          'Parameter: receives the first argument supplied to rectangleArea.',
      'height':
          'Parameter: receives the second argument supplied to rectangleArea.',
      'return': 'Keyword that ends this function call and sends a value back to its caller.',
      'area': 'Variable name: stores the value returned by rectangleArea.',
      'double': 'Variable name: refers to an arrow function that multiplies an input by two.',
      'value': 'Arrow-function parameter: receives the value that double should use.',
    },
    terms: const {
      'Parameter': 'A named input in a function definition.',
      'Argument': 'A value supplied when the function is called.',
      'Return value': 'The value a function sends back with `return`.',
      'Arrow function': 'A compact function expression using the `=>` syntax.',
    },
    intro: 'A function gives a behavior a name so it can be reused with different inputs. Parameters receive arguments. `return` gives the caller a value and ends that function call; logging alone does not return a value.',
    problem: 'Functions reduce duplication, divide a problem into smaller pieces, and make behavior testable with different inputs.',
    why: 'A program becomes easier to reason about when each named function has a clear job, inputs, and result.',
    misunderstandings: const [
      'A function that reaches its end without `return` returns `undefined`.',
      'Calling a function runs its body; referring to its name does not call it.',
      'Arrow functions do not create their own `this`; that topic is covered in Level 2.',
    ],
    modelTitle: 'A function call has an input and an output',
    modelCaption:
        'Arguments enter through parameters; `return` sends a result back.',
    model: 'caller → arguments → function parameters → statements → return value → caller',
    connections: 'Functions can be passed as values to array methods; this leads to callbacks and higher-order functions later.',
    modelSteps: const [
      'Define the function name and the parameter names it needs.',
      'Call the function and pass arguments in matching positions.',
      'The function body uses those parameter values to do its work.',
      'return sends the result back; without return, the call result is undefined.',
    ],
    demo: '''
function rectangleArea(width, height) {
  return width * height;
}
const area = rectangleArea(4, 3);
const double = value => value * 2;
console.log(area, double(area));''',
    notes: const [
      CodeLineNote(
        lineLabel: 'Line 1',
        explanation: '`function` defines a named function with two parameter names, width and height.',
      ),
      CodeLineNote(
        lineLabel: 'Line 2',
        explanation: 'The multiplication expression computes the area, and return sends that number back to the caller.',
      ),
      CodeLineNote(
        lineLabel: 'Line 3',
        explanation: 'This brace marks the end of the function body.',
      ),
      CodeLineNote(
        lineLabel: 'Line 4',
        explanation: 'The call supplies arguments 4 and 3; the returned value is stored in `area`.',
      ),
      CodeLineNote(
        lineLabel: 'Line 5',
        explanation: '`double` refers to an arrow function. Its single parameter is multiplied by two.',
      ),
      CodeLineNote(
        lineLabel: 'Line 6',
        explanation: 'The console receives 12 and the result of calling double with 12, which is 24.',
      ),
    ],
    output: '12 24',
    demoWhy: 'The first function returns 4 × 3. The arrow function doubles that returned value.',
    workedExamples: const [
      WorkedExample(
        title: 'Use a default parameter and return early',
        code: '''function deliveryFee(subtotal, fee = 5) {
  if (subtotal >= 50) return 0;
  return fee;
}
console.log(deliveryFee(30), deliveryFee(80));''',
        expectedOutput: '5 0',
        explanation: 'When the subtotal is below 50, the function returns the default fee of 5. At 50 or more, the early return sends back zero.',
        lineNotes: [
          CodeLineNote(
            lineLabel: 'Line 1',
            explanation: '`subtotal` is required; `fee` defaults to 5 when the caller leaves it out.',
          ),
          CodeLineNote(
            lineLabel: 'Line 2',
            explanation: 'If the condition is true, return 0 ends the function immediately.',
          ),
          CodeLineNote(
            lineLabel: 'Line 3',
            explanation: 'If the early return did not run, this statement returns the fee value.',
          ),
          CodeLineNote(
            lineLabel: 'Line 4',
            explanation: 'This brace closes the function body.',
          ),
          CodeLineNote(
            lineLabel: 'Line 5',
            explanation: 'The first call returns 5; the second takes the early return and produces 0.',
          ),
        ],
      ),
      WorkedExample(
        title: 'Logging is not returning',
        code: '''function showScore(score) {
  console.log('Score:', score);
}
const result = showScore(8);
console.log('Returned:', result);''',
        expectedOutput: 'Score: 8\nReturned: undefined',
        explanation: 'The function writes a message to the console, but it has no return statement. Its call therefore evaluates to undefined.',
        lineNotes: [
          CodeLineNote(
            lineLabel: 'Line 1',
            explanation:
                '`showScore` is defined with one input parameter, `score`.',
          ),
          CodeLineNote(
            lineLabel: 'Line 2',
            explanation: 'This displays text, but console.log does not return the score from showScore.',
          ),
          CodeLineNote(
            lineLabel: 'Line 3',
            explanation: 'The function ends without an explicit return, so JavaScript returns undefined.',
          ),
          CodeLineNote(
            lineLabel: 'Line 4',
            explanation: '`result` receives the function call’s return value, which is undefined.',
          ),
          CodeLineNote(
            lineLabel: 'Line 5',
            explanation: 'This second log makes the missing return visible.',
          ),
        ],
      ),
    ],
    question: 'What is the value of `result`?',
    predictionCode: '''
function addTax(price, rate) {
  price * (1 + rate);
}
const result = addTax(10, 0.1);
console.log(result);''',
    options: const ['11', '10', 'undefined', 'NaN'],
    answer: 2,
    predictionWhy: 'The function computes an expression but does not return it. Reaching the end returns `undefined`.',
    wrong: const {
      0: 'The expression is evaluated but its value is discarded without `return`.',
      1: 'The function does not return the original price either.',
      3: 'The multiplication is valid; the missing return makes the call result `undefined`.',
    },
    experimentInstructions: 'Add a `return`, remove it, and compare the function result with a `console.log` inside the function.',
    html: '<p>Try calling a function with different arguments.</p>',
    css: 'body { font-family: sans-serif; padding: 16px; }',
    js: '''
function greet(name = 'learner') {
  return `Hello, \${name}!`;
}
console.log(greet('Ada'));
console.log(greet());''',
    tryItems: const [
      'Change the default parameter.',
      'Rewrite `greet` as an arrow function and keep an explicit `return` with braces.',
    ],
    summary: 'Functions receive input through parameters and return output explicitly; arrow expression bodies return implicitly.',
    rule: 'A function call evaluates to its returned value, or `undefined` when no return value is provided.',
    elsewhere: 'Keep functions focused and test them with ordinary inputs, boundary values, and empty values.',
    exercises: const [
      LessonExercise(
        id: 'l1_functions_ex1',
        type: AssessmentType.codeCompletion,
        conceptTag: 'function_return',
        learningObjective:
            'Return a computed value instead of only printing it.',
        instructions: 'Write `clamp(value, min, max)` to return the value bounded by `min` and `max`.',
        starterCode:
            'function clamp(value, min, max) {\n  // return a bounded value\n}',
        behavioralTests: [
          BehavioralTestCase(
            description: 'keeps an in-range value',
            assertionScript: 'return clamp(4, 0, 10) === 4;',
          ),
          BehavioralTestCase(
            description: 'raises a low value',
            assertionScript: 'return clamp(-2, 0, 10) === 0;',
          ),
          BehavioralTestCase(
            description: 'lowers a high value',
            assertionScript: 'return clamp(12, 0, 10) === 10;',
          ),
        ],
        hints: [
          'Use `Math.max` to enforce the lower bound.',
          'Then use `Math.min` to enforce the upper bound.',
        ],
        referenceSolution: 'function clamp(value, min, max) {\n  return Math.min(Math.max(value, min), max);\n}',
        explanation: 'The inner `Math.max` raises values below the minimum; the outer `Math.min` lowers values above the maximum.',
      ),
      LessonExercise(
        id: 'l1_functions_ex2',
        type: AssessmentType.conceptExplanation,
        conceptTag: 'return_vs_log',
        learningObjective:
            'Explain the difference between returning and logging a value.',
        instructions: 'In your own words, explain why another function can use a returned value but cannot use text merely printed by `console.log`.',
        referenceSolution: '`return` becomes the result of the function call and is available to the caller. `console.log` sends text to the host console and does not change the function’s return value.',
        selfCheckCriteria: [
          'I said that `return` sends a value to the caller.',
          'I distinguished console output from a function result.',
        ],
        explanation: 'Logging is a side effect for people inspecting output; returning is how a function provides data to its caller.',
      ),
    ],
  ),
  _lesson(
    id: 'l1_arrays_objects_methods',
    contentVersion: 2,
    title: 'Arrays, Objects & Array Methods',
    subtitle: 'Represent related data and transform collections',
    order: 8,
    minutes: 11,
    analogy: 'An array is like a row of labeled boxes, one for each position. Array methods are different tools: `map` changes every item, `filter` keeps matches, `find` picks the first match, `some` and `every` answer questions, and `reduce` combines the row into one result.',
    tokenDefinitions: const {
      'products': 'Variable name: refers to an array of product objects.',
      'name': 'Object property: stores the product name as a string.',
      'price': 'Object property: stores the product price as a number.',
      'map': 'Array method: calls a function for each item and returns a new array of results.',
      'filter': 'Array method: returns a new array containing only items that pass a test.',
      'reduce': 'Array method: combines items into one accumulated value.',
      'find': 'Array method: returns the first item that passes a test, or undefined.',
      'some': 'Array method: returns true if at least one item passes a test.',
      'every': 'Array method: returns true if all items pass a test.',
      'forEach': 'Array method: visits each item for a side effect and returns undefined.',
      'product': 'Callback parameter: receives the current product item during an array method.',
    },
    terms: const {
      'Array': 'An ordered collection indexed from zero.',
      'Object':
          'A collection of named properties that associate keys with values.',
      '`map`': 'Creates a new array by transforming every element.',
      '`reduce`': 'Combines elements into one accumulated result.',
    },
    intro: 'Arrays store ordered values and objects group named properties. Array methods express common tasks: transform with `map`, keep matches with `filter`, find one match with `find`, test with `some` or `every`, visit with `forEach`, and combine with `reduce`.',
    problem: 'Collections let a program represent lists and structured records. Their methods make intent clearer than manually copying loop logic.',
    why: 'Real applications work with sets of users, products, scores, and DOM nodes. Choosing the right method describes what should happen to each item.',
    misunderstandings: const [
      '`map` returns a new array; `forEach` is used for side effects and returns `undefined`.',
      '`filter` can return zero, one, or many elements; `find` returns one element or `undefined`.',
      'Arrays are objects and are assigned by shared reference.',
    ],
    modelTitle: 'A collection method describes the question',
    modelCaption: 'Transform, select, locate, test, visit, or combine.',
    model: 'items → callback applied to each item → new collection or accumulated result',
    connections: 'The callbacks passed to these methods are functions, joining collection processing to the previous lesson.',
    modelSteps: const [
      'Start with an array of items, such as product records.',
      'Choose the question you need to answer: change, keep, find, test, visit, or combine.',
      'Give the method a callback that describes what to do with one item.',
      'Use the method’s result: often a new array, one item, a Boolean, or one accumulated value.',
    ],
    demo: '''
const products = [
  { name: 'Book', price: 8 },
  { name: 'Bag', price: 20 },
];
const names = products.map(product => product.name);
const expensive = products.filter(product => product.price > 10);
const total = products.reduce((sum, product) => sum + product.price, 0);
console.log(names.join(', '), expensive.length, total);''',
    notes: const [
      CodeLineNote(
        lineLabel: 'Line 1',
        explanation: '`products` refers to an array that will contain two product records.',
      ),
      CodeLineNote(
        lineLabel: 'Line 2',
        explanation: 'The first object describes one product using its `name` and `price` properties.',
      ),
      CodeLineNote(
        lineLabel: 'Line 3',
        explanation: 'The second object uses the same property shape but has different values.',
      ),
      CodeLineNote(
        lineLabel: 'Line 4',
        explanation: 'The closing bracket ends the array literal.',
      ),
      CodeLineNote(
        lineLabel: 'Line 5',
        explanation: '`map` keeps one output for each input and returns a new array of names.',
      ),
      CodeLineNote(
        lineLabel: 'Line 6',
        explanation: '`filter` keeps only products whose price is above ten.',
      ),
      CodeLineNote(
        lineLabel: 'Line 7',
        explanation: '`reduce` starts at zero and adds each product price to the accumulator.',
      ),
      CodeLineNote(
        lineLabel: 'Line 8',
        explanation: '`join` turns the names into readable text; the other two values show the match count and total price.',
      ),
    ],
    output: 'Book, Bag 1 28',
    demoWhy: 'The names array has two strings, the filter keeps the Bag, and the reducer adds 8 + 20.',
    workedExamples: const [
      WorkedExample(
        title: 'Ask questions about a collection',
        code: '''const prices = [5, 12, 3];
const firstLarge = prices.find(price => price > 10);
const hasFree = prices.some(price => price === 0);
const allPositive = prices.every(price => price > 0);
console.log(firstLarge, hasFree, allPositive);''',
        expectedOutput: '12 false true',
        explanation: '`find` returns the first matching item, `some` asks whether any item matches, and `every` asks whether all items match.',
        lineNotes: [
          CodeLineNote(
            lineLabel: 'Line 1',
            explanation: '`prices` is an ordered array of three numbers.',
          ),
          CodeLineNote(
            lineLabel: 'Line 2',
            explanation: '`find` checks values from left to right and returns the first one above 10, which is 12.',
          ),
          CodeLineNote(
            lineLabel: 'Line 3',
            explanation: '`some` stops once it knows no price is zero; it returns false.',
          ),
          CodeLineNote(
            lineLabel: 'Line 4',
            explanation:
                'Every price is greater than zero, so `every` returns true.',
          ),
          CodeLineNote(
            lineLabel: 'Line 5',
            explanation: 'The console receives the found number followed by the two Boolean answers.',
          ),
        ],
      ),
      WorkedExample(
        title: 'forEach visits; map builds a result',
        code: '''const names = ['Ada', 'Lin'];
let visits = 0;
names.forEach(name => { visits++; });
const upperNames = names.map(name => name.toUpperCase());
console.log(visits, upperNames.join(', '), names.join(', '));''',
        expectedOutput: '2 ADA, LIN Ada, Lin',
        explanation: '`forEach` runs an action for each item but does not create an output array. `map` creates a new array and leaves the original names unchanged.',
        lineNotes: [
          CodeLineNote(
            lineLabel: 'Line 1',
            explanation: '`names` contains two original strings.',
          ),
          CodeLineNote(
            lineLabel: 'Line 2',
            explanation: '`visits` is a counter that starts at zero.',
          ),
          CodeLineNote(
            lineLabel: 'Line 3',
            explanation: '`forEach` calls the callback twice, increasing the counter once for each name.',
          ),
          CodeLineNote(
            lineLabel: 'Line 4',
            explanation: '`map` makes a separate array where each name is converted to uppercase.',
          ),
          CodeLineNote(
            lineLabel: 'Line 5',
            explanation: 'The log shows two visits, the transformed array, and the unchanged original array.',
          ),
        ],
      ),
    ],
    question: 'What do `some`, `every`, `find`, and `forEach` produce here?',
    predictionCode: '''
const values = [2, 4, 5];
console.log(values.some(n => n % 2 === 1));
console.log(values.every(n => n > 0));
console.log(values.find(n => n > 3));''',
    options: const [
      'false, true, 2',
      'true, true, 4',
      'true, false, 5',
      'true, true, 5',
    ],
    answer: 1,
    predictionWhy: '`some` finds an odd value, `every` confirms all are positive, and `find` returns the first value greater than 3.',
    wrong: const {
      0: 'There is an odd value (5), so `some` returns true.',
      2: 'All values are positive, and `find` returns the first matching value, 4.',
      3: '`find` returns the first matching value, which is 4.',
    },
    experimentInstructions: 'Try each collection method with a short array. Log the original array too, so you can see whether the method mutates it.',
    html: '<p>Collection methods return values that you can inspect in the console.</p>',
    css: 'body { font-family: sans-serif; padding: 16px; }',
    js: '''
const scores = [50, 80, 95];
console.log('curved:', scores.map(score => score + 5));
console.log('passing:', scores.filter(score => score >= 60));
console.log('average total:', scores.reduce((sum, score) => sum + score, 0));''',
    tryItems: const [
      'Replace `map` with `forEach` and inspect its return value.',
      'Use `some` to check whether any score is below 50, then `every` to check whether all are at least 50.',
    ],
    summary: 'Choose array methods by the result you need: transform, filter, find, test, visit, or accumulate.',
    rule: '`map`, `filter`, and `reduce` return new results; `forEach` invokes a callback for side effects.',
    elsewhere: 'Prefer a method whose name communicates the operation, and avoid mutating shared arrays unintentionally.',
    exercises: const [
      LessonExercise(
        id: 'l1_arrays_ex1',
        type: AssessmentType.multipleChoice,
        conceptTag: 'array_methods',
        learningObjective:
            'Select an array method that creates a transformed array.',
        instructions: 'Which method returns a new array containing one transformed result for each input element?',
        options: ['forEach', 'map', 'some', 'find'],
        correctOptionIndex: 1,
        wrongOptionFeedback: {
          0: '`forEach` visits items but returns `undefined`.',
          2: '`some` returns one Boolean.',
          3: '`find` returns one matching item or `undefined`.',
        },
        hints: [
          'The output should have one item for every input item.',
          'The callback’s return value becomes each output element.',
        ],
        explanation: '`map` creates a new array by applying the callback to each element.',
      ),
      LessonExercise(
        id: 'l1_arrays_ex2',
        type: AssessmentType.codeCompletion,
        conceptTag: 'array_reduce',
        learningObjective: 'Combine object values with `filter` and `reduce`.',
        instructions: 'Write `totalInStock(items)` to sum the `price` of items whose `inStock` property is true.',
        starterCode:
            'function totalInStock(items) {\n  // return the total price\n}',
        behavioralTests: [
          BehavioralTestCase(
            description: 'sums available items',
            assertionScript: 'return totalInStock([{price: 4, inStock: true}, {price: 9, inStock: false}, {price: 3, inStock: true}]) === 7;',
          ),
          BehavioralTestCase(
            description: 'returns zero for an empty list',
            assertionScript: 'return totalInStock([]) === 0;',
          ),
        ],
        hints: [
          'Filter to the items in stock first.',
          'Reduce the filtered items, starting the accumulator at zero.',
        ],
        referenceSolution: 'function totalInStock(items) {\n  return items.filter(item => item.inStock).reduce((sum, item) => sum + item.price, 0);\n}',
        explanation: '`filter` selects the available objects, then `reduce` adds their prices.',
      ),
    ],
  ),
  _lesson(
    id: 'l1_destructuring_templates_errors',
    contentVersion: 2,
    title: 'Destructuring, Spread, Templates & Errors',
    subtitle: 'Work with structured values and recover from expected failures',
    order: 9,
    minutes: 11,
    analogy: 'Destructuring is like unpacking named items from a bag. Spread lays the bag’s top-level contents into a new bag; rest collects what is left. A template literal is a fill-in card, and try/catch is a safety net around an operation that may fail.',
    tokenDefinitions: const {
      'user': 'Binding name: refers to the original user object.',
      'name': 'Binding: receives the name property from the object.',
      'details': 'Rest binding: receives the object properties not already picked out.',
      '...': 'Spread or rest syntax: its role depends on whether it expands or gathers values.',
      'updated':
          'Binding: refers to a new shallow copy with an added property.',
      '`\${name}`':
          'Template interpolation: inserts the current value into a string.',
      'try': 'Block: contains code that may throw an exception.',
      'catch': 'Block: handles an exception thrown by the matching try block.',
      'error': 'Catch parameter: receives the thrown error value.',
      'finally':
          'Block: runs after try/catch whether parsing succeeds or fails.',
      'JSON.parse': 'Method: converts valid JSON text into a JavaScript value, or throws for invalid text.',
    },
    terms: const {
      'Destructuring': 'A concise way to read values from arrays or properties from objects into bindings.',
      'Spread': '`...` expands iterable elements or object properties into a new array or object.',
      'Rest': '`...` gathers remaining values into an array or object.',
      'Exception': 'A value thrown when an operation cannot continue normally.',
    },
    intro: 'Destructuring extracts values from arrays and objects. Spread copies elements or properties into a new container; rest gathers the remaining values. Template literals interpolate expressions into strings. `try`/`catch` handles an exception that the program can explain or recover from.',
    problem: 'These syntax tools reduce repetitive property access and make data transformations easier to read. Error handling keeps expected bad input from crashing an entire flow.',
    why: 'Applications combine data from many sources. Destructuring, spread, and templates make transformations concise, while `try`/`catch` handles operations that may fail.',
    misunderstandings: const [
      'Object spread is shallow; nested objects can still be shared.',
      'Rest gathers remaining items and must appear in a valid final position.',
      '`finally` runs whether the `try` succeeds or `catch` handles an error.',
    ],
    modelTitle: 'Read, copy, format, and recover',
    modelCaption: 'Each syntax feature has a specific job.',
    model: 'object/array → destructure values → spread into a new container → format output → catch expected errors',
    connections: 'This combines bindings, objects, functions, and exceptions from earlier lessons.',
    modelSteps: const [
      'Read selected array positions or object properties into named bindings.',
      'Use rest to gather leftovers, or spread to copy top-level values into another container.',
      'Insert values into readable strings with a template literal.',
      'Put a risky operation in try, handle a known failure in catch, and use finally for cleanup.',
    ],
    demo: '''
const user = { name: 'Ada', role: 'learner' };
const { name, ...details } = user;
const updated = { ...details, active: true };
console.log(`Welcome, \${name}!`);
try {
  JSON.parse('{bad json}');
} catch (error) {
  console.log('Could not read the data');
} finally {
  console.log('Finished');
}''',
    notes: const [
      CodeLineNote(
        lineLabel: 'Line 1',
        explanation: '`user` refers to one object with two named properties.',
      ),
      CodeLineNote(
        lineLabel: 'Line 2',
        explanation: 'Object destructuring binds `name`; rest gathers the remaining `role` property in `details`.',
      ),
      CodeLineNote(
        lineLabel: 'Line 3',
        explanation: 'Object spread copies top-level properties from `details`; `active: true` is then added.',
      ),
      CodeLineNote(
        lineLabel: 'Line 4',
        explanation: 'Backticks create a template literal, and `\${name}` inserts the binding value.',
      ),
      CodeLineNote(
        lineLabel: 'Line 5',
        explanation: '`try` begins the block whose operation could fail.',
      ),
      CodeLineNote(
        lineLabel: 'Line 6',
        explanation: '`JSON.parse` throws because this text is not valid JSON.',
      ),
      CodeLineNote(
        lineLabel: 'Line 7',
        explanation: 'This log would run only if parsing had succeeded.',
      ),
      CodeLineNote(
        lineLabel: 'Line 8',
        explanation:
            '`catch` receives the thrown error in the local binding `error`.',
      ),
      CodeLineNote(
        lineLabel: 'Line 9',
        explanation: 'The handler displays a clear fallback message for this expected failure.',
      ),
      CodeLineNote(
        lineLabel: 'Line 10',
        explanation: '`finally` starts a block that runs after either success or failure.',
      ),
      CodeLineNote(
        lineLabel: 'Line 11',
        explanation: 'This completion message runs even though parsing failed.',
      ),
      CodeLineNote(
        lineLabel: 'Line 12',
        explanation: 'The closing brace ends the finally block.',
      ),
      CodeLineNote(
        lineLabel: 'Line 13',
        explanation: 'The closing brace ends the try/catch/finally statement.',
      ),
    ],
    output: 'Welcome, Ada!\nCould not read the data\nFinished',
    demoWhy: 'The invalid JSON string throws a `SyntaxError`. The catch block handles it, and the finally block runs after handling.',
    workedExamples: const [
      WorkedExample(
        title: 'Copy an array and keep the original',
        code: '''const [first, ...rest] = ['red', 'green', 'blue'];
const palette = [first, ...rest, 'gold'];
console.log(first, rest.join(', '));
console.log(palette.join(', '));''',
        expectedOutput: 'red green, blue\nred, green, blue, gold',
        explanation: 'Array destructuring reads the first item and gathers the remaining items. Spreading those items into a new array leaves the source array unchanged.',
        lineNotes: [
          CodeLineNote(
            lineLabel: 'Line 1',
            explanation: '`first` receives the first string; `rest` gathers the two remaining strings.',
          ),
          CodeLineNote(
            lineLabel: 'Line 2',
            explanation: 'The new array includes the first value, all values from `rest`, and one extra color.',
          ),
          CodeLineNote(
            lineLabel: 'Line 3',
            explanation:
                'Joining `rest` makes its two gathered values easy to read.',
          ),
          CodeLineNote(
            lineLabel: 'Line 4',
            explanation:
                'The second log shows all four values in the new array.',
          ),
        ],
      ),
      WorkedExample(
        title: 'Choose a default and handle a bad value',
        code: '''function labelFor(record) {
  const { name = 'Guest' } = record;
  return `Hello, \${name}`;
}
try {
  console.log(labelFor({}));
  JSON.parse('oops');
} catch (error) {
  console.log('Input could not be read');
}''',
        expectedOutput: 'Hello, Guest\nInput could not be read',
        explanation: 'A destructuring default is used only when the property is missing or undefined. A later parsing error transfers control to catch.',
        lineNotes: [
          CodeLineNote(
            lineLabel: 'Line 1',
            explanation: '`labelFor` accepts one record object.',
          ),
          CodeLineNote(
            lineLabel: 'Line 2',
            explanation: '`name` uses the fallback string because the empty object has no name property.',
          ),
          CodeLineNote(
            lineLabel: 'Line 3',
            explanation:
                'A template literal returns a greeting using the chosen name.',
          ),
          CodeLineNote(
            lineLabel: 'Line 4',
            explanation: 'The closing brace ends the function.',
          ),
          CodeLineNote(
            lineLabel: 'Line 5',
            explanation:
                '`try` begins the block containing the operations to attempt.',
          ),
          CodeLineNote(
            lineLabel: 'Line 6',
            explanation: 'Calling the function logs `Hello, Guest`.',
          ),
          CodeLineNote(
            lineLabel: 'Line 7',
            explanation:
                'Parsing this text throws because it is not valid JSON.',
          ),
          CodeLineNote(
            lineLabel: 'Line 8',
            explanation: '`catch` begins the recovery block and binds the thrown value to `error`.',
          ),
          CodeLineNote(
            lineLabel: 'Line 9',
            explanation: 'The recovery message is logged instead of letting the exception escape.',
          ),
          CodeLineNote(
            lineLabel: 'Line 10',
            explanation: 'This brace closes the catch block.',
          ),
          CodeLineNote(
            lineLabel: 'Line 11',
            explanation: 'This brace closes the try/catch statement.',
          ),
        ],
      ),
    ],
    question: 'Which values are logged after destructuring and spreading?',
    predictionCode: '''
const point = { x: 2, y: 5 };
const { x, ...rest } = point;
const moved = { ...rest, x: x + 1 };
console.log(moved.x, moved.y);''',
    options: const ['2 5', '3 undefined', '3 5', 'undefined 5'],
    answer: 2,
    predictionWhy: '`x` is extracted as 2, `rest` contains `y: 5`, and the new `x` property is set to 3.',
    wrong: const {
      0: 'The new object sets `x` to `x + 1`, which is 3.',
      1: '`rest` keeps the `y` property from the original object.',
      3: 'The `x` property is explicitly added after spreading `rest`.',
    },
    experimentInstructions: 'Change which property is extracted, add a default value, and try parsing valid and invalid JSON.',
    html: '<p>Check the console for the formatted greeting and handled parsing error.</p>',
    css: 'body { font-family: sans-serif; padding: 16px; }',
    js: '''
const scores = [8, 9];
const [first, ...remaining] = scores;
const allScores = [first, ...remaining, 10];
console.log(`Scores: \${allScores.join(', ')}`);
try {
  console.log(JSON.parse('{"ok":true}'));
} catch (error) {
  console.error(error.message);
}''',
    tryItems: const [
      'Change the array and object spread examples, then compare the original values.',
      'Remove the catch block and see why an uncaught error is harder to handle.',
    ],
    summary: 'Use destructuring to read data, spread to create shallow copies, templates to format strings, and catch to handle expected exceptions.',
    rule: 'Spread copies only the current container level; `catch` receives a thrown value and `finally` runs after either path.',
    elsewhere: 'Validate data at application boundaries, avoid mutating shared nested objects, and show useful messages for recoverable failures.',
    exercises: const [
      LessonExercise(
        id: 'l1_syntax_tools_ex1',
        type: AssessmentType.findTheError,
        conceptTag: 'spread_and_mutation',
        learningObjective: 'Recognize a shallow-copy behavior.',
        instructions: 'Why does changing `copy.profile.name` also change `user.profile.name`?',
        codeSnippet: 'const copy = { ...user };\ncopy.profile.name = "Sam";',
        options: [
          'Object spread deeply clones every nested object.',
          'Both objects still reference the same nested `profile` object.',
          'The `name` property is global.',
          'The spread syntax is invalid.',
        ],
        correctOptionIndex: 1,
        wrongOptionFeedback: {
          0: 'Object spread copies only the top-level properties.',
          2: 'The property belongs to a nested object, not a global binding.',
          3: 'The syntax is valid for a shallow copy.',
        },
        hints: [
          'Draw the outer objects and the nested `profile` object separately.',
          'Spread copies the `profile` reference into `copy`.',
        ],
        explanation: 'The two top-level objects differ, but both `profile` properties point to the same nested object.',
      ),
      LessonExercise(
        id: 'l1_syntax_tools_ex2',
        type: AssessmentType.codeCompletion,
        conceptTag: 'exception_handling',
        learningObjective: 'Handle invalid JSON and return a safe fallback.',
        instructions: 'Write `readJson(text)` to parse JSON and return null if parsing throws.',
        starterCode: 'function readJson(text) {\n  // parse safely\n}',
        behavioralTests: [
          BehavioralTestCase(
            description: 'parses valid JSON',
            assertionScript: 'return readJson("{\\"ok\\":true}").ok === true;',
          ),
          BehavioralTestCase(
            description: 'returns null for invalid JSON',
            assertionScript: 'return readJson("not json") === null;',
          ),
        ],
        hints: [
          'Put `JSON.parse(text)` inside a `try` block.',
          'Return `null` from the `catch` block.',
        ],
        referenceSolution: 'function readJson(text) {\n  try {\n    return JSON.parse(text);\n  } catch (error) {\n    return null;\n  }\n}',
        explanation: 'A try/catch converts a parsing exception into the documented fallback value.',
      ),
    ],
  ),
];

/// Level 1, Module 3: operators, decisions, repetition, and functions.
final CurriculumModule level1Module3 = CurriculumModule(
  id: 'l1_m3_logic_problem_solving',
  level: CurriculumLevel.level1Foundations,
  title: 'Module 3: Logic, Decisions & Functions',
  description: 'Use operators to form values, choose a path with conditions, repeat work with loops, and package behavior in functions.',
  lessons: _level1AdditionalLessons.take(3).toList(),
);

Lesson _lesson({
  required String id,
  int contentVersion = 1,
  required String title,
  required String subtitle,
  required int order,
  required int minutes,
  required Map<String, String> terms,
  required String intro,
  required String problem,
  required String why,
  required List<String> misunderstandings,
  required String modelTitle,
  required String modelCaption,
  required String model,
  required String connections,
  required String demo,
  required List<CodeLineNote> notes,
  required String output,
  required String demoWhy,
  required String question,
  required String predictionCode,
  required List<String> options,
  required int answer,
  required String predictionWhy,
  required Map<int, String> wrong,
  required String experimentInstructions,
  required String html,
  required String css,
  required String js,
  required List<String> tryItems,
  required String summary,
  required String rule,
  required String elsewhere,
  required List<LessonExercise> exercises,
  String? analogy,
  Map<String, String> tokenDefinitions = const {},
  List<String> modelSteps = const [],
  List<WorkedExample> workedExamples = const [],
}) {
  final (moduleId, moduleTitle) = switch (order) {
    5 || 6 || 7 => (
      'l1_m3_logic_problem_solving',
      'Module 3: Logic, Decisions & Functions',
    ),
    8 => ('l1_m4_collections', 'Module 4: Arrays & Objects'),
    _ => (
      'l1_m5_data_syntax_errors',
      'Module 5: Data Patterns & Error Handling',
    ),
  };
  return Lesson(
    id: id,
    contentVersion: contentVersion,
    level: CurriculumLevel.level1Foundations,
    moduleId: moduleId,
    moduleTitle: moduleTitle,
    orderIndex: order,
    title: title,
    subtitle: subtitle,
    estimatedMinutes: minutes,
    analogy: analogy,
    tokenDefinitions: tokenDefinitions,
    keyTerms: terms,
    introduction: intro,
    problemSolved: problem,
    whyJsNeedsIt: why,
    commonMisunderstandings: misunderstandings,
    mentalModel: MentalModelDiagram(
      title: modelTitle,
      caption: modelCaption,
      asciiOrSteps: model,
      connections: connections,
      steps: modelSteps,
    ),
    demoCode: demo,
    demoLineNotes: notes,
    demoExpectedOutput: output,
    demoWhyItOccurs: demoWhy,
    workedExamples: workedExamples,
    prediction: PredictionPrompt(
      question: question,
      code: predictionCode,
      options: options,
      correctIndex: answer,
      whyItOccurs: predictionWhy,
      wrongOptionFeedback: wrong,
    ),
    experiment: ExperimentPrompt(
      instructions: experimentInstructions,
      starterHtml: html,
      starterCss: css,
      starterJs: js,
      thingsToTry: tryItems,
    ),
    explanationSummary: summary,
    underlyingRule: rule,
    howToApplyElsewhere: elsewhere,
    exercises: exercises,
  );
}

final CurriculumModule level1Module4 = CurriculumModule(
  id: 'l1_m4_collections',
  level: CurriculumLevel.level1Foundations,
  title: 'Module 4: Arrays & Objects',
  description: 'Model related values and use collection methods to answer questions about data.',
  lessons: [_level1AdditionalLessons[3]],
);

final CurriculumModule level1Module5 = CurriculumModule(
  id: 'l1_m5_data_syntax_errors',
  level: CurriculumLevel.level1Foundations,
  title: 'Module 5: Data Patterns & Error Handling',
  description: 'Destructure, copy, format, and handle expected failures.',
  lessons: [_level1AdditionalLessons[4]],
);
