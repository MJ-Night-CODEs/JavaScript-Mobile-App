import 'package:flutter_test/flutter_test.dart';
import 'package:js_first_principles_dom_lab/features/programs/data/program_library.dart';
import 'package:js_first_principles_dom_lab/features/programs/domain/program_workspace.dart';
import 'package:js_first_principles_dom_lab/features/qa/data/qa_bank.dart';
import 'package:js_first_principles_dom_lab/features/quiz/data/quiz_bank.dart';
import 'package:js_first_principles_dom_lab/features/sandbox_prototype/domain/playground_workspace.dart';

// The answers and outputs themselves were checked by running every example
// in Node and every interactive page in Chromium; these tests keep the
// structure sound as content is edited.
void main() {
  group('Quiz bank', () {
    test('has 8 topics of 10 well-formed questions with unique ids', () {
      expect(quizTopics, hasLength(8));
      final ids = <String>{};
      for (final topic in quizTopics) {
        expect(topic.questions, hasLength(10), reason: topic.id);
        for (final q in topic.questions) {
          expect(ids.add(q.id), isTrue, reason: 'duplicate ${q.id}');
          expect(q.options.length, inInclusiveRange(2, 4), reason: q.id);
          expect(q.options.toSet(), hasLength(q.options.length), reason: q.id);
          expect(q.answer, inInclusiveRange(0, q.options.length - 1));
          expect(q.explanation.trim(), isNotEmpty, reason: q.id);
        }
      }
      expect(allQuizQuestions, hasLength(80));
      expect(quizTopicById('async')?.title, isNotNull);
    });
  });

  group('Program library', () {
    test('has unique ids, known categories and complete content', () {
      expect(programLibrary.length, greaterThanOrEqualTo(35));
      final ids = programLibrary.map((p) => p.id).toSet();
      expect(ids, hasLength(programLibrary.length));
      for (final p in programLibrary) {
        expect(programCategories, contains(p.category), reason: p.id);
        expect(p.steps, isNotEmpty, reason: p.id);
        expect(p.concepts, isNotEmpty, reason: p.id);
        if (p.usesPage) {
          expect(p.html, isNotNull, reason: p.id);
        } else {
          expect(p.expectedOutput, isNotNull, reason: p.id);
        }
      }
      expect(programById('fizzbuzz')?.title, isNotNull);
    });

    test('every program opens in the compiler with its title and runs '
        'main.js', () {
      for (final p in programLibrary) {
        final ws = workspaceForProgram(p);
        expect(ws.displayTitle, p.title);
        expect(ws.files['main.js'], p.js);
        expect(ws.files.keys, containsAll(['index.html', 'styles.css']));
        final (:project, notes: _) = ws.toProject(runFile: 'main.js');
        expect(project.entryJsPath, 'main.js', reason: p.id);
        expect(project.fileAt('main.js')?.content, p.js, reason: p.id);
        // The title survives the compiler's save format.
        final back = PlaygroundWorkspace.tryDecode(ws.encode())!;
        expect(back.displayTitle, p.title);
      }
    });
  });

  group('Q&A bank', () {
    test('covers every category with unique ids', () {
      final ids = qaEntries.map((e) => e.id).toSet();
      expect(ids, hasLength(qaEntries.length));
      for (final category in qaCategories) {
        expect(
          qaEntries.where((e) => e.category == category).length,
          greaterThanOrEqualTo(5),
          reason: category,
        );
      }
      for (final e in qaEntries) {
        expect(qaCategories, contains(e.category), reason: e.id);
        if (e.output != null) expect(e.code, isNotNull, reason: e.id);
      }
      expect(qaEntries.where((e) => e.runnable).length, greaterThan(20));
    });

    test('search matches questions, answers, code and keywords', () {
      List<String> search(String q) => [
        for (final e in qaEntries)
          if (e.matches(q)) e.id,
      ];
      expect(search('closure'), contains('closure'));
      expect(search('XSS'), contains('innerhtml-xss'));
      expect(search('structuredClone'), contains('copy-objects'));
      expect(search('  '), hasLength(qaEntries.length));
      expect(search('zzzz-no-match'), isEmpty);
    });
  });
}
