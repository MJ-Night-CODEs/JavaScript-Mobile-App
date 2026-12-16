import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/learning_repository.dart';
import '../../../core/theme/app_theme.dart';
import '../../sandbox/application/sandbox_watchdog_controller.dart';
import '../../sandbox/domain/virtual_file.dart';
import '../application/exercise_evaluator.dart';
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
      final experiment = lesson.experiment;
      final project = VirtualProject(
        id: 'lesson_${lesson.id}',
        name: lesson.title,
        useEsModules: false,
        files: [
          VirtualFile(
            path: 'index.html',
            type: VirtualFileType.html,
            content: experiment.starterHtml,
          ),
          VirtualFile(
            path: 'styles.css',
            type: VirtualFileType.css,
            content: experiment.starterCss,
          ),
          VirtualFile(
            path: 'main.js',
            type: VirtualFileType.javascript,
            content: experiment.starterJs,
          ),
          for (final extra in experiment.extraFiles.entries)
            VirtualFile(
              path: extra.key,
              type:
                  VirtualFileType.fromPath(extra.key) ??
                  VirtualFileType.javascript,
              content: extra.value,
            ),
        ],
      );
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
    setState(() => _stage = (_stage + direction).clamp(0, 6));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_error != null && _progress == null) {
      return Scaffold(
        appBar: AppBar(title: Text(lesson.title)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(_error!),
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(lesson.title),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${((_progress?.masteryScore ?? 0) * 100).round()}% mastery',
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            LinearProgressIndicator(value: (_stage + 1) / _stageNames.length),
            SizedBox(
              height: 64,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (var i = 0; i < _stageNames.length; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 10,
                      ),
                      child: ChoiceChip(
                        label: Text('${i + 1}. ${_stageNames[i]}'),
                        selected: _stage == i,
                        onSelected: (selected) {
                          if (!selected || (i > 3 && !_predictionChecked)) {
                            return;
                          }
                          setState(() => _stage = i);
                        },
                      ),
                    ),
                ],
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
              child: Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: _stage == 0 ? null : () => _moveStage(-1),
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Back'),
                  ),
                  const Spacer(),
                  if (_stage == 3 && !_predictionChecked)
                    FilledButton.icon(
                      onPressed: _predictionSelection == null || _saving
                          ? null
                          : _checkPrediction,
                      icon: const Icon(Icons.visibility_outlined),
                      label: Text(_saving ? 'Saving…' : 'Check prediction'),
                    )
                  else if (_stage < _stageNames.length - 1)
                    FilledButton.icon(
                      onPressed: () => _moveStage(1),
                      icon: const Icon(Icons.arrow_forward),
                      label: const Text('Continue'),
                      iconAlignment: IconAlignment.end,
                    )
                  else
                    Text(
                      '${_passedByExercise.values.where((passed) => passed).length} of ${lesson.exercises.length} exercises passed',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStage(ColorScheme colors) {
    switch (_stage) {
      case 0:
        return _StageCard(
          eyebrow: 'A • INTRODUCTION',
          title: lesson.title,
          subtitle: lesson.subtitle,
          children: [
            Text(lesson.introduction),
            if (lesson.analogy != null)
              _SemanticCallout(
                icon: Icons.lightbulb_outline,
                label: 'BLUE • CONCEPT ANALOGY',
                color: colors.brightness == Brightness.dark
                    ? const Color(0xFF1E3A8A)
                    : const Color(0xFFDBEAFE),
                foregroundColor: colors.brightness == Brightness.dark
                    ? const Color(0xFFDBEAFE)
                    : const Color(0xFF1E3A8A),
                text: lesson.analogy!,
              ),
            const SizedBox(height: 12),
            _LabeledText(
              title: 'The problem it solves',
              text: lesson.problemSolved,
            ),
            _LabeledText(
              title: 'Why JavaScript needs this',
              text: lesson.whyJsNeedsIt,
            ),
            Text('Key terms', style: Theme.of(context).textTheme.titleMedium),
            for (final term in lesson.keyTerms.entries)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(term.key),
                subtitle: Text(term.value),
              ),
            Text(
              'Common misunderstandings',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            for (final idea in lesson.commonMisunderstandings)
              _SemanticCallout(
                icon: Icons.warning_amber_outlined,
                label: 'AMBER • WATCH FOR THIS',
                color: AppTheme.semanticsOf(context).warningContainer,
                foregroundColor: AppTheme.semanticsOf(context).onWarning,
                text: idea,
              ),
          ],
        );
      case 1:
        return _StageCard(
          eyebrow: 'B • MENTAL MODEL',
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
          ],
        );
      case 2:
        return _StageCard(
          eyebrow: 'C • DEMONSTRATION',
          title: 'Read the example before running it',
          children: [
            _SemanticCallout(
              icon: Icons.code,
              label: 'GREEN • WORKED EXAMPLE',
              color: AppTheme.semanticsOf(context).successContainer,
              foregroundColor: AppTheme.semanticsOf(context).onSuccess,
              text: 'Tap an underlined word to see its role and meaning.',
            ),
            _CodeBlock(
              code: lesson.demoCode,
              tokenDefinitions: lesson.tokenDefinitions,
            ),
            for (final note in lesson.demoLineNotes)
              _LabeledText(title: note.lineLabel, text: note.explanation),
            ExpansionTile(
              key: PageStorageKey<String>('lesson-${lesson.id}-demo-output'),
              leading: const Icon(Icons.check_circle_outline),
              title: const Text('GREEN • Show expected output'),
              children: [
                _CodeBlock(code: lesson.demoExpectedOutput, isOutput: true),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(lesson.demoWhyItOccurs),
                ),
              ],
            ),
            for (var i = 0; i < lesson.workedExamples.length; i++)
              ExpansionTile(
                key: PageStorageKey<String>(
                  'lesson-${lesson.id}-worked-example-$i',
                ),
                leading: const Icon(Icons.menu_book_outlined),
                title: Text('GREEN • ${lesson.workedExamples[i].title}'),
                children: [
                  _CodeBlock(
                    code: lesson.workedExamples[i].code,
                    tokenDefinitions: lesson.tokenDefinitions,
                  ),
                  for (final note in lesson.workedExamples[i].lineNotes)
                    _LabeledText(title: note.lineLabel, text: note.explanation),
                  const ListTile(
                    leading: Icon(Icons.check_circle_outline),
                    title: Text('Expected output'),
                  ),
                  _CodeBlock(
                    code: lesson.workedExamples[i].expectedOutput,
                    allowTokenTaps: false,
                    isOutput: true,
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(lesson.workedExamples[i].explanation),
                  ),
                ],
              ),
          ],
        );
      case 3:
        return _StageCard(
          eyebrow: 'D • PREDICT BEFORE RUNNING',
          title: lesson.prediction.question,
          children: [
            _SemanticCallout(
              icon: Icons.visibility_outlined,
              label: 'PURPLE • PREDICT BEFORE RUNNING',
              color: colors.brightness == Brightness.dark
                  ? const Color(0xFF4A148C)
                  : const Color(0xFFEDE7F6),
              foregroundColor: colors.brightness == Brightness.dark
                  ? const Color(0xFFEDE7F6)
                  : const Color(0xFF4A148C),
              text: 'Pause and choose what you think will happen first.',
            ),
            _CodeBlock(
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
                    RadioListTile<int>(
                      value: i,
                      title: Text(lesson.prediction.options[i]),
                    ),
                ],
              ),
            ),
            if (_predictionChecked) ...[
              _SemanticCallout(
                icon: _predictionSelection == lesson.prediction.correctIndex
                    ? Icons.check_circle_outline
                    : Icons.error_outline,
                label: _predictionSelection == lesson.prediction.correctIndex
                    ? 'GREEN • CORRECT PREDICTION'
                    : 'RED • REVIEW THE RESULT',
                color: _predictionSelection == lesson.prediction.correctIndex
                    ? AppTheme.semanticsOf(context).successContainer
                    : colors.errorContainer,
                foregroundColor:
                    _predictionSelection == lesson.prediction.correctIndex
                    ? AppTheme.semanticsOf(context).onSuccess
                    : colors.onErrorContainer,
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
          eyebrow: 'E • EXPERIMENT AND BREAK THINGS',
          title: lesson.experiment.instructions,
          children: [
            Text('HTML'),
            _CodeBlock(code: lesson.experiment.starterHtml),
            Text('CSS'),
            _CodeBlock(code: lesson.experiment.starterCss),
            Text('JavaScript'),
            _CodeBlock(
              code: lesson.experiment.starterJs,
              tokenDefinitions: lesson.tokenDefinitions,
            ),
            for (final extra in lesson.experiment.extraFiles.entries) ...[
              Text(extra.key),
              _CodeBlock(
                code: extra.value,
                tokenDefinitions: lesson.tokenDefinitions,
              ),
            ],
            for (var i = 0; i < lesson.experiment.thingsToTry.length; i++)
              ListTile(
                leading: CircleAvatar(child: Text('${i + 1}')),
                title: Text(lesson.experiment.thingsToTry[i]),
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
          eyebrow: 'F • EXPLANATION',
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
          eyebrow: 'G • ASSESSMENT',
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
        Text(exercise.learningObjective, style: textTheme.titleSmall),
        const SizedBox(height: 8),
        Text(exercise.instructions),
        if (exercise.codeSnippet.isNotEmpty) ...[
          const SizedBox(height: 8),
          _CodeBlock(code: exercise.codeSnippet),
        ],
        if (exercise.options.isNotEmpty) ...[
          const SizedBox(height: 8),
          RadioGroup<int>(
            groupValue: _selectedOption,
            onChanged: (value) => setState(() => _selectedOption = value),
            child: Column(
              children: [
                for (var i = 0; i < exercise.options.length; i++)
                  RadioListTile<int>(
                    value: i,
                    title: Text(exercise.options[i]),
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
                child: Text(exercise.referenceSolution),
              ),
            ),
            for (var i = 0; i < exercise.selfCheckCriteria.length; i++)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _checkedCriteria.contains(i),
                title: Text(exercise.selfCheckCriteria[i]),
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
              title: Text(exercise.hints[i]),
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
                  Text(_result!.feedback),
                  for (final test in _result!.testResults)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        test.passed ? Icons.check_circle : Icons.error_outline,
                      ),
                      title: Text(test.description),
                      subtitle: Text(test.detail),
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
                          child: Text(exercise.referenceSolution),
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
                          child: _CodeBlock(code: exercise.referenceSolution),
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
    final banner =
        theme.appBarTheme.backgroundColor ?? theme.colorScheme.primary;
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
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: banner,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontFamily: AppTheme.readingFont,
              ),
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 10),
            Text(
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
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w700,
              fontFamily: AppTheme.readingFont,
            ),
          ),
          const SizedBox(height: 4),
          Text(text, style: AppTheme.readingStyle(context)),
        ],
      ),
    );
  }
}

