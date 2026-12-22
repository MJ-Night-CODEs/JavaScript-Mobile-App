import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/learning_repository.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/code_block.dart';
import '../../../core/widgets/lab_ui.dart';
import '../../../core/widgets/glass_panel.dart';
import '../../../core/widgets/prose_text.dart';
import '../../sandbox/application/sandbox_watchdog_controller.dart';
import '../../inside_js/data/machine_traces.dart';
import '../../inside_js/domain/machine_trace.dart';
import '../../inside_js/presentation/trace_page.dart';
import '../application/exercise_evaluator.dart';
import '../application/experiment_project.dart';
import '../domain/curriculum_models.dart';
import '../domain/mastery_calculator.dart';

class LessonScreen extends ConsumerStatefulWidget {
  const LessonScreen({super.key, required this.lesson});

  final Lesson lesson;

  @override
  ConsumerState<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends ConsumerState<LessonScreen> {
  static const _stageNames = [
    'Introduction',
    'Mental model',
    'Demonstration',
    'Predict',
    'Experiment',
    'Explanation',
    'Assessment',
  ];

  LessonProgressRecord? _progress;
  List<AssessmentAttemptRecord> _attempts = [];
  int _stage = 0;
  final _stageKeys = [for (final _ in _stageNames) GlobalKey()];
  int? _predictionSelection;
  bool _predictionChecked = false;
  bool _loading = true;
  bool _saving = false;
  String? _error;
  String? _sandboxMessage;

  Lesson get lesson => widget.lesson;

  @override
  void initState() {
    super.initState();
    _loadLessonState();
  }

  Future<void> _loadLessonState() async {
    try {
      final repository = ref.read(learningRepositoryProvider);
      final progressRecords = await repository.fetchAllLessonProgress();
      final attempts = await repository.fetchAssessmentAttempts(
        lessonId: lesson.id,
      );
      final predictionAttempt = attempts
          .where((attempt) => attempt.assessmentId == '${lesson.id}:prediction')
          .firstOrNull;
      final savedPrediction = int.tryParse(
        predictionAttempt?.submittedAnswer ?? '',
      );
      final found = progressRecords.where((p) => p.lessonId == lesson.id);
      var progress = found.isEmpty ? null : found.first;
      if (progress == null) {
        progress = LessonProgressRecord(
          lessonId: lesson.id,
          contentVersion: lesson.contentVersion,
          level: lesson.level.number,
          moduleId: lesson.moduleId,
          status: LessonCompletionStatus.inProgress,
          masteryScore: 0.15,
          predictionCompleted: false,
          lastOpenedAt: DateTime.now(),
        );
        await repository.upsertLessonProgress(progress);
      } else {
        progress = LessonProgressRecord(
          lessonId: progress.lessonId,
          contentVersion: lesson.contentVersion,
          level: lesson.level.number,
          moduleId: lesson.moduleId,
          status: progress.status == LessonCompletionStatus.notStarted
              ? LessonCompletionStatus.inProgress
              : progress.status,
          masteryScore: progress.masteryScore,
          predictionCompleted: progress.predictionCompleted,
          lastOpenedAt: DateTime.now(),
          completedAt: progress.completedAt,
        );
        await repository.upsertLessonProgress(progress);
      }
      if (!mounted) return;
      setState(() {
        _progress = progress;
        _attempts = attempts;
        _predictionSelection = savedPrediction;
        _predictionChecked = savedPrediction != null;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not open this lesson: $error';
        _loading = false;
      });
    }
  }

  Map<String, bool> get _passedByExercise {
    final latest = <String, AssessmentAttemptRecord>{};
    for (final attempt in _attempts) {
      latest.putIfAbsent(attempt.assessmentId, () => attempt);
    }
    return {
      for (final exercise in lesson.exercises)
        exercise.id: latest['${lesson.id}:${exercise.id}']?.passed ?? false,
    };
  }

  Future<void> _saveProgress({required bool predictionCompleted}) async {
    if (_progress == null) return;
    final calculated = const MasteryCalculator().evaluate(
      lesson: lesson,
      predictionCompleted: predictionCompleted,
      passedByExerciseId: _passedByExercise,
    );
    final wasCompleted = _progress!.status == LessonCompletionStatus.completed;
    final completed =
        wasCompleted || calculated.status == LessonCompletionStatus.completed;
    final next = LessonProgressRecord(
      lessonId: lesson.id,
      contentVersion: lesson.contentVersion,
      level: lesson.level.number,
      moduleId: lesson.moduleId,
      status: completed
          ? LessonCompletionStatus.completed
          : LessonCompletionStatus.inProgress,
      masteryScore: calculated.masteryScore,
      predictionCompleted: predictionCompleted,
      lastOpenedAt: DateTime.now(),
      completedAt: completed
          ? (_progress!.completedAt ?? DateTime.now())
          : null,
    );
    await ref.read(learningRepositoryProvider).upsertLessonProgress(next);
    if (!wasCompleted && completed) {
      await ref
          .read(learningRepositoryProvider)
          .logActivity(
            ActivityLogRecord(
              id: 'lesson_${lesson.id}_${DateTime.now().microsecondsSinceEpoch}',
              activityType: 'lesson_completed',
              targetId: lesson.id,
              title: 'Completed: ${lesson.title}',
              detail: 'Mastery ${(next.masteryScore * 100).round()}%',
              createdAt: DateTime.now(),
            ),
          );
    }
    if (mounted) setState(() => _progress = next);
  }

  Future<void> _checkPrediction() async {
    if (_predictionSelection == null || _saving) return;
    setState(() => _saving = true);
    try {
      final now = DateTime.now();
      final selected = _predictionSelection!;
      final predictionAttempt = AssessmentAttemptRecord(
        id: '${lesson.id}_prediction_${now.microsecondsSinceEpoch}',
        assessmentId: '${lesson.id}:prediction',
        lessonId: lesson.id,
        conceptTag: 'prediction',
        attemptType: 'prediction',
        passed: selected == lesson.prediction.correctIndex,
        score: selected == lesson.prediction.correctIndex ? 1 : 0,
        hintsUsed: 0,
        submittedAnswer: selected.toString(),
        createdAt: now,
      );
      final repository = ref.read(learningRepositoryProvider);
      await repository.saveAssessmentAttempt(predictionAttempt);
      final attempts = await repository.fetchAssessmentAttempts(
        lessonId: lesson.id,
      );
      if (mounted) setState(() => _attempts = attempts);
      await _saveProgress(predictionCompleted: true);
      if (mounted) {
        setState(() {
          _predictionChecked = true;
          _saving = false;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _error = 'Your prediction could not be saved: $error';
          _saving = false;
        });
      }
    }
  }

  Future<void> _saveAssessment(
    LessonExercise exercise,
    ExerciseEvaluationResult result,
    String answer,
    int hintsUsed,
  ) async {
    final now = DateTime.now();
    final record = AssessmentAttemptRecord(
      id: '${exercise.id}_${now.microsecondsSinceEpoch}',
      assessmentId: '${lesson.id}:${exercise.id}',
      lessonId: lesson.id,
      conceptTag: exercise.conceptTag,
      attemptType: exercise.type.name,
      passed: result.passed,
      score: result.score,
      hintsUsed: hintsUsed,
      submittedAnswer: answer,
      createdAt: now,
    );
    setState(() => _saving = true);
    try {
      final repository = ref.read(learningRepositoryProvider);
      await repository.saveAssessmentAttempt(record);
      final attempts = await repository.fetchAssessmentAttempts(
        lessonId: lesson.id,
      );
      if (!mounted) return;
      setState(() => _attempts = attempts);
      await _saveProgress(
        predictionCompleted: _progress?.predictionCompleted ?? false,
      );
    } catch (error) {
      if (mounted) {
        setState(() => _error = 'Attempt could not be saved: $error');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _runExperiment() async {
    setState(() => _sandboxMessage = 'Preparing the lesson example…');
    try {
      final attached = await ref
          .read(sandboxWatchdogProvider.notifier)
          .waitUntilAttached();
      if (!mounted) return;
      if (!attached) {
        setState(() {
          _sandboxMessage = 'Open the JS Compiler once to attach its WebView, then return and try again.';
        });
        return;
      }
      final project = experimentProject(lesson);
      final started = await ref
          .read(sandboxWatchdogProvider.notifier)
          .runProject(project);
      if (!started) {
        throw StateError(
          'The sandbox WebView is not ready. Open the JS Compiler, wait for it to initialize, then try again.',
        );
      }
      if (mounted) {
        setState(() {
          _sandboxMessage = 'Example sent to the sandbox. Open the JS Compiler, Preview tab, to see the page; tap Edit here to change it.';
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() => _sandboxMessage = 'Could not run example: $error');
      }
    }
  }

  void _moveStage(int direction) {
    if (direction > 0 && _stage == 3 && !_predictionChecked) return;
    _goToStage((_stage + direction).clamp(0, 6));
  }

  /// Shows a stage and glides the row of steps so its chip stays in view.
  void _goToStage(int stage) {
    setState(() => _stage = stage);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final chip = _stageKeys[stage].currentContext;
      if (!mounted || chip == null) return;
      Scrollable.ensureVisible(
        chip,
        alignment: 0.5,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_error != null && _progress == null) {
      return Scaffold(
        appBar: AppBar(
          flexibleSpace: labHeaderBackground,
          title: Text(lesson.title),
        ),
        body: AmbientBackground(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(_error!),
            ),
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(lesson.title),
        flexibleSpace: const DecoratedBox(
          decoration: BoxDecoration(gradient: LabColors.headerGradient),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              // The number alone, so the lesson's title keeps its room.
              child: Semantics(
                label:
                    '${((_progress?.masteryScore ?? 0) * 100).round()}% mastery',
                excludeSemantics: true,
                child: LabPill(
                  label: '${((_progress?.masteryScore ?? 0) * 100).round()}%',
                  icon: Icons.star_rounded,
                  background: Colors.white.withValues(alpha: 0.1),
                  foreground: LabColors.mint,
                ),
              ),
            ),
          ),
        ],
      ),
      body: AmbientBackground(
        child: SafeArea(
          child: Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    for (var i = 0; i < _stageNames.length; i++)
                      Padding(
                        key: _stageKeys[i],
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ChoiceChip(
                          label: Text('${i + 1}. ${_stageNames[i]}'),
                          selected: _stage == i,
                          onSelected: (selected) {
                            if (!selected || (i > 3 && !_predictionChecked)) {
                              return;
                            }
                            _goToStage(i);
                          },
                        ),
                      ),
                  ],
                ),
              ),
              // On the page rather than against the app bar, whose colour the
              // filled part shares in light mode.
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: LinearProgressIndicator(
                  key: const ValueKey('lesson-progress'),
                  value: (_stage + 1) / _stageNames.length,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(3),
                  semanticsLabel: 'Lesson progress',
                ),
              ),
              if (_error != null)
                MaterialBanner(
                  content: Text(_error!),
                  actions: [
                    TextButton(
                      onPressed: () => setState(() => _error = null),
                      child: const Text('Dismiss'),
                    ),
                  ],
                ),
              Expanded(
                child: ListView(
                  key: PageStorageKey('lesson-${lesson.id}-stage-$_stage'),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                  children: [_buildStage(colors)],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: SizedBox(
                  width: double.infinity,
                  // Wraps onto a second line when large text needs the room.
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _stage == 0 ? null : () => _moveStage(-1),
                        icon: const Icon(Icons.arrow_back),
                        label: const Text('Back'),
                      ),
                      if (_stage == 3 && !_predictionChecked)
                        GradientButton(
                          onPressed: _predictionSelection == null || _saving
                              ? null
                              : _checkPrediction,
                          icon: Icons.visibility_outlined,
                          trailing: false,
                          compact: true,
                          label: _saving ? 'Saving…' : 'Check prediction',
                        )
                      else if (_stage < _stageNames.length - 1)
                        GradientButton(
                          onPressed: () => _moveStage(1),
                          icon: null,
                          compact: true,
                          label: 'Continue',
                        )
                      else
                        Text(
                          '${_passedByExercise.values.where((passed) => passed).length} of ${lesson.exercises.length} exercises passed',
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStage(ColorScheme colors) {
    final semantics = AppTheme.semanticsOf(context);
    switch (_stage) {
      case 0:
        return _StageCard(
          eyebrow: 'INTRODUCTION',
          title: lesson.title,
          subtitle: lesson.subtitle,
          children: [
            ProseText(lesson.introduction),
            if (lesson.analogy != null)
              _Callout(
                icon: Icons.lightbulb_outline,
                label: 'Analogy',
                accent: semantics.info,
                text: lesson.analogy!,
              ),
            _LabeledText(
              title: 'The problem it solves',
              text: lesson.problemSolved,
            ),
            _LabeledText(
              title: 'Why JavaScript needs this',
              text: lesson.whyJsNeedsIt,
            ),
            const _SectionTitle('Key terms'),
            for (final term in lesson.keyTerms.entries)
              _KeyTerm(term: term.key, meaning: term.value),
            const _SectionTitle('Common misunderstandings'),
            _Misunderstandings(
              key: const ValueKey('misunderstandings'),
              ideas: lesson.commonMisunderstandings,
            ),
          ],
        );
      case 1:
        return _StageCard(
          eyebrow: 'MENTAL MODEL',
          title: lesson.mentalModel.title,
          subtitle: lesson.mentalModel.caption,
          children: [
            if (lesson.mentalModel.steps.isNotEmpty)
              _StepDiagram(
                key: ValueKey('${lesson.id}-mental-model'),
                steps: lesson.mentalModel.steps,
              )
            else
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SelectableText(
                  lesson.mentalModel.asciiOrSteps,
                  style: const TextStyle(fontFamily: 'monospace', height: 1.5),
                ),
              ),
            _LabeledText(
              title: 'How it connects',
              text: lesson.mentalModel.connections,
            ),
            if (traceForLesson(lesson.id) case final trace?)
              _WatchItRun(trace: trace),
          ],
        );
      case 2:
        return _StageCard(
          eyebrow: 'DEMONSTRATION',
          title: 'Read the example before running it',
          children: [
            _Callout(
              icon: Icons.touch_app_outlined,
              label: 'Explore the code',
              accent: semantics.info,
              text: 'Tap an underlined word to see its role and meaning.',
            ),
            CodeBlock(
              code: lesson.demoCode,
              tokenDefinitions: lesson.tokenDefinitions,
            ),
            for (final note in lesson.demoLineNotes)
              _LabeledText(title: note.lineLabel, text: note.explanation),
            ExpansionTile(
              key: PageStorageKey<String>('lesson-${lesson.id}-demo-output'),
              leading: const Icon(Icons.check_circle_outline),
              title: const Text('Show expected output'),
              children: [
                CodeBlock(code: lesson.demoExpectedOutput, isOutput: true),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: ProseText(lesson.demoWhyItOccurs),
                ),
              ],
            ),
            for (var i = 0; i < lesson.workedExamples.length; i++)
              ExpansionTile(
                key: PageStorageKey<String>(
                  'lesson-${lesson.id}-worked-example-$i',
                ),
                leading: const Icon(Icons.menu_book_outlined),
                title: ProseText(lesson.workedExamples[i].title),
                children: [
                  CodeBlock(
                    code: lesson.workedExamples[i].code,
                    tokenDefinitions: lesson.tokenDefinitions,
                  ),
                  for (final note in lesson.workedExamples[i].lineNotes)
                    _LabeledText(title: note.lineLabel, text: note.explanation),
                  const ListTile(
                    leading: Icon(Icons.check_circle_outline),
                    title: Text('Expected output'),
                  ),
                  CodeBlock(
                    code: lesson.workedExamples[i].expectedOutput,
                    allowTokenTaps: false,
                    isOutput: true,
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: ProseText(lesson.workedExamples[i].explanation),
                  ),
                ],
              ),
          ],
        );
      case 3:
        return _StageCard(
          eyebrow: 'PREDICT BEFORE RUNNING',
          title: lesson.prediction.question,
          children: [
            _Callout(
              icon: Icons.visibility_outlined,
              label: 'Make your prediction',
              accent: semantics.info,
              text: 'Pause and choose what you think will happen first.',
            ),
            CodeBlock(
              code: lesson.prediction.code,
              tokenDefinitions: lesson.tokenDefinitions,
            ),
            RadioGroup<int>(
              groupValue: _predictionSelection,
              onChanged: (value) {
                if (!_predictionChecked) {
                  setState(() => _predictionSelection = value);
                }
              },
              child: Column(
                children: [
                  for (var i = 0; i < lesson.prediction.options.length; i++)
                    ChoiceTile<int>(
                      value: i,
                      title: ProseText(lesson.prediction.options[i]),
                    ),
                ],
              ),
            ),
            if (_predictionChecked) ...[
              _Callout(
                icon: _predictionSelection == lesson.prediction.correctIndex
                    ? Icons.check_circle_outline
                    : Icons.error_outline,
                label: _predictionSelection == lesson.prediction.correctIndex
                    ? 'Correct'
                    : 'Not quite',
                accent: _predictionSelection == lesson.prediction.correctIndex
                    ? semantics.success
                    : colors.error,
                text: _predictionSelection == lesson.prediction.correctIndex
                    ? lesson.prediction.whyItOccurs
                    : lesson
                              .prediction
                              .wrongOptionFeedback[_predictionSelection] ??
                          lesson.prediction.whyItOccurs,
              ),
            ] else
              const Text('Choose an answer, then check your prediction below.'),
          ],
        );
      case 4:
        return _StageCard(
          eyebrow: 'EXPERIMENT AND BREAK THINGS',
          title: lesson.experiment.instructions,
          children: [
            Text('HTML'),
            CodeBlock(code: lesson.experiment.starterHtml),
            Text('CSS'),
            CodeBlock(code: lesson.experiment.starterCss),
            Text('JavaScript'),
            CodeBlock(
              code: lesson.experiment.starterJs,
              tokenDefinitions: lesson.tokenDefinitions,
            ),
            for (final extra in lesson.experiment.extraFiles.entries) ...[
              Text(extra.key),
              CodeBlock(
                code: extra.value,
                tokenDefinitions: lesson.tokenDefinitions,
              ),
            ],
            for (var i = 0; i < lesson.experiment.thingsToTry.length; i++)
              ListTile(
                leading: CircleAvatar(child: Text('${i + 1}')),
                title: ProseText(lesson.experiment.thingsToTry[i]),
              ),
            FilledButton.icon(
              onPressed: _runExperiment,
              icon: const Icon(Icons.play_arrow),
              label: const Text('Run example in sandbox'),
            ),
            if (_sandboxMessage != null) ...[
              const SizedBox(height: 8),
              Text(_sandboxMessage!),
            ],
          ],
        );
      case 5:
        return _StageCard(
          eyebrow: 'EXPLANATION',
          title: 'Explain what happened',
          children: [
            _LabeledText(title: 'In short', text: lesson.explanationSummary),
            _LabeledText(
              title: 'The JavaScript rule',
              text: lesson.underlyingRule,
            ),
            _LabeledText(
              title: 'Apply it elsewhere',
              text: lesson.howToApplyElsewhere,
            ),
            if (lesson.legacyComparison case final comparison?) ...[
              const SizedBox(height: 8),
              _ThenVsNowCard(
                key: PageStorageKey<String>('then-vs-now-${lesson.id}'),
                comparison: comparison,
                tokenDefinitions: lesson.tokenDefinitions,
              ),
            ],
          ],
        );
      case 6:
        return _StageCard(
          eyebrow: 'ASSESSMENT',
          title: 'Show what you understand',
          subtitle: 'Hints come before solutions. Your attempts are saved on this device.',
          children: [
            for (var i = 0; i < lesson.exercises.length; i++) ...[
              if (i > 0) const Divider(height: 32),
              _ExerciseCard(
                key: ValueKey(lesson.exercises[i].id),
                exercise: lesson.exercises[i],
                previousAttempts: _attempts
                    .where(
                      (a) =>
                          a.assessmentId ==
                          '${lesson.id}:${lesson.exercises[i].id}',
                    )
                    .length,
                onSubmit: (result, answer, hintsUsed) => _saveAssessment(
                  lesson.exercises[i],
                  result,
                  answer,
                  hintsUsed,
                ),
              ),
            ],
          ],
        );
    }
    return const SizedBox.shrink();
  }
}

typedef _SubmitExercise = Future<void> Function(
  ExerciseEvaluationResult result,
  String answer,
  int hintsUsed,
);

class _ExerciseCard extends ConsumerStatefulWidget {
  const _ExerciseCard({
    super.key,
    required this.exercise,
    required this.previousAttempts,
    required this.onSubmit,
  });

  final LessonExercise exercise;
  final int previousAttempts;
  final _SubmitExercise onSubmit;

  @override
  ConsumerState<_ExerciseCard> createState() => _ExerciseCardState();
}

class _ExerciseCardState extends ConsumerState<_ExerciseCard> {
  int? _selectedOption;
  final _codeController = TextEditingController();
  final Set<int> _checkedCriteria = {};
  ExerciseEvaluationResult? _result;
  int _hintsRevealed = 0;
  bool _solutionRevealed = false;
  bool _submitting = false;

  LessonExercise get exercise => widget.exercise;

  @override
  void initState() {
    super.initState();
    _codeController.text = exercise.starterCode;
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    setState(() => _submitting = true);
    final runner = ref.read(behavioralCodeRunnerProvider);
    final evaluator = ExerciseEvaluator(runner);
    final selfCheck =
        exercise.type == AssessmentType.conceptExplanation &&
        _solutionRevealed &&
        _checkedCriteria.length == exercise.selfCheckCriteria.length;
    final result = await evaluator.evaluate(
      exercise: exercise,
      selectedOptionIndex: _selectedOption,
      submittedCode: _codeController.text,
      selfCheckConfirmed: selfCheck,
    );
    final answer = switch (exercise.type) {
      AssessmentType.multipleChoice ||
      AssessmentType.predictOutput ||
      AssessmentType.findTheError => _selectedOption?.toString() ?? '',
      AssessmentType.codeCompletion ||
      AssessmentType.codeModification ||
      AssessmentType.debugging => _codeController.text,
      AssessmentType.conceptExplanation =>
        'model_revealed=$_solutionRevealed;criteria=${_checkedCriteria.length}/${exercise.selfCheckCriteria.length}',
    };
    if (!mounted) return;
    setState(() {
      _result = result;
      _submitting = false;
    });
    await widget.onSubmit(result, answer, _hintsRevealed);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(exercise.type.label, style: textTheme.labelLarge),
        const SizedBox(height: 4),
        ProseText(exercise.learningObjective, style: textTheme.titleSmall),
        const SizedBox(height: 8),
        ProseText(exercise.instructions),
        if (exercise.codeSnippet.isNotEmpty) ...[
          const SizedBox(height: 8),
          CodeBlock(code: exercise.codeSnippet),
        ],
        // Files and markup the checks run with, so nothing is hidden.
        if (exercise.page.html != const ExercisePage().html) ...[
          const SizedBox(height: 12),
          Text('The page', style: textTheme.labelLarge),
          const SizedBox(height: 4),
          CodeBlock(code: exercise.page.html),
        ],
        for (final MapEntry(key: path, value: content)
            in exercise.page.files.entries) ...[
          const SizedBox(height: 12),
          Text('$path (already written)', style: textTheme.labelLarge),
          const SizedBox(height: 4),
          CodeBlock(code: content),
        ],
        if (exercise.page.useModules) ...[
          const SizedBox(height: 8),
          ProseText(
            'Your code runs as main.js, an ES module, so it can use import.',
            style: textTheme.bodySmall,
          ),
        ],
        if (exercise.options.isNotEmpty) ...[
          const SizedBox(height: 8),
          RadioGroup<int>(
            groupValue: _selectedOption,
            onChanged: (value) => setState(() => _selectedOption = value),
            child: Column(
              children: [
                for (var i = 0; i < exercise.options.length; i++)
                  ChoiceTile<int>(
                    value: i,
                    title: ProseText(exercise.options[i]),
                  ),
              ],
            ),
          ),
        ],
        if (exercise.type.isCodeBehavioral) ...[
          const SizedBox(height: 8),
          TextField(
            controller: _codeController,
            minLines: 6,
            maxLines: 14,
            autocorrect: false,
            enableSuggestions: false,
            keyboardType: TextInputType.multiline,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 14),
            decoration: const InputDecoration(
              labelText: 'Your JavaScript solution',
              border: OutlineInputBorder(),
              alignLabelWithHint: true,
            ),
          ),
        ],
        if (exercise.type == AssessmentType.conceptExplanation) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => setState(() => _solutionRevealed = true),
            icon: const Icon(Icons.menu_book_outlined),
            label: Text(
              _solutionRevealed ? 'Model answer shown' : 'Show model answer',
            ),
          ),
          if (_solutionRevealed) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: ProseText(exercise.referenceSolution),
              ),
            ),
            for (var i = 0; i < exercise.selfCheckCriteria.length; i++)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _checkedCriteria.contains(i),
                title: ProseText(exercise.selfCheckCriteria[i]),
                onChanged: (value) => setState(() {
                  if (value == true) {
                    _checkedCriteria.add(i);
                  } else {
                    _checkedCriteria.remove(i);
                  }
                }),
              ),
          ],
        ],
        if (exercise.hints.isNotEmpty) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _hintsRevealed >= exercise.hints.length
                ? null
                : () => setState(() => _hintsRevealed++),
            icon: const Icon(Icons.lightbulb_outline),
            label: Text(
              _hintsRevealed >= exercise.hints.length
                  ? 'All hints shown'
                  : 'Show hint ${_hintsRevealed + 1} of ${exercise.hints.length}',
            ),
          ),
          for (var i = 0; i < _hintsRevealed; i++)
            ListTile(
              dense: true,
              leading: const Icon(Icons.lightbulb_outline),
              title: ProseText(exercise.hints[i]),
            ),
        ],
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: _submitting ? null : _submit,
          icon: _submitting
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.check),
          label: Text(_submitting ? 'Checking…' : 'Check answer'),
        ),
        if (_result != null) ...[
          const SizedBox(height: 8),
          Card(
            color: _result!.passed
                ? Theme.of(context).colorScheme.tertiaryContainer
                : Theme.of(context).colorScheme.surfaceContainerHighest,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ProseText(_result!.feedback),
                  for (final test in _result!.testResults)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        test.passed ? Icons.check_circle : Icons.error_outline,
                      ),
                      title: ProseText(test.description),
                      subtitle: ProseText(test.detail),
                    ),
                  if (_result!.isSelfCheck &&
                      exercise.referenceSolution.isNotEmpty)
                    ExpansionTile(
                      key: PageStorageKey<String>(
                        'exercise-${exercise.id}-model-answer',
                      ),
                      title: const Text('Compare with the model answer'),
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: ProseText(exercise.referenceSolution),
                        ),
                      ],
                    ),
                  if (exercise.referenceSolution.isNotEmpty &&
                      exercise.type != AssessmentType.conceptExplanation)
                    ExpansionTile(
                      key: PageStorageKey<String>(
                        'exercise-${exercise.id}-reference-solution',
                      ),
                      title: const Text('Show one possible solution'),
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: CodeBlock(code: exercise.referenceSolution),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
          if (widget.previousAttempts > 0)
            Text('Earlier saved attempts: ${widget.previousAttempts}'),
        ],
      ],
    );
  }
}

