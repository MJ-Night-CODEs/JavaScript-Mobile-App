import 'package:flutter_test/flutter_test.dart';
import 'package:js_first_principles_dom_lab/core/database/learning_repository.dart';
import 'package:js_first_principles_dom_lab/features/learning/application/exercise_evaluator.dart';
import 'package:js_first_principles_dom_lab/features/learning/data/curriculum_catalog.dart';
import 'package:js_first_principles_dom_lab/features/learning/domain/curriculum_models.dart';
import 'package:js_first_principles_dom_lab/features/learning/domain/mastery_calculator.dart';

class _Runner implements BehavioralCodeRunner {
  _Runner(this.results);

  final List<BehavioralTestCaseResult> results;
  String? learnerCode;

  @override
  Future<List<BehavioralTestCaseResult>> runTests({
    required String learnerCode,
    required List<BehavioralTestCase> tests,
    ExercisePage page = const ExercisePage(),
  }) async {
    this.learnerCode = learnerCode;
    return results;
  }
}

void main() {
  test('Level 1 catalog has ordered, unique lessons with all seven stages', () {
    final lessons = level1Lessons;

    expect(lessons, hasLength(9));
    expect(lessons.map((lesson) => lesson.id).toSet(), hasLength(9));
    expect(lessons.map((lesson) => lesson.orderIndex), [
      1,
      2,
      3,
      4,
      5,
      6,
      7,
      8,
      9,
    ]);

    for (final module in level1Modules) {
      expect(module.lessons, isNotEmpty);
      for (final lesson in module.lessons) {
        expect(lesson.moduleId, module.id, reason: lesson.id);
        expect(lesson.introduction, isNotEmpty, reason: lesson.id);
        expect(lesson.mentalModel.asciiOrSteps, isNotEmpty, reason: lesson.id);
        expect(lesson.demoCode, isNotEmpty, reason: lesson.id);
        expect(lesson.prediction.options, isNotEmpty, reason: lesson.id);
        expect(lesson.experiment.starterJs, isNotEmpty, reason: lesson.id);
        expect(lesson.explanationSummary, isNotEmpty, reason: lesson.id);
        expect(lesson.exercises, isNotEmpty, reason: lesson.id);
      }
    }
  });

  test('Level 2 Module 1 is a complete, enriched lesson', () {
    final module = level2Modules.singleWhere(
      (item) => item.id == 'l2_m1_source_call_stack',
    );

    expect(module.level, CurriculumLevel.level2Mechanics);
    expect(module.lessons, hasLength(1));
    final lesson = module.lessons.single;
    expect(lesson.id, 'l2_source_processing_call_stack');
    expect(lesson.contentVersion, 1);
    expect(lesson.analogy, isNotEmpty);
    expect(lesson.tokenDefinitions.length, greaterThanOrEqualTo(7));
    expect(lesson.mentalModel.steps, hasLength(4));
    expect(lesson.demoLineNotes, hasLength(6));
    expect(lesson.workedExamples, hasLength(2));
    for (final example in lesson.workedExamples) {
      expect(example.expectedOutput, isNotEmpty, reason: example.title);
      expect(example.lineNotes.length, greaterThanOrEqualTo(7));
    }
    expect(lesson.prediction.options, hasLength(4));
    expect(lesson.experiment.thingsToTry, hasLength(2));
    expect(lesson.exercises, hasLength(2));
    expect(
      lesson.exercises.every((exercise) => exercise.hints.length >= 2),
      isTrue,
    );
    expect(availableLessons, contains(lesson));
  });

  test('Level 2 Module 2 is a complete, enriched lesson', () {
    final module = level2Modules.singleWhere(
      (item) => item.id == 'l2_m2_bindings_scope_hoisting',
    );

    expect(module.lessons, hasLength(1));
    final lesson = module.lessons.single;
    expect(lesson.id, 'l2_bindings_scope_hoisting');
    expect(lesson.analogy, isNotEmpty);
    expect(lesson.tokenDefinitions.length, greaterThanOrEqualTo(7));
    expect(lesson.mentalModel.steps, hasLength(4));
    expect(lesson.demoLineNotes, hasLength(14));
    expect(lesson.workedExamples, hasLength(2));
    expect(lesson.workedExamples[0].lineNotes, hasLength(6));
    expect(lesson.workedExamples[1].lineNotes, hasLength(7));
    expect(lesson.prediction.options, hasLength(4));
    expect(lesson.experiment.thingsToTry, hasLength(2));
    expect(lesson.exercises, hasLength(2));
    expect(
      lesson.exercises.every((exercise) => exercise.hints.length >= 2),
      isTrue,
    );
  });

  test('Level 2 Module 3 is a complete, enriched lesson', () {
    final module = level2Modules.singleWhere(
      (item) => item.id == 'l2_m3_callbacks_closures',
    );

    expect(module.lessons, hasLength(1));
    final lesson = module.lessons.single;
    expect(lesson.id, 'l2_functions_callbacks_closures');
    expect(lesson.analogy, isNotEmpty);
    expect(lesson.tokenDefinitions.length, greaterThanOrEqualTo(8));
    expect(lesson.mentalModel.steps, hasLength(4));
    expect(lesson.demoLineNotes, hasLength(10));
    expect(lesson.workedExamples, hasLength(2));
    expect(lesson.workedExamples[0].lineNotes, hasLength(7));
    expect(lesson.workedExamples[1].lineNotes, hasLength(9));
    expect(lesson.prediction.options, hasLength(4));
    expect(lesson.experiment.thingsToTry, hasLength(2));
    expect(lesson.exercises, hasLength(2));
    expect(
      lesson.exercises.every((exercise) => exercise.hints.length >= 2),
      isTrue,
    );
  });

  test('Level 2 Module 4 is a complete, enriched lesson', () {
    final module = level2Modules.singleWhere(
      (item) => item.id == 'l2_m4_this_invocation',
    );

    expect(module.lessons, hasLength(1));
    final lesson = module.lessons.single;
    expect(lesson.id, 'l2_this_function_invocation');
    expect(lesson.analogy, isNotEmpty);
    expect(lesson.tokenDefinitions.length, greaterThanOrEqualTo(8));
    expect(lesson.mentalModel.steps, hasLength(4));
    expect(lesson.demoLineNotes, hasLength(8));
    expect(lesson.workedExamples, hasLength(3));
    expect(
      lesson.workedExamples.every((example) => example.lineNotes.isNotEmpty),
      isTrue,
    );
    expect(lesson.prediction.options, hasLength(4));
    expect(lesson.experiment.thingsToTry, hasLength(2));
    expect(lesson.exercises, hasLength(2));
    expect(
      lesson.exercises.every((exercise) => exercise.hints.length >= 2),
      isTrue,
    );
  });

  test('Level 2 Module 5 is a complete, enriched lesson', () {
    final module = level2Modules.singleWhere(
      (item) => item.id == 'l2_m5_prototypes_classes_memory',
    );

    expect(module.lessons, hasLength(1));
    final lesson = module.lessons.single;
    expect(lesson.id, 'l2_prototypes_classes_memory');
    expect(lesson.analogy, isNotEmpty);
    expect(lesson.tokenDefinitions.length, greaterThanOrEqualTo(9));
    expect(lesson.mentalModel.steps, hasLength(4));
    expect(lesson.demoLineNotes, hasLength(9));
    expect(lesson.workedExamples, hasLength(2));
    expect(lesson.workedExamples[0].lineNotes, hasLength(12));
    expect(lesson.workedExamples[1].lineNotes, hasLength(5));
    expect(lesson.prediction.options, hasLength(4));
    expect(lesson.experiment.thingsToTry, hasLength(2));
    expect(lesson.exercises, hasLength(2));
    expect(
      lesson.exercises.every((exercise) => exercise.hints.length >= 2),
      isTrue,
    );
  });

  test('Level 3 Module 1 is a complete, enriched lesson', () {
    final module = level3Modules.singleWhere(
      (item) => item.id == 'l3_m1_event_loop_scheduling',
    );

    expect(module.lessons, hasLength(1));
    final lesson = module.lessons.single;
    expect(lesson.id, 'l3_event_loop_scheduling');
    expect(availableLessons, contains(lesson));
    expect(lesson.analogy, isNotEmpty);
    expect(lesson.tokenDefinitions.length, greaterThanOrEqualTo(8));
    expect(lesson.mentalModel.steps, hasLength(4));
    expect(lesson.demoLineNotes, hasLength(5));
    expect(lesson.workedExamples, hasLength(2));
    expect(lesson.workedExamples[0].lineNotes, hasLength(7));
    expect(lesson.workedExamples[1].lineNotes, hasLength(6));
    expect(lesson.prediction.options, hasLength(4));
    expect(lesson.experiment.thingsToTry, hasLength(2));
    expect(lesson.exercises, hasLength(2));
    expect(
      lesson.exercises.every((exercise) => exercise.hints.length >= 2),
      isTrue,
    );
  });

  test('Level 3 Module 2 is a complete, enriched lesson', () {
    final module = level3Modules.singleWhere(
      (item) => item.id == 'l3_m2_timers_callbacks',
    );

    expect(module.lessons, hasLength(1));
    final lesson = module.lessons.single;
    expect(lesson.id, 'l3_timers_callbacks');
    expect(availableLessons, contains(lesson));
    expect(lesson.analogy, isNotEmpty);
    expect(lesson.tokenDefinitions.length, greaterThanOrEqualTo(8));
    expect(lesson.mentalModel.steps, hasLength(4));
    expect(lesson.demoLineNotes, hasLength(9));
    expect(lesson.workedExamples, hasLength(2));
    expect(
      lesson.workedExamples.every((example) => example.lineNotes.length == 3),
      isTrue,
    );
    expect(lesson.prediction.options, hasLength(4));
    expect(lesson.experiment.thingsToTry, hasLength(2));
    expect(lesson.exercises, hasLength(2));
    expect(
      lesson.exercises.every((exercise) => exercise.hints.length >= 2),
      isTrue,
    );
  });

  test('Level 3 Module 3 is a complete, enriched lesson', () {
    final module = level3Modules.singleWhere(
      (item) => item.id == 'l3_m3_promises',
    );

    expect(module.lessons, hasLength(1));
    final lesson = module.lessons.single;
    expect(lesson.id, 'l3_promises');
    expect(availableLessons, contains(lesson));
    expect(lesson.analogy, isNotEmpty);
    expect(lesson.tokenDefinitions.length, greaterThanOrEqualTo(10));
    expect(lesson.mentalModel.steps, hasLength(4));
    expect(lesson.demoLineNotes, hasLength(9));
    expect(lesson.workedExamples, hasLength(3));
    expect(lesson.workedExamples[0].lineNotes, hasLength(6));
    expect(lesson.workedExamples[1].lineNotes, hasLength(8));
    expect(lesson.workedExamples[2].lineNotes, hasLength(3));
    expect(lesson.prediction.options, hasLength(4));
    expect(lesson.experiment.thingsToTry, hasLength(2));
    expect(lesson.exercises, hasLength(2));
    expect(
      lesson.exercises.every((exercise) => exercise.hints.isNotEmpty),
      isTrue,
    );
  });

  test('Level 3 Module 4 is a complete, enriched lesson', () {
    final module = level3Modules.singleWhere(
      (item) => item.id == 'l3_m4_async_data_loading',
    );

    expect(module.lessons, hasLength(1));
    final lesson = module.lessons.single;
    expect(lesson.id, 'l3_async_await_data_loading');
    expect(availableLessons, contains(lesson));
    expect(lesson.analogy, isNotEmpty);
    expect(lesson.tokenDefinitions.length, greaterThanOrEqualTo(9));
    expect(lesson.mentalModel.steps, hasLength(4));
    expect(lesson.demoLineNotes, hasLength(14));
    expect(lesson.workedExamples, hasLength(2));
    expect(lesson.workedExamples[0].lineNotes, hasLength(13));
    expect(lesson.workedExamples[1].lineNotes, hasLength(7));
    expect(lesson.prediction.options, hasLength(4));
    expect(lesson.experiment.thingsToTry, hasLength(2));
    expect(lesson.exercises, hasLength(2));
    expect(
      lesson.exercises.every((exercise) => exercise.hints.length >= 2),
      isTrue,
    );
  });

  test('Level 3 Module 5 is a complete, enriched lesson', () {
    final module = level3Modules.singleWhere(
      (item) => item.id == 'l3_m5_races_cancellation_recovery',
    );

    expect(module.lessons, hasLength(1));
    final lesson = module.lessons.single;
    expect(lesson.id, 'l3_races_cancellation_recovery');
    expect(availableLessons, contains(lesson));
    expect(lesson.analogy, isNotEmpty);
    expect(lesson.tokenDefinitions.length, greaterThanOrEqualTo(9));
    expect(lesson.mentalModel.steps, hasLength(4));
    expect(lesson.demoLineNotes, hasLength(9));
    expect(lesson.workedExamples, hasLength(2));
    expect(lesson.workedExamples[0].lineNotes, hasLength(6));
    expect(lesson.workedExamples[1].lineNotes, hasLength(10));
    expect(lesson.prediction.options, hasLength(4));
    expect(lesson.experiment.thingsToTry, hasLength(2));
    expect(lesson.exercises, hasLength(2));
    expect(
      lesson.exercises.every((exercise) => exercise.hints.length >= 2),
      isTrue,
    );
  });

  test('Level 4 Module 1 is a complete, enriched lesson', () {
    final module = level4Modules.singleWhere(
      (item) => item.id == 'l4_m1_markup_dom_tree',
    );

    expect(module.lessons, hasLength(1));
    final lesson = module.lessons.single;
    expect(lesson.id, 'l4_markup_dom_tree');
    expect(availableLessons, contains(lesson));
    expect(lesson.analogy, isNotEmpty);
    expect(lesson.tokenDefinitions.length, greaterThanOrEqualTo(10));
    expect(lesson.mentalModel.steps, hasLength(4));
    expect(lesson.demoLineNotes, hasLength(6));
    expect(lesson.workedExamples, hasLength(2));
    expect(lesson.workedExamples[0].lineNotes, hasLength(5));
    expect(lesson.workedExamples[1].lineNotes, hasLength(7));
    expect(lesson.prediction.options, hasLength(4));
    expect(lesson.experiment.thingsToTry, hasLength(2));
    expect(lesson.exercises, hasLength(2));
    expect(
      lesson.exercises.every((exercise) => exercise.hints.length >= 2),
      isTrue,
    );
  });

  test('Level 4 Module 2 is a complete, enriched lesson', () {
    final module = level4Modules.singleWhere(
      (item) => item.id == 'l4_m2_finding_traversing_nodes',
    );

    expect(module.lessons, hasLength(1));
    final lesson = module.lessons.single;
    expect(lesson.id, 'l4_finding_traversing_nodes');
    expect(availableLessons, contains(lesson));
    expect(lesson.analogy, isNotEmpty);
    expect(lesson.tokenDefinitions.length, greaterThanOrEqualTo(10));
    expect(lesson.mentalModel.steps, hasLength(4));
    expect(lesson.demoLineNotes, hasLength(12));
    expect(lesson.workedExamples, hasLength(2));
    expect(lesson.workedExamples[0].lineNotes, hasLength(5));
    expect(lesson.workedExamples[1].lineNotes, hasLength(8));
    expect(lesson.prediction.options, hasLength(4));
    expect(lesson.experiment.thingsToTry, hasLength(2));
    expect(lesson.exercises, hasLength(2));
    expect(
      lesson.exercises.every((exercise) => exercise.hints.length >= 2),
      isTrue,
    );
  });

  test('Level 4 Module 3 is a complete, enriched lesson', () {
    final module = level4Modules.singleWhere(
      (item) => item.id == 'l4_m3_creating_updating_page',
    );

    expect(module.lessons, hasLength(1));
    final lesson = module.lessons.single;
    expect(lesson.id, 'l4_creating_updating_page');
    expect(availableLessons, contains(lesson));
    expect(lesson.analogy, isNotEmpty);
    expect(lesson.tokenDefinitions.length, greaterThanOrEqualTo(10));
    expect(lesson.mentalModel.steps, hasLength(4));
    expect(lesson.demoLineNotes, hasLength(9));
    expect(lesson.workedExamples, hasLength(2));
    expect(lesson.workedExamples[0].lineNotes, hasLength(10));
    expect(lesson.workedExamples[1].lineNotes, hasLength(7));
    expect(lesson.prediction.options, hasLength(4));
    expect(lesson.experiment.thingsToTry, hasLength(2));
    expect(lesson.exercises, hasLength(2));
    expect(
      lesson.exercises.every((exercise) => exercise.hints.length >= 2),
      isTrue,
    );
  });

  test('Level 4 Module 4 is a complete, enriched lesson', () {
    final module = level4Modules.singleWhere(
      (item) => item.id == 'l4_m4_forms_rendering',
    );

    expect(module.lessons, hasLength(1));
    final lesson = module.lessons.single;
    expect(lesson.id, 'l4_forms_rendering');
    expect(availableLessons, contains(lesson));
    expect(lesson.analogy, isNotEmpty);
    expect(lesson.tokenDefinitions.length, greaterThanOrEqualTo(10));
    expect(lesson.mentalModel.steps, hasLength(4));
    expect(lesson.demoLineNotes, hasLength(8));
    expect(lesson.workedExamples, hasLength(2));
    expect(lesson.workedExamples[0].lineNotes, hasLength(8));
    expect(lesson.workedExamples[1].lineNotes, hasLength(9));
    expect(lesson.prediction.options, hasLength(4));
    expect(lesson.experiment.thingsToTry, hasLength(2));
    expect(lesson.exercises, hasLength(2));
    expect(
      lesson.exercises.every((exercise) => exercise.hints.length >= 2),
      isTrue,
    );
  });

  test('Level 5 Module 1 is a complete, enriched lesson', () {
    final module = level5Modules.singleWhere(
      (item) => item.id == 'l5_m1_event_basics',
    );

    expect(module.lessons, hasLength(1));
    final lesson = module.lessons.single;
    expect(lesson.id, 'l5_event_basics');
    expect(availableLessons, contains(lesson));
    expect(lesson.analogy, isNotEmpty);
    expect(lesson.tokenDefinitions.length, greaterThanOrEqualTo(10));
    expect(lesson.mentalModel.steps, hasLength(4));
    expect(lesson.demoLineNotes, hasLength(7));
    expect(lesson.workedExamples, hasLength(2));
    expect(lesson.workedExamples[0].lineNotes, hasLength(8));
    expect(lesson.workedExamples[1].lineNotes, hasLength(6));
    expect(lesson.prediction.options, hasLength(4));
    expect(lesson.experiment.thingsToTry, hasLength(2));
    expect(lesson.exercises, hasLength(2));
    expect(
      lesson.exercises.every((exercise) => exercise.hints.length >= 2),
      isTrue,
    );
  });

  test('Level 5 Module 2 is a complete, enriched lesson', () {
    final module = level5Modules.singleWhere(
      (item) => item.id == 'l5_m2_event_flow',
    );

    expect(module.lessons, hasLength(1));
    final lesson = module.lessons.single;
    expect(lesson.id, 'l5_event_flow');
    expect(availableLessons, contains(lesson));
    expect(lesson.analogy, isNotEmpty);
    expect(lesson.tokenDefinitions.length, greaterThanOrEqualTo(10));
    expect(lesson.mentalModel.steps, hasLength(4));
    expect(lesson.demoLineNotes, hasLength(6));
    expect(lesson.workedExamples, hasLength(2));
    expect(lesson.workedExamples[0].lineNotes, hasLength(9));
    expect(lesson.workedExamples[1].lineNotes, hasLength(9));
    expect(lesson.prediction.options, hasLength(4));
    expect(lesson.experiment.thingsToTry, hasLength(2));
    expect(lesson.exercises, hasLength(2));
    expect(
      lesson.exercises.every((exercise) => exercise.hints.length >= 2),
      isTrue,
    );
  });

  test('Level 5 Module 3 is a complete, enriched lesson', () {
    final module = level5Modules.singleWhere(
      (item) => item.id == 'l5_m3_delegation_custom_events',
    );

    expect(module.lessons, hasLength(1));
    final lesson = module.lessons.single;
    expect(lesson.id, 'l5_delegation_custom_events');
    expect(availableLessons, contains(lesson));
    expect(lesson.analogy, isNotEmpty);
    expect(lesson.tokenDefinitions.length, greaterThanOrEqualTo(10));
    expect(lesson.mentalModel.steps, hasLength(4));
    expect(lesson.demoLineNotes, hasLength(13));
    expect(lesson.workedExamples, hasLength(2));
    expect(lesson.workedExamples[0].lineNotes, hasLength(16));
    expect(lesson.workedExamples[1].lineNotes, hasLength(9));
    expect(lesson.prediction.options, hasLength(4));
    expect(lesson.experiment.thingsToTry, hasLength(2));
    expect(lesson.exercises, hasLength(2));
    expect(
      lesson.exercises.every((exercise) => exercise.hints.length >= 2),
      isTrue,
    );
  });

  test('Module 2 lessons include the enrichment elements', () {
    final module = level1Modules.singleWhere(
      (item) => item.id == 'l1_m2_bindings_types',
    );

    expect(module.lessons, hasLength(2));
    for (final lesson in module.lessons) {
      expect(lesson.contentVersion, 2, reason: lesson.id);
      expect(lesson.analogy, isNotEmpty, reason: lesson.id);
      expect(lesson.tokenDefinitions, isNotEmpty, reason: lesson.id);
      expect(lesson.mentalModel.steps, hasLength(4), reason: lesson.id);
      expect(lesson.demoLineNotes, isNotEmpty, reason: lesson.id);
      expect(lesson.workedExamples, hasLength(2), reason: lesson.id);
      for (final example in lesson.workedExamples) {
        expect(example.expectedOutput, isNotEmpty, reason: example.title);
        expect(example.lineNotes, isNotEmpty, reason: example.title);
      }
      expect(lesson.prediction.options.length, greaterThanOrEqualTo(2));
      expect(lesson.exercises, isNotEmpty, reason: lesson.id);
      expect(
        lesson.exercises.every((exercise) => exercise.hints.isNotEmpty),
        isTrue,
        reason: lesson.id,
      );
    }
  });

  test('Module 3 lessons include the enrichment elements', () {
    final module = level1Modules.singleWhere(
      (item) => item.id == 'l1_m3_logic_problem_solving',
    );

    expect(module.lessons, hasLength(3));
    for (final lesson in module.lessons) {
      expect(lesson.contentVersion, 2, reason: lesson.id);
      expect(lesson.analogy, isNotEmpty, reason: lesson.id);
      expect(lesson.tokenDefinitions, isNotEmpty, reason: lesson.id);
      expect(lesson.mentalModel.steps, hasLength(4), reason: lesson.id);
      expect(lesson.demoLineNotes.length, greaterThanOrEqualTo(5));
      expect(lesson.workedExamples, hasLength(2), reason: lesson.id);
      for (final example in lesson.workedExamples) {
        expect(example.expectedOutput, isNotEmpty, reason: example.title);
        expect(example.lineNotes, isNotEmpty, reason: example.title);
      }
      expect(lesson.prediction.options.length, greaterThanOrEqualTo(2));
      expect(lesson.exercises, isNotEmpty, reason: lesson.id);
      expect(
        lesson.exercises.any((exercise) => exercise.hints.isNotEmpty),
        isTrue,
        reason: lesson.id,
      );
    }
  });

  test('Module 4 collection lesson includes the enrichment elements', () {
    final module = level1Modules.singleWhere(
      (item) => item.id == 'l1_m4_collections',
    );

    expect(module.lessons, hasLength(1));
    final lesson = module.lessons.single;
    expect(lesson.contentVersion, 2, reason: lesson.id);
    expect(lesson.analogy, isNotEmpty, reason: lesson.id);
    expect(lesson.tokenDefinitions.length, greaterThanOrEqualTo(10));
    expect(lesson.mentalModel.steps, hasLength(4), reason: lesson.id);
    expect(lesson.demoLineNotes.length, greaterThanOrEqualTo(8));
    expect(lesson.workedExamples, hasLength(2), reason: lesson.id);
    for (final example in lesson.workedExamples) {
      expect(example.expectedOutput, isNotEmpty, reason: example.title);
      expect(example.lineNotes, hasLength(5), reason: example.title);
    }
    expect(lesson.prediction.options.length, greaterThanOrEqualTo(2));
    expect(lesson.experiment.thingsToTry, hasLength(2));
    expect(lesson.exercises, hasLength(2));
    expect(
      lesson.exercises.every((exercise) => exercise.hints.length >= 2),
      isTrue,
      reason: lesson.id,
    );
  });

  test('Module 5 data and error lesson includes the enrichment elements', () {
    final module = level1Modules.singleWhere(
      (item) => item.id == 'l1_m5_data_syntax_errors',
    );

    expect(module.lessons, hasLength(1));
    final lesson = module.lessons.single;
    expect(lesson.contentVersion, 2, reason: lesson.id);
    expect(lesson.analogy, isNotEmpty, reason: lesson.id);
    expect(lesson.tokenDefinitions.length, greaterThanOrEqualTo(10));
    expect(lesson.mentalModel.steps, hasLength(4), reason: lesson.id);
    expect(lesson.demoLineNotes.length, greaterThanOrEqualTo(13));
    expect(lesson.workedExamples, hasLength(2), reason: lesson.id);
    for (final example in lesson.workedExamples) {
      expect(example.expectedOutput, isNotEmpty, reason: example.title);
      expect(
        example.lineNotes.length,
        greaterThanOrEqualTo(4),
        reason: example.title,
      );
    }
    expect(lesson.prediction.options.length, greaterThanOrEqualTo(2));
    expect(lesson.experiment.thingsToTry, hasLength(2));
    expect(lesson.exercises, hasLength(2));
    expect(
      lesson.exercises.every((exercise) => exercise.hints.length >= 2),
      isTrue,
      reason: lesson.id,
    );
    expect(
      lesson.exercises.where(
        (exercise) => exercise.type == AssessmentType.codeCompletion,
      ),
      hasLength(1),
    );
  });

  test('prediction and exercise outcomes determine mastery, not opening', () {
    final lesson = level1Lessons.first;
    const calculator = MasteryCalculator();

    final opened = calculator.evaluate(
      lesson: lesson,
      predictionCompleted: false,
      passedByExerciseId: const {},
    );
    expect(opened.status, LessonCompletionStatus.inProgress);

    final predicted = calculator.evaluate(
      lesson: lesson,
      predictionCompleted: true,
      passedByExerciseId: const {},
    );
    expect(predicted.status, LessonCompletionStatus.inProgress);

    final completed = calculator.evaluate(
      lesson: lesson,
      predictionCompleted: true,
      passedByExerciseId: {
        for (final exercise in lesson.exercises) exercise.id: true,
      },
    );
    expect(completed.status, LessonCompletionStatus.completed);
    expect(completed.masteryScore, 1);
  });

  test(
    'multiple choice feedback distinguishes correct and wrong answers',
    () async {
      const exercise = LessonExercise(
        id: 'choice',
        type: AssessmentType.multipleChoice,
        conceptTag: 'strict_equality',
        learningObjective: 'Compare types and values.',
        instructions: 'Choose the correct answer.',
        options: ['true', 'false'],
        correctOptionIndex: 1,
        wrongOptionFeedback: {0: 'Strict equality preserves the types.'},
        explanation: 'The operands have different types.',
      );
      const evaluator = ExerciseEvaluator(_NoopRunner());

      final correct = await evaluator.evaluate(
        exercise: exercise,
        selectedOptionIndex: 1,
      );
      final wrong = await evaluator.evaluate(
        exercise: exercise,
        selectedOptionIndex: 0,
      );

      expect(correct.passed, isTrue);
      expect(correct.feedback, 'The operands have different types.');
      expect(wrong.passed, isFalse);
      expect(wrong.feedback, 'Strict equality preserves the types.');
    },
  );

  test(
    'behavioral code exercises use the runner and require all checks',
    () async {
      const exercise = LessonExercise(
        id: 'behavioral',
        type: AssessmentType.codeCompletion,
        conceptTag: 'return_value',
        learningObjective: 'Return a value.',
        instructions: 'Complete the function.',
        starterCode: 'function answer() {}',
        behavioralTests: [
          BehavioralTestCase(
            description: 'returns 42',
            assertionScript: 'return answer() === 42;',
          ),
        ],
        explanation: 'A caller receives the value returned from a function.',
      );
      final runner = _Runner([
        const BehavioralTestCaseResult(
          description: 'returns 42',
          passed: true,
          detail: 'Passed',
        ),
      ]);

      final result = await ExerciseEvaluator(runner).evaluate(
        exercise: exercise,
        submittedCode: 'function answer() { return 42; }',
      );

      expect(runner.learnerCode, 'function answer() { return 42; }');
      expect(result.passed, isTrue);
      expect(result.score, 1);
      expect(result.testResults.single.passed, isTrue);
    },
  );
}

class _NoopRunner implements BehavioralCodeRunner {
  const _NoopRunner();

  @override
  Future<List<BehavioralTestCaseResult>> runTests({
    required String learnerCode,
    required List<BehavioralTestCase> tests,
    ExercisePage page = const ExercisePage(),
  }) async => const [];
}
