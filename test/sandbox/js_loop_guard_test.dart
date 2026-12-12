import 'package:flutter_test/flutter_test.dart';
import 'package:js_first_principles_dom_lab/features/sandbox/domain/js_loop_guard.dart';

void main() {
  const guard = JsLoopGuard();

  group('JsLoopGuard', () {
    test(
      'instruments while, for, for-of, for-in, and do-while brace bodies',
      () {
        const src = '''
while (true) {
  x++;
}
for (let i = 0; i < 3; i++) {
  sum += i;
}
for (const item of items) {
  log(item);
}
do {
  n--;
} while (n > 0);
''';
        final out = guard.instrument(src);
        expect('__jsLabTick();'.allMatches(out).length, 4);
        expect('\n'.allMatches(out).length, '\n'.allMatches(src).length);
      },
    );

    test('wraps single-statement and empty loop bodies safely', () {
      const src = '''
while (true) x++;
for (let i = 0; i < 5; i++) total += i;
while (false);
do step(); while (cond);
''';
      final out = guard.instrument(src);
      expect(out, contains('while (true) {__jsLabTick();x++;}'));
      expect(
        out,
        contains('for (let i = 0; i < 5; i++) {__jsLabTick();total += i;}'),
      );
      expect(out, contains('while (false){__jsLabTick();}'));
      expect(out, contains('do {__jsLabTick();step();} while (cond);'));
    });

    test('handles nested do-while and while inside do-while without misclassifying tail while', () {
      const src = '''
do {
  while (inner) {
    a();
  }
  do {
    b();
  } while (c);
} while (outer);
''';
      final out = guard.instrument(src);
      expect('__jsLabTick();'.allMatches(out).length, 3);
      expect(out, contains('} while (c);'));
      expect(out, contains('} while (outer);'));
    });

    test(
      'ignores keywords inside strings, comments, regexes, and property names',
      () {
        const src = '''
const a = "while (true) {}";
const b = 'for (let i=0;;){} do {}';
// while (true) {}
/* for (;;) {} */
const r = /while\\s*\\(/g;
const c = 10 / 2;
obj.while = 1;
const t = `prefix \${(() => { while (ok) { step(); } })()} while (false)`;
''';
        final out = guard.instrument(src);
        // Only the real `while (ok) { step(); }` inside `${...}` should be instrumented!
        expect('__jsLabTick();'.allMatches(out).length, 1);
        expect(out, contains('while (ok) {__jsLabTick(); step(); }'));
        expect(out, contains('obj.while = 1;'));
        expect(out, contains('const a = "while (true) {}";'));
        expect(out, contains('const r = /while\\s*\\(/g;'));
      },
    );
  });
}