class _StageCard extends StatelessWidget {
  const _StageCard({
    required this.eyebrow,
    required this.title,
    required this.children,
    this.subtitle,
  });

  final String eyebrow;
  final String title;
  final String? subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reading = AppTheme.readingStyle(context);
    return DefaultTextStyle.merge(
      style: reading,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            eyebrow,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            decoration: BoxDecoration(
              gradient: LabColors.heroGradient,
              borderRadius: BorderRadius.circular(AppTheme.cardRadius),
              border: Border.all(color: LabColors.mint.withValues(alpha: 0.35)),
            ),
            child: ProseText(
              title,
              textAlign: TextAlign.center,
              style: // A long question reads better a size down than in five lines
                  // of display type.
                  (title.length > 60
                          ? theme.textTheme.titleLarge
                          : theme.textTheme.headlineSmall)
                      ?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontFamily: AppTheme.readingFont,
                      ),
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 10),
            ProseText(
              subtitle!,
              style: reading.copyWith(
                fontStyle: FontStyle.italic,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class _LabeledText extends StatelessWidget {
  const _LabeledText({required this.title, required this.text});

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: _sectionTitleStyle(context)),
          const SizedBox(height: 4),
          ProseText(text, style: AppTheme.readingStyle(context)),
        ],
      ),
    );
  }
}

