import '../domain/program_models.dart';

/// Shared look for the interactive programs: the app's raspberry palette.
const programPageCss = '''body {
  font-family: system-ui, sans-serif;
  margin: 0;
  padding: 16px;
  background: #fdf2f6;
  color: #1f1f1f;
}
.card {
  background: #ffffff;
  border: 2px solid #ad1457;
  border-radius: 16px;
  padding: 16px 18px;
  max-width: 480px;
  margin: 0 auto;
}
h1 { font-size: 1.4rem; margin: 0 0 12px; color: #880e4f; }
button {
  background: #ad1457;
  color: #ffffff;
  border: 0;
  border-radius: 999px;
  padding: 10px 18px;
  font-size: 1rem;
}
button:disabled { opacity: 0.45; }
button.secondary { background: transparent; color: #ad1457; border: 2px solid #ad1457; }
input, textarea {
  font: inherit;
  padding: 8px 10px;
  border: 1px solid #c9a3b5;
  border-radius: 10px;
  box-sizing: border-box;
}
label { display: block; margin: 10px 0; }
.muted { color: #6b5a62; }
.row { display: flex; gap: 8px; flex-wrap: wrap; }
''';

const programCategories = [
  'Basics',
  'Numbers & math',
  'Strings',
  'Arrays & data',
  'Algorithms',
  'Interactive pages',
];

ProgramExample? programById(String id) {
  for (final program in programLibrary) {
    if (program.id == id) return program;
  }
  return null;
}

