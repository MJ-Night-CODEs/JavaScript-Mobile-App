import 'package:flutter/foundation.dart';

/// Difficulty / curriculum path levels (Section 5).
enum CurriculumLevel {
  level1Foundations(
    1,
    'Level 1: Foundations',
    'Beginner',
    'Syntax, values, memory types, operators, functions, arrays, objects & errors.',
  ),
  level2Mechanics(
    2,
    'Level 2: Internal Mechanics',
    'Intermediate',
    'Execution contexts, call stack, lexical scope, closures, this & prototypes.',
  ),
  level3Async(
    3,
    'Level 3: Asynchronous JavaScript',
    'Intermediate',
    'Event loop, microtasks, macrotasks, Promises, async/await & AbortController.',
  ),
  level4Dom(
    4,
    'Level 4: HTML, CSS & DOM',
    'Intermediate',
    'DOM tree, nodes, selectors, mutations, classList, reflow & repaint.',
  ),
  level5Events(
    5,
    'Level 5: DOM Events',
    'Intermediate',
    'Listeners, event object, capturing/bubbling, delegation & CustomEvent.',
  ),
  level6BrowserApis(
    6,
    'Level 6: Browser APIs',
    'Intermediate',
    'Storage, Fetch, JSON, URL, Observers, Geolocation/Clipboard & Web Workers.',
  ),
  level7Modules(
    7,
    'Level 7: Modules',
    'Advanced',
    'ES Modules, imports/exports, caching, CommonJS & Node built-ins comparison.',
  ),
  level8Frameworks(
    8,
    'Level 8: Libraries & Frameworks',
    'Advanced',
    'Lodash, Day.js, Chart.js, D3/SVG, Alpine.js & plain JS trade-offs.',
  ),
  level9Advanced(
    9,
    'Level 9: Advanced JavaScript',
    'Advanced',
    'Debugging, assertions, profiling, memory leaks, debouncing & XSS security.',
  );

  const CurriculumLevel(
    this.number,
    this.title,
    this.difficultyLabel,
    this.summary,
  );

  final int number;
  final String title;
  final String difficultyLabel;
  final String summary;
}

/// Interactive mental-model visual card embedded in Stage B of a lesson.
@immutable
class MentalModelDiagram {
  const MentalModelDiagram({
    required this.title,
    required this.caption,
    required this.asciiOrSteps,
    required this.connections,
    this.steps = const [],
  });

  final String title;
  final String caption;
  final String asciiOrSteps;
  final String connections;
  final List<String> steps;
}

/// Line-by-line annotation for Stage C (Demonstration).
@immutable
class CodeLineNote {
  const CodeLineNote({required this.lineLabel, required this.explanation});

  final String lineLabel;
  final String explanation;
}

/// A second worked example with an explicit output and explanation.
@immutable
class WorkedExample {
  const WorkedExample({
    required this.title,
    required this.code,
    required this.expectedOutput,
    required this.explanation,
    this.lineNotes = const [],
  });

  final String title;
  final String code;
  final String expectedOutput;
  final String explanation;
  final List<CodeLineNote> lineNotes;
}

/// Stage D: Predict Before Running gate.
@immutable
class PredictionPrompt {
  const PredictionPrompt({
    required this.question,
    required this.code,
    required this.options,
    required this.correctIndex,
    required this.whyItOccurs,
    required this.wrongOptionFeedback,
  });

  final String question;
  final String code;
  final List<String> options;
  final int correctIndex;
  final String whyItOccurs;
  final Map<int, String> wrongOptionFeedback;
}

/// Stage E: Guided sandbox experiment prompt.
@immutable
class ExperimentPrompt {
  const ExperimentPrompt({
    required this.instructions,
    required this.starterHtml,
    required this.starterCss,
    required this.starterJs,
    required this.thingsToTry,
    this.extraFiles = const {},
    this.useModules = false,
  });

  final String instructions;
  final String starterHtml;
  final String starterCss;
  final String starterJs;
  final List<String> thingsToTry;

  /// Additional same-origin JavaScript files served beside `main.js`, keyed by
  /// path (for example `worker.js`). The sandbox CSP only allows scripts from
  /// its own origin, so workers must load from a real file instead of a blob.
  final Map<String, String> extraFiles;

  /// Whether `main.js` runs as an ES module, so it can use `import`, `export`
  /// and top-level `await`. Off by default: earlier lessons show classic
  /// script behaviour, such as a top-level `var` becoming a `window` property.
  final bool useModules;
}

/// "Then vs now": a technique from the 2002-era reference book next to the
/// current approach, with the reasons the practice changed.
///
/// The legacy code is an original paraphrase of the historical pattern, never
/// a copy of the book's listing.
@immutable
class LegacyComparison {
  const LegacyComparison({
    required this.bookChapter,
    required this.legacyCode,
    required this.modernCode,
    required this.whatChanged,
  });

  /// The book chapter that taught the historical technique.
  final String bookChapter;
  final String legacyCode;
  final String modernCode;

  /// Each entry is one concrete reason the modern version is preferred.
  final List<String> whatChanged;
}

/// Supported assessment question/challenge formats (Section 25).
enum AssessmentType {
  multipleChoice,
  predictOutput,
  codeCompletion,
  findTheError,
  codeModification,
  debugging,
  conceptExplanation;