TextStyle? _sectionTitleStyle(BuildContext context) {
  final theme = Theme.of(context);
  return theme.textTheme.titleMedium?.copyWith(
    color: theme.colorScheme.primary,
    fontWeight: FontWeight.w700,
    fontFamily: AppTheme.readingFont,
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 8),
    child: Text(text, style: _sectionTitleStyle(context)),
  );
}

class _KeyTerm extends StatelessWidget {
  const _KeyTerm({required this.term, required this.meaning});

  final String term;
  final String meaning;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProseText(
            term,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          ProseText(
            meaning,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

/// The lesson's misunderstandings as one quiet card. The section title says
/// what they are, so the rows carry only a small warning icon.
class _Misunderstandings extends StatelessWidget {
  const _Misunderstandings({super.key, required this.ideas});

  final List<String> ideas;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          for (var i = 0; i < ideas.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                indent: 48,
                endIndent: 16,
                color: colors.outlineVariant,
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: _IconRow(
                icon: Icons.warning_amber_rounded,
                iconColor: AppTheme.semanticsOf(context).warning,
                child: ProseText(
                  ideas[i],
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurface,
                    height: 1.5,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A short note inside a lesson. The accent colours only the icon and a faint
/// tint, so notes stay easy to read and look alike in light and dark.
class _Callout extends StatelessWidget {
  const _Callout({
    required this.icon,
    required this.label,
    required this.accent,
    required this.text,
  });

  final IconData icon;
  final String label;
  final Color accent;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Color.alphaBlend(accent.withValues(alpha: 0.08), colors.surface),
        borderRadius: BorderRadius.circular(12),
      ),
      child: _IconRow(
        icon: icon,
        iconColor: accent,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.titleSmall?.copyWith(
                color: colors.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            ProseText(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurface,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IconRow extends StatelessWidget {
  const _IconRow({
    required this.icon,
    required this.iconColor,
    required this.child,
  });

  final IconData icon;
  final Color iconColor;
  final Widget child;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, size: 20, color: iconColor),
      const SizedBox(width: 12),
      Expanded(child: child),
    ],
  );
}

/// Interactive "Then vs now" card contrasting the reference book's 2002-era
/// technique with current practice. The learner flips between eras and then
/// reveals why each change was made.
class _ThenVsNowCard extends StatefulWidget {
  const _ThenVsNowCard({
    super.key,
    required this.comparison,
    required this.tokenDefinitions,
  });

  final LegacyComparison comparison;
  final Map<String, String> tokenDefinitions;

  @override
  State<_ThenVsNowCard> createState() => _ThenVsNowCardState();
}

class _ThenVsNowCardState extends State<_ThenVsNowCard> {
  bool _showModern = false;
  int _revealed = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final comparison = widget.comparison;
    final reasons = comparison.whatChanged;
    return Card(
      color: theme.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.history_edu,
                  color: theme.colorScheme.onSecondaryContainer,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'THEN VS NOW',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSecondaryContainer,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Reference book: ${comparison.bookChapter}. The older pattern below is paraphrased so you can spot it in old tutorials and legacy code.',
              style: TextStyle(color: theme.colorScheme.onSecondaryContainer),
            ),
            const SizedBox(height: 8),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                  value: false,
                  label: Text('Book era (2002)'),
                  icon: Icon(Icons.history),
                ),
                ButtonSegment(
                  value: true,
                  label: Text('Today'),
                  icon: Icon(Icons.auto_awesome),
                ),
              ],
              selected: {_showModern},
              onSelectionChanged: (selection) =>
                  setState(() => _showModern = selection.first),
            ),
            CodeBlock(
              key: ValueKey(_showModern),
              code: _showModern ? comparison.modernCode : comparison.legacyCode,
              tokenDefinitions: widget.tokenDefinitions,
            ),
            Text(
              'Why it changed (${_revealed.clamp(0, reasons.length)} of ${reasons.length})',
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.onSecondaryContainer,
              ),
            ),
            for (var i = 0; i < _revealed && i < reasons.length; i++)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${i + 1}. ',
                      style: TextStyle(
                        color: theme.colorScheme.onSecondaryContainer,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Expanded(
                      child: ProseText(
                        reasons[i],
                        style: TextStyle(
                          color: theme.colorScheme.onSecondaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (_revealed < reasons.length)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: OutlinedButton.icon(
                  onPressed: () => setState(() => _revealed += 1),
                  icon: const Icon(Icons.lightbulb_outline),
                  label: Text(
                    _revealed == 0 ? 'Show the first change' : 'Next change',
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StepDiagram extends StatefulWidget {
  const _StepDiagram({super.key, required this.steps});
  final List<String> steps;

  @override
  State<_StepDiagram> createState() => _StepDiagramState();
}

class _StepDiagramState extends State<_StepDiagram> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'STEP ${_index + 1} OF ${widget.steps.length}',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: (_index + 1) / widget.steps.length),
            AnimatedSwitcher(
              duration: reducedMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 220),
              child: Padding(
                key: ValueKey(_index),
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: ProseText(
                  widget.steps[_index],
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
            Row(
              children: [
                TextButton.icon(
                  onPressed: _index == 0
                      ? null
                      : () => setState(() => _index--),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Previous'),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: _index == widget.steps.length - 1
                      ? null
                      : () => setState(() => _index++),
                  icon: const Icon(Icons.arrow_forward),
                  label: const Text('Next'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Links a lesson's mental model to its step-by-step walkthrough.
class _WatchItRun extends StatelessWidget {
  const _WatchItRun({required this.trace});

  final MachineTrace trace;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.memory, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Watch it run',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'See the call stack and memory change, one line at a time: '
            '${trace.title.toLowerCase()}.',
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => TracePage(trace: trace)),
            ),
            icon: const Icon(Icons.play_arrow),
            label: const Text('Step through it'),
          ),
        ],
      ),
    );
  }
}