class _SemanticCallout extends StatelessWidget {
  const _SemanticCallout({
    required this.icon,
    required this.label,
    required this.color,
    required this.foregroundColor,
    required this.text,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color foregroundColor;
  final String text;

  @override
  Widget build(BuildContext context) => Card(
    color: color,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    child: ListTile(
      leading: Icon(icon, color: foregroundColor),
      title: Text(
        label,
        style: TextStyle(color: foregroundColor, fontWeight: FontWeight.bold),
      ),
      subtitle: Text(text, style: TextStyle(color: foregroundColor)),
    ),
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
            _CodeBlock(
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
                      child: Text(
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
                child: Text(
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

class _CodeBlock extends StatefulWidget {
  const _CodeBlock({
    super.key,
    required this.code,
    this.tokenDefinitions = const {},
    this.allowTokenTaps = true,
    this.isOutput = false,
  });

  final String code;
  final Map<String, String> tokenDefinitions;
  final bool allowTokenTaps;

  /// Program output: shown plain, without syntax colors or line numbers.
  final bool isOutput;

  @override
  State<_CodeBlock> createState() => _CodeBlockState();
}

class _CodeBlockState extends State<_CodeBlock> {
  // Compiled once per app run. Previously a fresh keyword RegExp was compiled
  // for every token on every rebuild, which made long lessons stutter on
  // low-end phones while scrolling or switching stages.
  static final _tokenPattern = RegExp(
    r'''//[^\n]*|/\*[\s\S]*?\*/|'[^']*'|"[^"]*"|`[^`]*`|===|!==|=>|\b(?:const|let|var|function|return|if|else|typeof|new|true|false|null|undefined|async|await|class|try|catch|finally|throw)\b|\b\d+(?:\.\d+)?\b|[A-Za-z_\$][\w\$]*|[+*/=<>!&|%-]''',
  );
  static final _wordStart = RegExp(r'^[A-Za-z_$]');
  static const _keywords = {
    'const', 'let', 'var', 'function', 'return', 'if', 'else', 'typeof', //
    'new', 'true', 'false', 'null', 'undefined', 'async', 'await', 'class',
    'try', 'catch', 'finally', 'throw',
  };
  static const _codeStyle = TextStyle(
    fontFamily: 'monospace',
    height: 1.5,
    fontSize: 14,
    color: CodePalette.text,
  );

  final _recognizers = <TapGestureRecognizer>[];

  /// One span per source line, built once per code string so scrolling and
  /// theme changes do not re-tokenize.
  List<TextSpan>? _cachedLines;

  @override
  void didUpdateWidget(covariant _CodeBlock oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.code != widget.code ||
        oldWidget.allowTokenTaps != widget.allowTokenTaps ||
        oldWidget.isOutput != widget.isOutput ||
        !identical(oldWidget.tokenDefinitions, widget.tokenDefinitions)) {
      _cachedLines = null;
    }
  }

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

  void _disposeRecognizers() {
    for (final recognizer in _recognizers) {
      recognizer.dispose();
    }
    _recognizers.clear();
  }

  Color _colorFor(String token, int end) {
    if (token.startsWith('//') || token.startsWith('/*')) {
      return CodePalette.comment;
    }
    if (token.startsWith("'") ||
        token.startsWith('"') ||
        token.startsWith('`')) {
      return CodePalette.string;
    }
    if (_keywords.contains(token)) return CodePalette.keyword;
    final first = token.codeUnitAt(0);
    if (first >= 0x30 && first <= 0x39) return CodePalette.number;
    if (!_wordStart.hasMatch(token)) return CodePalette.operator;
    // Function and method calls read like an editor: a name followed by "(".
    final code = widget.code;
    if (end < code.length && code.codeUnitAt(end) == 0x28) {
      return CodePalette.identifier;
    }
    return CodePalette.text;
  }

  List<TextSpan> _buildLines(BuildContext context) {
    _disposeRecognizers();
    final lines = <List<InlineSpan>>[<InlineSpan>[]];

    void add(String text, [TextStyle? style, TapGestureRecognizer? tap]) {
      final parts = text.split('\n');
      for (var i = 0; i < parts.length; i++) {
        if (i > 0) lines.add(<InlineSpan>[]);
        if (parts[i].isNotEmpty) {
          lines.last.add(
            TextSpan(text: parts[i], style: style, recognizer: tap),
          );
        }
      }
    }

    if (widget.isOutput) {
      add(widget.code);
    } else {
      var offset = 0;
      for (final match in _tokenPattern.allMatches(widget.code)) {
        if (match.start > offset) {
          add(widget.code.substring(offset, match.start));
        }
        final token = match.group(0)!;
        final definition = widget.tokenDefinitions[token];
        final tappable = widget.allowTokenTaps && definition != null;
        TapGestureRecognizer? recognizer;
        if (tappable) {
          recognizer = TapGestureRecognizer()
            ..onTap = () => showDialog<void>(
              context: context,
              builder: (context) => AlertDialog(
                title: Text(token),
                content: Text(definition),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close'),
                  ),
                ],
              ),
            );
          _recognizers.add(recognizer);
        }
        final isComment = token.startsWith('//') || token.startsWith('/*');
        add(
          token,
          TextStyle(
            color: _colorFor(token, match.end),
            fontStyle: isComment ? FontStyle.italic : null,
            decoration: tappable ? TextDecoration.underline : null,
            decorationColor: CodePalette.keyword,
          ),
          recognizer,
        );
        offset = match.end;
      }
      if (offset < widget.code.length) add(widget.code.substring(offset));
    }
    // A final newline should not produce an extra numbered blank line.
    if (lines.length > 1 && lines.last.isEmpty) lines.removeLast();
    return [
      for (final line in lines)
        line.isEmpty
            ? const TextSpan(text: ' ', style: _codeStyle)
            : TextSpan(style: _codeStyle, children: line),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final lines = _cachedLines ??= _buildLines(context);
    final showNumbers = !widget.isOutput;
    final gutterWidth = 9.0 * '${lines.length}'.length + 10;
    final gutterStyle = _codeStyle.copyWith(color: CodePalette.gutter);
    final textScaler = MediaQuery.textScalerOf(context);
    return Container(
      key: PageStorageKey<String>('lesson-code-text-${widget.code.hashCode}'),
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: EdgeInsets.fromLTRB(showNumbers ? 6 : 14, 12, 14, 12),
      decoration: BoxDecoration(
        color: widget.isOutput
            ? const Color(0xFF1E1F1C)
            : CodePalette.background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: SelectionArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < lines.length; i++)
              if (showNumbers)
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SelectionContainer.disabled(
                        child: SizedBox(
                          width: gutterWidth,
                          // Decorative: painted directly and hidden from
                          // screen readers so they read only the code.
                          child: ExcludeSemantics(
                            child: RichText(
                              textAlign: TextAlign.right,
                              textScaler: textScaler,
                              text: TextSpan(
                                text: '${i + 1}',
                                style: gutterStyle,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Container(
                        width: 1,
                        margin: const EdgeInsets.symmetric(horizontal: 10),
                        color: CodePalette.gutterLine,
                      ),
                      Expanded(child: Text.rich(lines[i])),
                    ],
                  ),
                )
              else
                Text.rich(lines[i]),
          ],
        ),
      ),
    );
  }
}