  String get label => switch (this) {
    AssessmentType.multipleChoice => 'Multiple Choice',
    AssessmentType.predictOutput => 'Predict Output',
    AssessmentType.codeCompletion => 'Code Completion',
    AssessmentType.findTheError => 'Find the Error',
    AssessmentType.codeModification => 'Code Modification',
    AssessmentType.debugging => 'Debugging Challenge',
    AssessmentType.conceptExplanation => 'Concept Explanation (Self-Check)',
  };

  bool get isCodeBehavioral =>
      this == AssessmentType.codeCompletion ||
      this == AssessmentType.codeModification ||
      this == AssessmentType.debugging;
}

/// Behavioral JavaScript test executed inside the sandbox to verify learner code
/// without keyword matching.
@immutable
class BehavioralTestCase {
  const BehavioralTestCase({
    required this.description,
    required this.assertionScript,
  });

  final String description;

  /// JS snippet returning `{ passed: boolean, detail: string }` or throwing on failure.
  /// Runs in the same scope after learner's starter/submitted code.
  final String assertionScript;
}

/// A single assessment item inside Stage G of a lesson.
@immutable
/// The page a code exercise's checks run in.
@immutable
class ExercisePage {
  const ExercisePage({
    this.html = '<div id="app"></div>',
    this.files = const {},
    this.useModules = false,
  });

  /// The page body. It may load bundled libraries, such as
  /// `<script src="vendor/lodash.js"></script>`, before the learner's code.
  final String html;

  /// Extra files beside the learner's code, by path, such as modules for
  /// the learner to import.
  final Map<String, String> files;

  /// Runs the learner's code as an ES module, so it can use import.
  final bool useModules;
}

class LessonExercise {
  const LessonExercise({
    required this.id,
    required this.type,
    required this.conceptTag,
    required this.learningObjective,
    required this.instructions,
    this.codeSnippet = '',
    this.starterCode = '',
    this.options = const [],
    this.correctOptionIndex,
    this.wrongOptionFeedback = const {},
    this.behavioralTests = const [],
    this.hints = const [],
    this.referenceSolution = '',
    this.explanation = '',
    this.selfCheckCriteria = const [],
    this.page = const ExercisePage(),
  });

  final String id;
  final AssessmentType type;
  final String conceptTag;
  final String learningObjective;
  final String instructions;
  final String codeSnippet;
  final String starterCode;
  final List<String> options;
  final int? correctOptionIndex;
  final Map<int, String> wrongOptionFeedback;
  final List<BehavioralTestCase> behavioralTests;
  final List<String> hints;
  final String referenceSolution;
  final String explanation;
  final List<String> selfCheckCriteria;

  /// Where a code exercise's checks run.
  final ExercisePage page;
}

/// Complete 7-stage First-Principles lesson (Section 4 & 18).
@immutable
class Lesson {
  const Lesson({
    required this.id,
    required this.contentVersion,
    required this.level,
    required this.moduleId,
    required this.moduleTitle,
    required this.orderIndex,
    required this.title,
    required this.subtitle,
    required this.estimatedMinutes,
    required this.keyTerms,
    required this.introduction,
    required this.problemSolved,
    required this.whyJsNeedsIt,
    required this.commonMisunderstandings,
    required this.mentalModel,
    required this.demoCode,
    required this.demoLineNotes,
    required this.demoExpectedOutput,
    required this.demoWhyItOccurs,
    required this.prediction,
    required this.experiment,
    required this.explanationSummary,
    required this.underlyingRule,
    required this.howToApplyElsewhere,
    required this.exercises,
    this.prerequisiteLessonIds = const [],
    this.analogy,
    this.workedExamples = const [],
    this.tokenDefinitions = const {},
    this.legacyComparison,
  });

  /// Permanent stable ID so content updates preserve learner progress (Section 18).
  final String id;
  final int contentVersion;
  final CurriculumLevel level;
  final String moduleId;
  final String moduleTitle;
  final int orderIndex;
  final String title;
  final String subtitle;
  final int estimatedMinutes;

  // A. Introduction
  final Map<String, String> keyTerms;
  final String introduction;
  final String problemSolved;
  final String whyJsNeedsIt;
  final List<String> commonMisunderstandings;

  // B. Mental Model
  final MentalModelDiagram mentalModel;

  // C. Demonstration
  final String demoCode;
  final List<CodeLineNote> demoLineNotes;
  final String demoExpectedOutput;
  final String demoWhyItOccurs;

  // D. Predict Before Running
  final PredictionPrompt prediction;

  // E. Experiment & Break Things
  final ExperimentPrompt experiment;

  // F. Explanation
  final String explanationSummary;
  final String underlyingRule;
  final String howToApplyElsewhere;

  // G. Assessment
  final List<LessonExercise> exercises;
  final List<String> prerequisiteLessonIds;
  final String? analogy;
  final List<WorkedExample> workedExamples;

  /// Meanings shown when a learner taps a recognized word in a code block.
  /// Values should include the token's role (keyword, method, variable, etc.).
  final Map<String, String> tokenDefinitions;

  /// Optional "Then vs now" comparison with the reference book's era.
  final LegacyComparison? legacyComparison;
}

/// Curriculum module grouping ordered lessons under a [CurriculumLevel].
@immutable
class CurriculumModule {
  const CurriculumModule({
    required this.id,
    required this.level,
    required this.title,
    required this.description,
    required this.lessons,
  });

  final String id;
  final CurriculumLevel level;
  final String title;
  final String description;
  final List<Lesson> lessons;
}