const programLibrary = <ProgramExample>[
  // ------------------------------------------------------------------ Basics
  ProgramExample(
    id: 'hello_world',
    title: 'Hello, World!',
    category: 'Basics',
    level: ProgramLevel.beginner,
    summary:
        'The traditional first program: print text, store values in '
        'variables and build sentences from them.',
    concepts: ['console.log', 'const and let', 'template literals'],
    js: r'''// Your first program: print text and use variables.
const name = 'Student';
const language = 'JavaScript';
let lessons = 3;

console.log('Hello, World!');
console.log(`Hi ${name}, welcome to ${language}.`);

lessons = lessons + 1; // a let variable can change
console.log(`You have finished ${lessons} lessons.`);
''',
    steps: [
      'console.log prints a line in the Console tab. It is the main way to '
          'see what a program is doing.',
      'const creates a variable that is never reassigned; let creates one '
          'that can change, like lessons.',
      r'Backtick strings (template literals) insert values with ${...}, so '
          'you do not need to join pieces with +.',
    ],
    expectedOutput: '''Hello, World!
Hi Student, welcome to JavaScript.
You have finished 4 lessons.''',
  ),
  ProgramExample(
    id: 'calculator',
    title: 'Simple calculator',
    category: 'Basics',
    level: ProgramLevel.beginner,
    summary:
        'Four small functions and a switch statement that picks one based on '
        'the operator, with a guard against dividing by zero.',
    concepts: ['functions', 'switch', 'return values'],
    js: r'''// A tiny calculator built from small functions.
function add(a, b) { return a + b; }
function subtract(a, b) { return a - b; }
function multiply(a, b) { return a * b; }
function divide(a, b) {
  if (b === 0) return 'cannot divide by zero';
  return a / b;
}

function calculate(a, operator, b) {
  switch (operator) {
    case '+': return add(a, b);
    case '-': return subtract(a, b);
    case '*': return multiply(a, b);
    case '/': return divide(a, b);
    default: return `unknown operator "${operator}"`;
  }
}

console.log('12 + 5 =', calculate(12, '+', 5));
console.log('12 - 5 =', calculate(12, '-', 5));
console.log('12 * 5 =', calculate(12, '*', 5));
console.log('12 / 5 =', calculate(12, '/', 5));
console.log('12 / 0 =', calculate(12, '/', 0));
console.log('12 % 5 =', calculate(12, '%', 5));
''',
    steps: [
      'Each operation is its own function with a clear name, so calculate '
          'stays short and easy to read.',
      'switch compares operator with each case. return leaves the function, '
          'so no break is needed.',
      'divide checks for zero first. In JavaScript 12 / 0 would be Infinity, '
          'which is rarely what a user expects.',
      'console.log with several arguments prints them separated by spaces.',
    ],
    expectedOutput: '''12 + 5 = 17
12 - 5 = 7
12 * 5 = 60
12 / 5 = 2.4
12 / 0 = cannot divide by zero
12 % 5 = unknown operator "%"''',
  ),
  ProgramExample(
    id: 'temperature',
    title: 'Temperature converter',
    category: 'Basics',
    level: ProgramLevel.beginner,
    summary:
        'Convert Celsius to Fahrenheit and back, and print a neat table with '
        'a for loop.',
    concepts: ['arrow functions', 'for loop', 'toFixed', 'padStart'],
    js: r'''// Convert between Celsius and Fahrenheit and print a table.
const toFahrenheit = (celsius) => celsius * 9 / 5 + 32;
const toCelsius = (fahrenheit) => (fahrenheit - 32) * 5 / 9;

console.log('Celsius | Fahrenheit');
for (let c = -10; c <= 40; c += 10) {
  const f = toFahrenheit(c);
  console.log(`${String(c).padStart(7)} | ${f.toFixed(1)}`);
}
console.log(`98.6 °F is ${toCelsius(98.6).toFixed(1)} °C`);
''',
    steps: [
      'Each formula is a one-line arrow function that returns its result.',
      'The loop starts at -10 and adds 10 each time until it passes 40.',
      'padStart(7) adds spaces on the left so the numbers line up in a '
          'column; toFixed(1) always shows one decimal place.',
    ],
    expectedOutput: '''Celsius | Fahrenheit
    -10 | 14.0
      0 | 32.0
     10 | 50.0
     20 | 68.0
     30 | 86.0
     40 | 104.0
98.6 °F is 37.0 °C''',
  ),
  ProgramExample(
    id: 'even_odd',
    title: 'Even or odd',
    category: 'Basics',
    level: ProgramLevel.beginner,
    summary: 'Sort a list of numbers into even and odd using the remainder.',
    concepts: ['% remainder', 'if / else', 'arrays', 'for...of'],
    js: r'''// Use the remainder operator % to sort numbers into even and odd.
const numbers = [4, 7, 10, 13, 22, 35];
const even = [];
const odd = [];

for (const n of numbers) {
  if (n % 2 === 0) {
    even.push(n);
  } else {
    odd.push(n);
  }
}

console.log('Even:', even.join(', '));
console.log('Odd:', odd.join(', '));
console.log(`${even.length} even and ${odd.length} odd numbers`);
''',
    steps: [
      'n % 2 is the remainder after dividing by 2: 0 for even numbers, 1 for '
          'odd ones.',
      'for...of visits every value of the array in order.',
      'push adds a value to the end of an array, and join turns an array into '
          'one string with a separator.',
    ],
    expectedOutput: '''Even: 4, 10, 22
Odd: 7, 13, 35
3 even and 3 odd numbers''',
  ),
  ProgramExample(
    id: 'grades',
    title: 'Grade calculator',
    category: 'Basics',
    level: ProgramLevel.beginner,
    summary:
        'Turn exam scores into letter grades, rejecting scores that are out '
        'of range.',
    concepts: ['if / else if', 'objects', 'Object.entries', 'destructuring'],
    js: r'''// Turn scores into letter grades with if statements.
function grade(score) {
  if (score < 0 || score > 100) return 'invalid score';
  if (score >= 90) return 'A';
  if (score >= 80) return 'B';
  if (score >= 70) return 'C';
  if (score >= 60) return 'D';
  return 'F';
}

const scores = { Amina: 93, Brian: 78, Chloe: 85, David: 52, Eve: 101 };
for (const [student, score] of Object.entries(scores)) {
  console.log(`${student}: ${score} -> ${grade(score)}`);
}
''',
    steps: [
      'The invalid case is checked first, so the rest of the function can '
          'assume a score from 0 to 100.',
      'The checks go from the highest grade down; the first one that '
          'matches returns, so later checks never run.',
      'Object.entries turns the object into [name, score] pairs, and '
          'destructuring names both parts in the loop.',
    ],
    expectedOutput: '''Amina: 93 -> A
Brian: 78 -> C
Chloe: 85 -> B
David: 52 -> F
Eve: 101 -> invalid score''',
  ),
  // ---------------------------------------------------------- Numbers & math
  ProgramExample(
    id: 'multiplication_table',
    title: 'Multiplication table',
    category: 'Numbers & math',
    level: ProgramLevel.beginner,
    summary: 'Print the times table of any number from 1 to 10.',
    concepts: ['for loop', 'template literals', 'padStart'],
    js: r'''// Print the multiplication table of any number.
const number = 7;

for (let i = 1; i <= 10; i++) {
  console.log(`${number} x ${String(i).padStart(2)} = ${number * i}`);
}
''',
    steps: [
      'Change number on the first line and run again to get another table.',
      'The loop counts i from 1 to 10 and prints one line each time.',
      'padStart(2) pads single digits with a space so the = signs line up.',
    ],
    expectedOutput: '''7 x  1 = 7
7 x  2 = 14
7 x  3 = 21
7 x  4 = 28
7 x  5 = 35
7 x  6 = 42
7 x  7 = 49
7 x  8 = 56
7 x  9 = 63
7 x 10 = 70''',
  ),
  ProgramExample(
    id: 'factorial',
    title: 'Factorial (loop, recursion, BigInt)',
    category: 'Numbers & math',
    level: ProgramLevel.intermediate,
    summary:
        'Compute n! with a loop and with recursion, then see why large '
        'results need BigInt.',
    concepts: ['loops', 'recursion', 'BigInt', 'number precision'],
    js: r'''// n! = n × (n - 1) × ... × 1, written three ways.
function factorialLoop(n) {
  let result = 1;
  for (let i = 2; i <= n; i++) result *= i;
  return result;
}

function factorialRecursive(n) {
  return n <= 1 ? 1 : n * factorialRecursive(n - 1);
}

// Numbers lose precision above 2^53; BigInt (the n suffix) does not.
function factorialBig(n) {
  let result = 1n;
  for (let i = 2n; i <= BigInt(n); i++) result *= i;
  return result;
}

console.log('5! =', factorialLoop(5));
console.log('10! =', factorialRecursive(10));
console.log('25! as a number =', factorialLoop(25));
console.log('25! as a BigInt =', factorialBig(25).toString());
''',
    steps: [
      'The loop version multiplies a running result by every number up to n.',
      'The recursive version calls itself with n - 1 until it reaches the '
          'base case n <= 1. Every call waits on the call stack for the next.',
      'Normal numbers are 64-bit floats, so 25! is only approximate '
          '(1.55e+25). BigInt values end in n and keep every digit.',
    ],
    expectedOutput: '''5! = 120
10! = 3628800
25! as a number = 1.5511210043330986e+25
25! as a BigInt = 15511210043330985984000000''',
  ),
  ProgramExample(
    id: 'fibonacci',
    title: 'Fibonacci sequence',
    category: 'Numbers & math',
    level: ProgramLevel.beginner,
    summary:
        'Generate the Fibonacci sequence and watch the ratio of neighbours '
        'approach the golden ratio.',
    concepts: ['while loop', 'arrays', 'slice', 'destructuring'],
    js: r'''// Each Fibonacci number is the sum of the two before it.
function fibonacci(count) {
  const sequence = [0, 1];
  while (sequence.length < count) {
    const [a, b] = sequence.slice(-2);
    sequence.push(a + b);
  }
  return sequence.slice(0, count);
}

console.log(fibonacci(15).join(', '));

// The ratio of neighbours approaches the golden ratio (about 1.618).
const fib = fibonacci(30);
console.log('Ratio:', (fib[29] / fib[28]).toFixed(6));
''',
    steps: [
      'The sequence starts with 0 and 1.',
      'slice(-2) takes the last two numbers; destructuring names them a and '
          'b, and their sum is pushed onto the end.',
      'slice(0, count) also handles asking for fewer than two numbers.',
    ],
    expectedOutput: '''0, 1, 1, 2, 3, 5, 8, 13, 21, 34, 55, 89, 144, 233, 377
Ratio: 1.618034''',
  ),
  ProgramExample(
    id: 'primes',
    title: 'Prime numbers',
    category: 'Numbers & math',
    level: ProgramLevel.beginner,
    summary:
        'Test whether a number is prime and list every prime up to 50, '
        'checking divisors only up to the square root.',
    concepts: ['functions', 'early return', 'loops', 'booleans'],
    js: r'''// A number is prime if no number from 2 up to its square root divides it.
function isPrime(n) {
  if (n < 2) return false;
  for (let d = 2; d * d <= n; d++) {
    if (n % d === 0) return false;
  }
  return true;
}

const primes = [];
for (let n = 1; n <= 50; n++) {
  if (isPrime(n)) primes.push(n);
}

console.log('Primes up to 50:', primes.join(' '));
console.log('Is 97 prime?', isPrime(97));
console.log('Is 91 prime?', isPrime(91), '(7 x 13)');
''',
    steps: [
      '0 and 1 are not prime, so the function returns false straight away.',
      'If n had a divisor larger than its square root, it would also have a '
          'smaller one, so checking d * d <= n is enough and much faster.',
      'The function returns as soon as it finds a divisor.',
    ],
    expectedOutput: '''Primes up to 50: 2 3 5 7 11 13 17 19 23 29 31 37 41 43 47
Is 97 prime? true
Is 91 prime? false (7 x 13)''',
  ),
  ProgramExample(
    id: 'gcd_lcm',
    title: 'GCD, LCM and fractions',
    category: 'Numbers & math',
    level: ProgramLevel.intermediate,
    summary:
        'Euclid\'s 2,300-year-old algorithm for the greatest common divisor, '
        'used to simplify a fraction.',
    concepts: ['while loop', 'destructuring swap', 'arrow functions'],
    js: r'''// Euclid's algorithm: gcd(a, b) = gcd(b, a % b) until b is 0.
function gcd(a, b) {
  while (b !== 0) {
    [a, b] = [b, a % b];
  }
  return a;
}
const lcm = (a, b) => (a * b) / gcd(a, b);

console.log('gcd(48, 18) =', gcd(48, 18));
console.log('lcm(4, 6) =', lcm(4, 6));

// Simplify a fraction by dividing top and bottom by their gcd.
const [top, bottom] = [42, 56];
const d = gcd(top, bottom);
console.log(`${top}/${bottom} = ${top / d}/${bottom / d}`);
''',
    steps: [
      'Each step replaces (a, b) with (b, a % b); the numbers shrink quickly '
          'and the last non-zero value is the gcd.',
      '[a, b] = [b, a % b] swaps both values at once without a temporary '
          'variable.',
      'The least common multiple follows from the gcd: a × b ÷ gcd(a, b).',
    ],
    expectedOutput: '''gcd(48, 18) = 6
lcm(4, 6) = 12
42/56 = 3/4''',
  ),
  ProgramExample(
    id: 'armstrong',
    title: 'Armstrong numbers',
    category: 'Numbers & math',
    level: ProgramLevel.intermediate,
    summary:
        'Find numbers equal to the sum of their own digits raised to the '
        'number of digits, like 153 = 1³ + 5³ + 3³.',
    concepts: ['String()', 'split', 'map(Number)', 'reduce', '** power'],
    js: r'''// An Armstrong number equals the sum of its digits, each raised to the
// number of digits: 153 = 1³ + 5³ + 3³.
function isArmstrong(n) {
  const digits = String(n).split('').map(Number);
  const power = digits.length;
  const sum = digits.reduce((total, d) => total + d ** power, 0);
  return sum === n;
}

const found = [];
for (let n = 100; n <= 999; n++) {
  if (isArmstrong(n)) found.push(n);
}
console.log('Armstrong numbers from 100 to 999:', found.join(', '));
''',
    steps: [
      'Turning the number into a string makes its digits easy to split.',
      'map(Number) converts each digit character back into a number.',
      'reduce adds up each digit raised (**) to the number of digits.',
    ],
    expectedOutput: 'Armstrong numbers from 100 to 999: 153, 370, 371, 407',
  ),
  // ----------------------------------------------------------------- Strings
  ProgramExample(
    id: 'reverse_string',
    title: 'Reverse a string',
    category: 'Strings',
    level: ProgramLevel.beginner,
    summary:
        'Three ways to reverse text, and why spreading a string is safest '
        'for emoji.',
    concepts: ['split / reverse / join', 'loops', 'spread'],
    js: r'''// Three ways to reverse a string.
const word = 'JavaScript';

// 1. Split into characters, reverse the array, join again.
console.log(word.split('').reverse().join(''));

// 2. A loop that builds the result from the end.
let reversed = '';
for (let i = word.length - 1; i >= 0; i--) {
  reversed += word[i];
}
console.log(reversed);

// 3. Spread keeps emoji (which use two code units) intact.
console.log([...'hi 👋'].reverse().join(''));
''',
    steps: [
      'Strings cannot be reversed directly, so the first version turns the '
          'string into an array, reverses it and joins it back.',
      'The loop starts at the last index (length - 1) and walks backwards.',
      'split(\'\') cuts an emoji into two broken halves; [...text] splits by '
          'whole characters instead.',
    ],
    expectedOutput: '''tpircSavaJ
tpircSavaJ
👋 ih''',
  ),
  ProgramExample(
    id: 'palindrome',
    title: 'Palindrome checker',
    category: 'Strings',
    level: ProgramLevel.beginner,
    summary:
        'Check whether text reads the same backwards, ignoring case, spaces '
        'and punctuation.',
    concepts: ['toLowerCase', 'regular expressions', 'replace'],
    js: r'''// A palindrome reads the same backwards (ignoring case and punctuation).
function isPalindrome(text) {
  const cleaned = text.toLowerCase().replace(/[^a-z0-9]/g, '');
  return cleaned === [...cleaned].reverse().join('');
}

const samples = [
  'level',
  'Hello',
  'A man, a plan, a canal: Panama',
  'Was it a car or a cat I saw?',
];
for (const sample of samples) {
  const verdict = isPalindrome(sample) ? 'palindrome' : 'not a palindrome';
  console.log(`"${sample}" -> ${verdict}`);
}
''',
    steps: [
      'toLowerCase makes "A" and "a" equal.',
      'The regular expression /[^a-z0-9]/g matches every character that is '
          'not a letter or digit; replace removes them all (g = global).',
      'The cleaned text is compared with its reverse.',
    ],
    expectedOutput: '''"level" -> palindrome
"Hello" -> not a palindrome
"A man, a plan, a canal: Panama" -> palindrome
"Was it a car or a cat I saw?" -> palindrome''',
  ),
  ProgramExample(
    id: 'count_vowels',
    title: 'Count the vowels',
    category: 'Strings',
    level: ProgramLevel.beginner,
    summary:
        'Count vowels with a loop and a Set, then with a regular expression.',
    concepts: ['Set', 'for...of over a string', 'match'],
    js: r'''// Count vowels with a Set lookup and a for...of loop.
const VOWELS = new Set(['a', 'e', 'i', 'o', 'u']);

function countVowels(text) {
  let count = 0;
  for (const char of text.toLowerCase()) {
    if (VOWELS.has(char)) count++;
  }
  return count;
}

const sentence = 'JavaScript runs in every web browser';
console.log(`Vowels: ${countVowels(sentence)}`);

// The same with a regular expression (g = all, i = ignore case):
console.log(`Regex count: ${(sentence.match(/[aeiou]/gi) || []).length}`);
''',
    steps: [
      'for...of over a string visits one character at a time.',
      'Set.has is a fast way to ask "is this one of these values?".',
      'match returns every match in an array, or null when there is none, '
          'hence the || [] fallback.',
    ],
    expectedOutput: '''Vowels: 10
Regex count: 10''',
  ),
  ProgramExample(
    id: 'anagram',
    title: 'Anagram checker',
    category: 'Strings',
    level: ProgramLevel.beginner,
    summary:
        'Two phrases are anagrams if they use exactly the same letters; '
        'sorting the letters makes them easy to compare.',
    concepts: ['sort', 'chaining methods', 'arrow functions'],
    js: r'''// Two words are anagrams if they use exactly the same letters.
const normalize = (word) =>
  word.toLowerCase().replace(/[^a-z]/g, '').split('').sort().join('');

const areAnagrams = (a, b) => normalize(a) === normalize(b);

console.log('listen / silent:', areAnagrams('listen', 'silent'));
console.log('Dormitory / Dirty room:', areAnagrams('Dormitory', 'Dirty room'));
console.log('hello / world:', areAnagrams('hello', 'world'));
''',
    steps: [
      'normalize keeps only letters, in lower case.',
      'Sorting the letters gives the same "fingerprint" for any anagram: '
          'listen and silent both become eilnst.',
      'Each method returns a new value, so the calls can be chained.',
    ],
    expectedOutput: '''listen / silent: true
Dormitory / Dirty room: true
hello / world: false''',
  ),
  ProgramExample(
    id: 'word_frequency',
    title: 'Word frequency',
    category: 'Strings',
    level: ProgramLevel.intermediate,
    summary:
        'Count how often each word appears and list the most common first.',
    concepts: ['Map', '?? default', 'sort with a compare function'],
    js: r'''// Count how often each word appears using a Map.
const text = 'the cat and the hat and the bat';
const counts = new Map();

for (const word of text.split(' ')) {
  counts.set(word, (counts.get(word) ?? 0) + 1);
}

// Sort by count, highest first. Ties keep their original order.
const sorted = [...counts].sort((a, b) => b[1] - a[1]);
for (const [word, count] of sorted) {
  console.log(`${word}: ${count}`);
}
''',
    steps: [
      'A Map stores word → count. get returns undefined for a new word, and '
          '?? 0 turns that into a starting count of 0.',
      '[...counts] turns the Map into [word, count] pairs that can be sorted.',
      'The compare function b[1] - a[1] puts larger counts first; sort is '
          'stable, so equal counts stay in the order they first appeared.',
    ],
    expectedOutput: '''the: 3
and: 2
cat: 1
hat: 1
bat: 1''',
  ),
  ProgramExample(
    id: 'caesar_cipher',
    title: 'Caesar cipher',
    category: 'Strings',
    level: ProgramLevel.intermediate,
    summary:
        'Encrypt a message by shifting every letter along the alphabet, then '
        'decrypt it by shifting back.',
    concepts: ['charCodeAt', 'String.fromCharCode', 'replace with a function'],
    js: r'''// Caesar cipher: shift every letter by a fixed amount.
function caesar(text, shift) {
  return text.replace(/[a-z]/gi, (letter) => {
    const base = letter <= 'Z' ? 65 : 97; // 'A' or 'a'
    const position = letter.charCodeAt(0) - base;
    const shifted = (((position + shift) % 26) + 26) % 26;
    return String.fromCharCode(shifted + base);
  });
}

const secret = caesar('Hello, World!', 3);
console.log('Encrypted:', secret);
console.log('Decrypted:', caesar(secret, -3));
''',
    steps: [
      'replace calls the function for every letter and uses what it returns.',
      'Letters have number codes: A is 65 and a is 97. Subtracting the base '
          'gives a position from 0 to 25.',
      'The double % 26 wraps around the alphabet in both directions, so '
          'negative shifts work too.',
    ],
    expectedOutput: '''Encrypted: Khoor, Zruog!
Decrypted: Hello, World!''',
  ),
  // ------------------------------------------------------------ Arrays & data
  ProgramExample(
    id: 'array_stats',
    title: 'Array statistics',
    category: 'Arrays & data',
    level: ProgramLevel.beginner,
    summary: 'Find the lowest, highest and average of a week of temperatures.',
    concepts: ['Math.min / max', 'spread', 'reduce', 'filter'],
    js: r'''// Minimum, maximum, sum and average of a list of numbers.
const temperatures = [22, 19, 25, 31, 28, 17, 24];

const min = Math.min(...temperatures);
const max = Math.max(...temperatures);
const sum = temperatures.reduce((total, t) => total + t, 0);
const average = sum / temperatures.length;

console.log(`Lowest: ${min}°C, highest: ${max}°C`);
console.log(`Average: ${average.toFixed(1)}°C`);
console.log('Days above average:', temperatures.filter((t) => t > average).length);
''',
    steps: [
      'Math.min and Math.max take separate arguments, so ... spreads the '
          'array into them.',
      'reduce walks the array keeping a running total, starting from 0.',
      'filter keeps the values that pass the test; length counts them.',
    ],
    expectedOutput: '''Lowest: 17°C, highest: 31°C
Average: 23.7°C
Days above average: 4''',
  ),
  ProgramExample(
    id: 'remove_duplicates',
    title: 'Remove duplicates',
    category: 'Arrays & data',
    level: ProgramLevel.beginner,
    summary:
        'Remove repeated values from a list of strings and from a list of '
        'objects.',
    concepts: ['Set', 'filter + indexOf', 'Map'],
    js: r'''// Remove repeated values, keeping the first of each.
const tags = ['js', 'css', 'js', 'html', 'css', 'dom'];

// A Set only keeps unique values.
console.log([...new Set(tags)].join(', '));

// The same with filter: keep a value only where it first appears.
console.log(tags.filter((tag, index) => tags.indexOf(tag) === index).join(', '));

// Objects are compared by reference, so use a key such as id.
const users = [
  { id: 1, name: 'Ana' },
  { id: 2, name: 'Ben' },
  { id: 1, name: 'Ana' },
];
const unique = [...new Map(users.map((u) => [u.id, u])).values()];
console.log(unique.map((u) => u.name).join(', '));
''',
    steps: [
      'new Set(tags) drops repeats automatically; [...set] turns it back '
          'into an array.',
      'indexOf finds the first position of a value, so the filter keeps only '
          'first appearances.',
      'Two objects with the same content are still different objects, so a '
          'Map keyed by id removes the repeats.',
    ],
    expectedOutput: '''js, css, html, dom
js, css, html, dom
Ana, Ben''',
  ),
  ProgramExample(
    id: 'sort_students',
    title: 'Rank students',
    category: 'Arrays & data',
    level: ProgramLevel.intermediate,
    summary:
        'Sort objects by score, then alphabetically for ties, without '
        'changing the original array.',
    concepts: ['sort', 'localeCompare', 'spread copy', 'forEach'],
    js: r'''// Sort objects by a property, then by name for ties.
const students = [
  { name: 'Liam', score: 82 },
  { name: 'Ava', score: 95 },
  { name: 'Noah', score: 82 },
  { name: 'Mia', score: 74 },
];

const ranked = [...students].sort(
  (a, b) => b.score - a.score || a.name.localeCompare(b.name),
);

ranked.forEach((student, index) => {
  console.log(`${index + 1}. ${student.name} (${student.score})`);
});
console.log('Original first student:', students[0].name);
''',
    steps: [
      'sort changes the array it is called on, so [...students] sorts a copy.',
      'b.score - a.score is negative when a should come first (higher score).',
      'When scores are equal the difference is 0, so || falls through to '
          'localeCompare, which orders names alphabetically.',
    ],
    expectedOutput: '''1. Ava (95)
2. Liam (82)
3. Noah (82)
4. Mia (74)
Original first student: Liam''',
  ),
  ProgramExample(
    id: 'shopping_cart',
    title: 'Shopping cart total',
    category: 'Arrays & data',
    level: ProgramLevel.intermediate,
    summary:
        'Add up a cart with 18% VAT, counting in cents to avoid floating '
        'point rounding errors.',
    concepts: ['map', 'reduce', 'Math.round', 'padEnd'],
    js: r'''// Totals with map and reduce. Count in cents to avoid rounding errors.
const cart = [
  { item: 'Notebook', price: 2.5, quantity: 4 },
  { item: 'Pen', price: 0.75, quantity: 10 },
  { item: 'Backpack', price: 24.99, quantity: 1 },
];

const lines = cart.map(({ item, price, quantity }) => ({
  item,
  cents: Math.round(price * 100) * quantity,
}));

for (const line of lines) {
  console.log(`${line.item.padEnd(10)} ${(line.cents / 100).toFixed(2)}`);
}

const subtotal = lines.reduce((sum, line) => sum + line.cents, 0);
const tax = Math.round(subtotal * 0.18); // 18% VAT
console.log(`Subtotal   ${(subtotal / 100).toFixed(2)}`);
console.log(`VAT 18%    ${(tax / 100).toFixed(2)}`);
console.log(`Total      ${((subtotal + tax) / 100).toFixed(2)}`);
''',
    steps: [
      '0.1 + 0.2 is not exactly 0.3 in JavaScript, so money is safer as whole '
          'cents.',
      'map turns each cart entry into a line with its total in cents; the '
          'parameter list destructures the object.',
      'reduce adds the lines; dividing by 100 and toFixed(2) formats the '
          'result only when printing.',
    ],
    expectedOutput: '''Notebook   10.00
Pen        7.50
Backpack   24.99
Subtotal   42.49
VAT 18%    7.65
Total      50.14''',
  ),
  ProgramExample(
    id: 'json_roundtrip',
    title: 'Save and load with JSON',
    category: 'Arrays & data',
    level: ProgramLevel.intermediate,
    summary:
        'Turn an object into JSON text, as you would to save or send it, and '
        'read it back.',
    concepts: ['JSON.stringify', 'JSON.parse', 'Date'],
    js: r'''// Convert data to JSON text and back, as you would to save or send it.
const profile = {
  name: 'Grace',
  skills: ['js', 'css'],
  active: true,
  joined: new Date(Date.UTC(2024, 0, 15)),
};

const json = JSON.stringify(profile);
console.log(json);

const restored = JSON.parse(json);
console.log(restored.skills.length, typeof restored.joined);

restored.joined = new Date(restored.joined); // dates come back as strings
console.log(restored.joined.getUTCFullYear());
''',
    steps: [
      'JSON.stringify writes the object as text: the format used by web APIs '
          'and by localStorage.',
      'JSON.parse rebuilds objects, arrays, strings, numbers and booleans.',
      'JSON has no date type, so the date comes back as a string and must be '
          'turned into a Date again.',
    ],
    expectedOutput: '''{"name":"Grace","skills":["js","css"],"active":true,"joined":"2024-01-15T00:00:00.000Z"}
2 string
2024''',
  ),
  // -------------------------------------------------------------- Algorithms
  ProgramExample(
    id: 'fizzbuzz',
    title: 'FizzBuzz',
    category: 'Algorithms',
    level: ProgramLevel.beginner,
    summary:
        'The classic interview warm-up: Fizz for multiples of 3, Buzz for 5, '
        'FizzBuzz for both.',
    concepts: ['%', 'string building', '|| fallback'],
    js: r'''// The classic interview warm-up.
for (let n = 1; n <= 15; n++) {
  let output = '';
  if (n % 3 === 0) output += 'Fizz';
  if (n % 5 === 0) output += 'Buzz';
  console.log(output || n);
}
''',
    steps: [
      'Building the word step by step handles 15 automatically: it gets both '
          'Fizz and Buzz.',
      'An empty string is falsy, so output || n prints the number when no '
          'word was added.',
    ],
    expectedOutput: '''1
2
Fizz
4
Buzz
Fizz
7
8
Fizz
Buzz
11
Fizz
13
14
FizzBuzz''',
  ),
  ProgramExample(
    id: 'bubble_sort',
    title: 'Bubble sort',
    category: 'Algorithms',
    level: ProgramLevel.intermediate,
    summary:
        'Sort numbers by repeatedly swapping neighbours, and count the swaps.',
    concepts: ['nested loops', 'swapping', 'early exit', 'returning objects'],
    js: r'''// Bubble sort: swap neighbours until no swaps are needed.
function bubbleSort(input) {
  const items = [...input]; // do not change the caller's array
  let swaps = 0;
  for (let end = items.length - 1; end > 0; end--) {
    let swapped = false;
    for (let i = 0; i < end; i++) {
      if (items[i] > items[i + 1]) {
        [items[i], items[i + 1]] = [items[i + 1], items[i]];
        swaps++;
        swapped = true;
      }
    }
    if (!swapped) break; // already sorted
  }
  return { items, swaps };
}

const { items, swaps } = bubbleSort([5, 2, 9, 1, 5, 6]);
console.log('Sorted:', items.join(', '));
console.log('Swaps:', swaps);
''',
    steps: [
      'Each pass moves the largest remaining value to the end, like a bubble '
          'rising, so the next pass can stop one place earlier.',
      'If a whole pass makes no swap, the array is sorted and the loop stops.',
      'Bubble sort is slow for big arrays (about n² steps); real code uses '
          'the built-in sort.',
    ],
    expectedOutput: '''Sorted: 1, 2, 5, 5, 6, 9
Swaps: 6''',
  ),
  ProgramExample(
    id: 'binary_search',
    title: 'Binary search',
    category: 'Algorithms',
    level: ProgramLevel.intermediate,
    summary:
        'Find a value in a sorted list of 100 numbers in at most 7 steps by '
        'halving the search range.',
    concepts: ['while loop', 'Math.floor', 'Array.from'],
    js: r'''// Binary search halves a sorted array at every step.
function binarySearch(sorted, target) {
  let low = 0;
  let high = sorted.length - 1;
  let steps = 0;
  while (low <= high) {
    steps++;
    const mid = Math.floor((low + high) / 2);
    if (sorted[mid] === target) return { index: mid, steps };
    if (sorted[mid] < target) low = mid + 1;
    else high = mid - 1;
  }
  return { index: -1, steps };
}

const numbers = Array.from({ length: 100 }, (_, i) => i * 2); // 0, 2, ..., 198
for (const target of [42, 199]) {
  const { index, steps } = binarySearch(numbers, target);
  console.log(`${target}: index ${index} after ${steps} steps`);
}
''',
    steps: [
      'The search looks at the middle item; the target must be in the left '
          'or right half, so the other half is discarded.',
      'Array.from builds the test data: 100 even numbers.',
      'index -1 means "not found" (199 is odd), the same convention as '
          'indexOf.',
    ],
    expectedOutput: '''42: index 21 after 7 steps
199: index -1 after 7 steps''',
  ),
  ProgramExample(
    id: 'two_sum',
    title: 'Two Sum',
    category: 'Algorithms',
    level: ProgramLevel.intermediate,
    summary:
        'Find two numbers that add up to a target in a single pass, using a '
        'Map to remember what has been seen.',
    concepts: ['Map', 'optional chaining', 'nullish coalescing'],
    js: r'''// Find two numbers that add up to a target in one pass, using a Map.
function twoSum(numbers, target) {
  const seen = new Map(); // value -> index
  for (let i = 0; i < numbers.length; i++) {
    const needed = target - numbers[i];
    if (seen.has(needed)) return [seen.get(needed), i];
    seen.set(numbers[i], i);
  }
  return null;
}

console.log(twoSum([2, 7, 11, 15], 9)?.join(' and '));
console.log(twoSum([3, 2, 4], 6)?.join(' and '));
console.log(twoSum([1, 2, 3], 100) ?? 'no pair');
''',
    steps: [
      'For each number, the partner it needs is target - number.',
      'If that partner was seen earlier, its index is in the Map and the '
          'answer is found; otherwise the current number is remembered.',
      'One pass instead of checking every pair: about n steps instead of n².',
    ],
    expectedOutput: '''0 and 1
1 and 2
no pair''',
  ),
  ProgramExample(
    id: 'async_timing',
    title: 'Sequential vs parallel requests',
    category: 'Algorithms',
    level: ProgramLevel.intermediate,
    summary:
        'Simulate two slow network requests and see why starting them '
        'together with Promise.all is faster.',
    concepts: ['Promise', 'async / await', 'Promise.all', 'setTimeout'],
    js: r'''// Simulate slow network requests with promises and timers.
const wait = (ms, value) =>
  new Promise((resolve) => setTimeout(() => resolve(value), ms));

async function sequential() {
  const start = Date.now();
  const user = await wait(300, 'user');
  const posts = await wait(300, 'posts');
  return { result: `${user} + ${posts}`, ms: Date.now() - start };
}

async function parallel() {
  const start = Date.now();
  const [user, posts] = await Promise.all([wait(300, 'user'), wait(300, 'posts')]);
  return { result: `${user} + ${posts}`, ms: Date.now() - start };
}

async function main() {
  console.log('One after the other...');
  const a = await sequential();
  console.log(`${a.result} in about ${Math.round(a.ms / 100) * 100} ms`);

  console.log('Both at the same time...');
  const b = await parallel();
  console.log(`${b.result} in about ${Math.round(b.ms / 100) * 100} ms`);
}

main();
''',
    steps: [
      'wait returns a promise that resolves after a delay, like a request to '
          'a server.',
      'In sequential, the second await only starts after the first finishes: '
          '300 + 300 ms.',
      'parallel starts both before waiting; Promise.all resolves when both '
          'are done, after about 300 ms in total.',
    ],
    expectedOutput: '''One after the other...
user + posts in about 600 ms
Both at the same time...
user + posts in about 300 ms''',
  ),
  // -------------------------------------------------------- Interactive pages
  ProgramExample(
    id: 'digital_clock',
    title: 'Digital clock',
    category: 'Interactive pages',
    level: ProgramLevel.beginner,
    summary:
        'A live clock with the date, and a button to switch between 24-hour '
        'and 12-hour time.',
    concepts: ['setInterval', 'Date', 'padStart', 'click events'],
    html: '''<main class="card clock">
  <p class="muted">Local time</p>
  <p id="time" class="time">--:--:--</p>
  <p id="date"></p>
  <button id="format" type="button">Switch to 12-hour</button>
</main>''',
    css: '''.clock { text-align: center; }
.time { font: 700 3rem/1.1 monospace; margin: 8px 0; color: #880e4f; }''',
    js: r'''// A live clock: update the text every second with setInterval.
const timeEl = document.querySelector('#time');
const dateEl = document.querySelector('#date');
const formatButton = document.querySelector('#format');
let twelveHour = false;

const pad = (n) => String(n).padStart(2, '0');

function render() {
  const now = new Date();
  let hours = now.getHours();
  let suffix = '';
  if (twelveHour) {
    suffix = hours < 12 ? ' AM' : ' PM';
    hours = hours % 12 || 12; // 0 becomes 12
  }
  timeEl.textContent = `${pad(hours)}:${pad(now.getMinutes())}:${pad(now.getSeconds())}${suffix}`;
  dateEl.textContent = now.toLocaleDateString(undefined, {
    weekday: 'long',
    day: 'numeric',
    month: 'long',
    year: 'numeric',
  });
}

formatButton.addEventListener('click', () => {
  twelveHour = !twelveHour;
  formatButton.textContent = twelveHour ? 'Switch to 24-hour' : 'Switch to 12-hour';
  render();
});

render();
setInterval(render, 1000);
console.log('Clock started. Tap the button to change the format.');
''',
    steps: [
      'render reads the current time and writes it into the page with '
          'textContent.',
      'setInterval calls render every 1000 ms; render() is also called once '
          'immediately so the clock is not blank for the first second.',
      'hours % 12 || 12 turns 0 and 12 into 12 for the 12-hour format.',
      'toLocaleDateString formats the date in the phone\'s language.',
    ],
  ),
  ProgramExample(
    id: 'todo_list',
    title: 'To-do list',
    category: 'Interactive pages',
    level: ProgramLevel.intermediate,
    summary:
        'Add tasks, tap to mark them done and delete them. One listener '
        'handles every item through event delegation.',
    concepts: [
      'forms',
      'preventDefault',
      'createElement',
      'event delegation',
      'data attributes',
    ],
    html: '''<main class="card">
  <h1>To-do list</h1>
  <form id="add-form" class="row">
    <input id="task" placeholder="What needs doing?" autocomplete="off" required>
    <button type="submit">Add</button>
  </form>
  <ul id="list"></ul>
  <p id="summary" class="muted"></p>
</main>''',
    css: '''#task { flex: 1; }
#list { list-style: none; padding: 0; }
#list li {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 10px 12px;
  margin: 6px 0;
  border: 1px solid #e3c4d2;
  border-radius: 10px;
}
#list li.done span { text-decoration: line-through; color: #8a7a82; }
.remove { padding: 6px 12px; font-size: 0.85rem; }''',
    js: r'''// Add, complete and delete tasks. One listener on the list handles every
// item (event delegation), even items added later.
const form = document.querySelector('#add-form');
const input = document.querySelector('#task');
const list = document.querySelector('#list');
const summary = document.querySelector('#summary');

const tasks = [
  { id: 1, text: 'Learn closures', done: true },
  { id: 2, text: 'Build a to-do list', done: false },
];
let nextId = 3;

function render() {
  list.replaceChildren(
    ...tasks.map((task) => {
      const item = document.createElement('li');
      item.dataset.id = task.id;
      item.className = task.done ? 'done' : '';
      const label = document.createElement('span');
      label.textContent = task.text; // textContent is safe for typed text
      const remove = document.createElement('button');
      remove.type = 'button';
      remove.className = 'remove';
      remove.textContent = 'Delete';
      item.append(label, remove);
      return item;
    }),
  );
  const left = tasks.filter((task) => !task.done).length;
  summary.textContent = `${left} of ${tasks.length} left`;
}

form.addEventListener('submit', (event) => {
  event.preventDefault(); // stay on the page
  const text = input.value.trim();
  if (!text) return;
  tasks.push({ id: nextId++, text, done: false });
  input.value = '';
  render();
  console.log('Added:', text);
});

list.addEventListener('click', (event) => {
  const item = event.target.closest('li');
  if (!item) return;
  const index = tasks.findIndex((task) => task.id === Number(item.dataset.id));
  if (event.target.closest('.remove')) {
    console.log('Deleted:', tasks[index].text);
    tasks.splice(index, 1);
  } else {
    tasks[index].done = !tasks[index].done;
  }
  render();
});

render();
''',
    steps: [
      'The tasks array is the single source of truth; render rebuilds the '
          'list from it after every change.',
      'preventDefault stops the form from reloading the page when you tap '
          'Add.',
      'Each <li> stores its task id in data-id (item.dataset.id).',
      'The list has one click listener. event.target.closest finds the '
          'clicked item and whether the Delete button was hit.',
    ],
  ),
  ProgramExample(
    id: 'tip_calculator',
    title: 'Tip calculator',
    category: 'Interactive pages',
    level: ProgramLevel.beginner,
    summary:
        'Split a bill with a tip; the results update while you type or drag '
        'the slider.',
    concepts: ['input event', 'Number()', 'range inputs', 'toFixed'],
    html: '''<main class="card">
  <h1>Tip calculator</h1>
  <label>Bill amount
    <input id="bill" type="number" min="0" step="0.01" value="40">
  </label>
  <label>Tip <span id="tip-value">15%</span>
    <input id="tip" type="range" min="0" max="30" value="15">
  </label>
  <label>People
    <input id="people" type="number" min="1" value="2">
  </label>
  <dl>
    <dt>Tip</dt><dd id="tip-total">0.00</dd>
    <dt>Total</dt><dd id="total">0.00</dd>
    <dt>Each person</dt><dd id="each">0.00</dd>
  </dl>
</main>''',
    css: '''input[type="number"], input[type="range"] { display: block; width: 100%; margin-top: 4px; }
dl { display: grid; grid-template-columns: 1fr auto; gap: 6px; font-size: 1.1rem; }
dd { margin: 0; font-weight: 700; color: #880e4f; }''',
    js: r'''// Recalculate on every 'input' event, so results update while typing.
const bill = document.querySelector('#bill');
const tip = document.querySelector('#tip');
const people = document.querySelector('#people');

function update() {
  const amount = Number(bill.value) || 0;
  const percent = Number(tip.value);
  const count = Math.max(1, Math.floor(Number(people.value) || 1));
  const tipAmount = (amount * percent) / 100;
  const total = amount + tipAmount;

  document.querySelector('#tip-value').textContent = `${percent}%`;
  document.querySelector('#tip-total').textContent = tipAmount.toFixed(2);
  document.querySelector('#total').textContent = total.toFixed(2);
  document.querySelector('#each').textContent = (total / count).toFixed(2);
}

for (const field of [bill, tip, people]) {
  field.addEventListener('input', update);
}
update();
console.log('Change the bill, the tip or the number of people.');
''',
    steps: [
      'Input values are always strings, so Number() converts them; || 0 '
          'handles an empty box.',
      'The input event fires on every keystroke or slider move, unlike '
          'change, which waits until you leave the field.',
      'Math.max(1, ...) prevents dividing by zero people.',
    ],
  ),
  ProgramExample(
    id: 'guess_number',
    title: 'Guess the number',
    category: 'Interactive pages',
    level: ProgramLevel.beginner,
    summary:
        'A game: the page picks a random number from 1 to 100 and gives '
        'higher/lower hints.',
    concepts: ['Math.random', 'forms', 'validation', 'hidden'],
    html: '''<main class="card">
  <h1>Guess the number</h1>
  <p>I am thinking of a number from 1 to 100.</p>
  <form id="guess-form" class="row">
    <input id="guess" type="number" min="1" max="100" required>
    <button type="submit">Guess</button>
  </form>
  <p id="hint" class="hint">Make your first guess.</p>
  <p id="tries" class="muted"></p>
  <button id="restart" type="button" hidden>Play again</button>
</main>''',
    css: '''#guess { width: 110px; }
.hint { font-size: 1.2rem; font-weight: 700; color: #880e4f; }''',
    js: r'''// Math.random() gives 0 <= x < 1; scale and floor it for a whole number.
const randomNumber = () => Math.floor(Math.random() * 100) + 1;

const form = document.querySelector('#guess-form');
const input = document.querySelector('#guess');
const hint = document.querySelector('#hint');
const triesEl = document.querySelector('#tries');
const restart = document.querySelector('#restart');

let secret = randomNumber();
let tries = 0;

form.addEventListener('submit', (event) => {
  event.preventDefault();
  const guess = Number(input.value);
  if (!Number.isInteger(guess) || guess < 1 || guess > 100) {
    hint.textContent = 'Enter a whole number from 1 to 100.';
    return;
  }
  tries++;
  triesEl.textContent = `Tries: ${tries}`;
  if (guess === secret) {
    hint.textContent = `Correct! It was ${secret}.`;
    form.hidden = true;
    restart.hidden = false;
    console.log(`Solved in ${tries} tries`);
  } else {
    hint.textContent = guess < secret ? 'Too low, try higher.' : 'Too high, try lower.';
  }
  input.value = '';
});

restart.addEventListener('click', () => {
  secret = randomNumber();
  tries = 0;
  form.hidden = false;
  restart.hidden = true;
  hint.textContent = 'New number chosen. Make your first guess.';
  triesEl.textContent = '';
});
''',
    steps: [
      'Math.random() * 100 gives 0 up to (but not including) 100; floor and '
          '+ 1 make it a whole number from 1 to 100.',
      'The guess is validated before it counts as a try.',
      'The hidden property shows and hides the form and the Play again '
          'button without removing them.',
      'Tip: the best strategy is binary search; you never need more than 7 '
          'guesses.',
    ],
  ),
  ProgramExample(
    id: 'color_generator',
    title: 'Random color generator',
    category: 'Interactive pages',
    level: ProgramLevel.beginner,
    summary:
        'Generate random hex colors, choose readable text for each, and keep '
        'a history of the last eight.',
    concepts: ['toString(16)', 'parseInt', 'element.style', 'prepend'],
    html: '''<main class="card">
  <h1>Random colors</h1>
  <div id="swatch" class="swatch"></div>
  <p id="code" class="code">#000000</p>
  <button id="generate" type="button">New color</button>
  <ul id="history" class="history"></ul>
</main>''',
    css: '''.swatch { height: 120px; border-radius: 12px; border: 1px solid #e3c4d2; }
.code { font: 700 1.4rem monospace; padding: 8px; border-radius: 8px; text-align: center; }
.history { display: flex; gap: 6px; list-style: none; padding: 0; flex-wrap: wrap; }
.history li { width: 32px; height: 32px; border-radius: 50%; border: 1px solid #e3c4d2; }''',
    js: r'''// Build a random hex color from three random bytes.
const swatch = document.querySelector('#swatch');
const code = document.querySelector('#code');
const history = document.querySelector('#history');

function randomColor() {
  const byte = () => Math.floor(Math.random() * 256).toString(16).padStart(2, '0');
  return `#${byte()}${byte()}${byte()}`;
}

// Pick black or white text depending on how bright the color is.
function textColorFor(hex) {
  const [r, g, b] = [1, 3, 5].map((i) => parseInt(hex.slice(i, i + 2), 16));
  const brightness = (r * 299 + g * 587 + b * 114) / 1000;
  return brightness > 140 ? '#000000' : '#ffffff';
}

function show(color) {
  swatch.style.backgroundColor = color;
  code.textContent = color;
  code.style.backgroundColor = color;
  code.style.color = textColorFor(color);

  const dot = document.createElement('li');
  dot.style.backgroundColor = color;
  dot.title = color;
  history.prepend(dot);
  while (history.children.length > 8) history.lastElementChild.remove();
}

document.querySelector('#generate').addEventListener('click', () => {
  const color = randomColor();
  show(color);
  console.log('New color:', color);
});

show(randomColor());
''',
    steps: [
      'A hex color is three bytes (red, green, blue) from 0 to 255; '
          'toString(16) writes each in base 16 and padStart keeps two digits.',
      'parseInt(text, 16) reads them back to compute brightness, using the '
          'standard weights for how bright each channel looks to people.',
      'element.style sets CSS directly from JavaScript.',
      'prepend adds the newest color first; the while loop trims the '
          'history to eight.',
    ],
  ),
  ProgramExample(
    id: 'stopwatch',
    title: 'Stopwatch with laps',
    category: 'Interactive pages',
    level: ProgramLevel.intermediate,
    summary:
        'Start, pause, record laps and reset, measuring time accurately with '
        'Date.now().',
    concepts: ['setInterval / clearInterval', 'Date.now', 'state', 'disabled'],
    html: '''<main class="card stopwatch">
  <h1>Stopwatch</h1>
  <p id="display" class="time">00:00.00</p>
  <div class="row">
    <button id="start" type="button">Start</button>
    <button id="lap" type="button" disabled>Lap</button>
    <button id="reset" type="button" class="secondary">Reset</button>
  </div>
  <ol id="laps"></ol>
</main>''',
    css: '''.stopwatch { text-align: center; }
.stopwatch .row { justify-content: center; }
.time { font: 700 3rem/1.1 monospace; margin: 8px 0 16px; color: #880e4f; }
#laps { text-align: left; font-family: monospace; font-size: 1.1rem; }''',
    js: r'''// Measure elapsed time with Date.now() instead of counting ticks:
// timers can run late, but the clock cannot.
const display = document.querySelector('#display');
const startButton = document.querySelector('#start');
const lapButton = document.querySelector('#lap');
const laps = document.querySelector('#laps');

let startedAt = 0; // when the current run started
let elapsedBefore = 0; // time from earlier runs
let timer = null;

const two = (n) => String(n).padStart(2, '0');
const format = (ms) =>
  `${two(Math.floor(ms / 60000))}:${two(Math.floor((ms % 60000) / 1000))}.${two(Math.floor((ms % 1000) / 10))}`;

const elapsed = () => elapsedBefore + (timer ? Date.now() - startedAt : 0);
const render = () => {
  display.textContent = format(elapsed());
};

startButton.addEventListener('click', () => {
  if (timer) {
    elapsedBefore = elapsed();
    clearInterval(timer);
    timer = null;
    startButton.textContent = 'Start';
  } else {
    startedAt = Date.now();
    timer = setInterval(render, 31);
    startButton.textContent = 'Pause';
  }
  lapButton.disabled = !timer;
  render();
});

lapButton.addEventListener('click', () => {
  const item = document.createElement('li');
  item.textContent = format(elapsed());
  laps.prepend(item);
});

document.querySelector('#reset').addEventListener('click', () => {
  clearInterval(timer);
  timer = null;
  elapsedBefore = 0;
  startButton.textContent = 'Start';
  lapButton.disabled = true;
  laps.replaceChildren();
  render();
});
''',
    steps: [
      'The time shown is always computed from Date.now(); setInterval only '
          'decides how often the display refreshes.',
      'Pausing stores the time so far in elapsedBefore; starting again adds '
          'the new run on top.',
      'clearInterval stops the refresh timer, and timer = null marks the '
          'stopwatch as paused.',
      'The format function splits milliseconds into minutes, seconds and '
          'hundredths.',
    ],
  ),
  ProgramExample(
    id: 'char_counter',
    title: 'Character counter',
    category: 'Interactive pages',
    level: ProgramLevel.beginner,
    summary:
        'Count characters and words as you type, with a warning near the '
        'limit, like a social media post box.',
    concepts: ['input event', 'classList.toggle', 'split with regex'],
    html: '''<main class="card">
  <h1>Character counter</h1>
  <label for="message">Message (max 140 characters)</label>
  <textarea id="message" rows="5" maxlength="140">JavaScript makes pages interactive.</textarea>
  <p id="count" class="muted"></p>
  <p id="words" class="muted"></p>
</main>''',
    css: '''textarea { width: 100%; resize: vertical; }
.warning { color: #c62828; font-weight: 700; }''',
    js: r'''// React to every keystroke with the 'input' event.
const LIMIT = 140;
const message = document.querySelector('#message');
const count = document.querySelector('#count');
const words = document.querySelector('#words');

function update() {
  const text = message.value;
  const left = LIMIT - text.length;
  count.textContent = `${left} characters left`;
  count.classList.toggle('warning', left <= 20);

  const wordCount = text.trim() ? text.trim().split(/\s+/).length : 0;
  words.textContent = `${wordCount} word${wordCount === 1 ? '' : 's'}`;
}

message.addEventListener('input', update);
update();
''',
    steps: [
      'maxlength on the textarea stops typing at 140; the script only shows '
          'how many are left.',
      'classList.toggle with a second argument adds the class when it is '
          'true and removes it when false.',
      r'split(/\s+/) splits on any run of spaces or new lines, so double '
          'spaces do not count as extra words.',
    ],
  ),
  ProgramExample(
    id: 'theme_toggle',
    title: 'Dark mode switch',
    category: 'Interactive pages',
    level: ProgramLevel.beginner,
    summary:
        'Switch between light and dark themes and remember the choice with '
        'localStorage.',
    concepts: ['localStorage', 'classList', 'CSS classes'],
    html: '''<main class="card">
  <h1>Dark mode switch</h1>
  <p>Your choice is saved with localStorage, so it is still there when you run the program again.</p>
  <button id="toggle" type="button">Switch theme</button>
  <p id="status" class="muted"></p>
</main>''',
    css: '''body, .card { transition: background-color 0.3s, color 0.3s; }
body.dark { background: #121212; color: #f1e6ea; }
body.dark .card { background: #1f1a1c; border-color: #f48fb1; }
body.dark h1 { color: #f48fb1; }
body.dark .muted { color: #c9b6be; }''',
    js: r'''// Save a preference with localStorage and apply it with a CSS class.
const KEY = 'theme';
const button = document.querySelector('#toggle');
const status = document.querySelector('#status');

function apply(theme) {
  document.body.classList.toggle('dark', theme === 'dark');
  button.textContent = theme === 'dark' ? 'Switch to light' : 'Switch to dark';
  status.textContent = `Current theme: ${theme}`;
}

let theme = localStorage.getItem(KEY) ?? 'light';
apply(theme);

button.addEventListener('click', () => {
  theme = theme === 'dark' ? 'light' : 'dark';
  localStorage.setItem(KEY, theme);
  apply(theme);
  console.log('Saved theme:', theme);
});
''',
    steps: [
      'All the colors live in CSS; JavaScript only adds or removes the dark '
          'class on <body>.',
      'localStorage.getItem returns null the first time, so ?? falls back '
          'to light.',
      'setItem saves the choice; it is read again the next time the program '
          'runs.',
    ],
  ),
];
