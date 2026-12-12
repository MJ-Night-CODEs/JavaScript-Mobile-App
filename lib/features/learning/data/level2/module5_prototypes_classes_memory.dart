import '../../domain/curriculum_models.dart';

/// Level 2, Module 5: prototype lookup, classes, references, and reachability.
final CurriculumModule level2Module5 = CurriculumModule(
  id: 'l2_m5_prototypes_classes_memory',
  level: CurriculumLevel.level2Mechanics,
  title: 'Module 5: Prototypes, Classes & Memory',
  description:
      'Follow property lookup and learn how references keep objects reachable.',
  lessons: const [
    Lesson(
      id: 'l2_prototypes_classes_memory',
      contentVersion: 1,
      level: CurriculumLevel.level2Mechanics,
      moduleId: 'l2_m5_prototypes_classes_memory',
      moduleTitle: 'Module 5: Prototypes, Classes & Memory',
      orderIndex: 14,
      title: 'Objects Can Share a Prototype',
      subtitle: 'Follow property lookup, classes, copies, and reachability',
      estimatedMinutes: 15,
      analogy: 'An object is like a desk with its own drawers. If a label is not on that desk, JavaScript can check the shared reference shelf behind it. A class is a recipe for making desks with a common setup. Memory can be reclaimed when no reachable desk or shelf points to an object anymore.',
      tokenDefinitions: {
        'Object.create':
            'Method: creates an object whose prototype is the supplied object.',
        'prototype': 'Link: the next object checked when a property is not found directly.',
        'hasOwn': 'Static method: checks whether a property belongs directly to an object.',
        'class': 'Keyword: declares class syntax for constructing instances and shared methods.',
        'constructor': 'Method name: runs during construction to initialize a new instance.',
        'new': 'Operator: creates an instance and calls the constructor.',
        'copy': 'Binding: refers to a new outer object made by spread.',
        'profile': 'Nested object property: can still be shared after a shallow spread.',
        'null': 'Value: explicitly removes an object’s prototype when used with Object.create.',
      },
      keyTerms: {
        'Prototype':
            'An object that another object uses for inherited property lookup.',
        'Prototype chain':
            'The sequence of prototype links followed during property lookup.',
        'Own property':
            'A property stored directly on the object being checked.',
        'Class': 'JavaScript syntax for constructor functions and prototype methods.',
        'Reachability':
            'Whether a program can still follow references to an object.',
        'Shallow copy': 'A new outer container whose nested object values may still be shared.',
      },
      introduction: 'Objects can have properties of their own and a link to another object. When a property is missing, JavaScript checks that link and continues along the prototype chain. Class syntax provides a familiar way to create instances that share methods. Objects also occupy memory; references determine whether the program can still reach them.',
      problemSolved: 'Prototype lookup explains inherited methods without copying each method onto every object. Reference and reachability rules explain why changes can be shared and when unused objects may become eligible for cleanup.',
      whyJsNeedsIt: 'Arrays, functions, and most objects use prototypes. Classes build on the same mechanism. Copying and memory behavior matter whenever an app shares or replaces structured data.',
      commonMisunderstandings: [
        'A class is not a separate inheritance system; class methods are placed on the class prototype.',
        'A property found through a prototype is not an own property of the instance.',
        'Object spread makes a shallow copy; nested objects can remain shared.',
        'Garbage collection is based on reachability, not simply on whether a variable looks old or unused to a person.',
        'Setting one variable to null does not free an object if another reachable reference still points to it.',
      ],
      mentalModel: MentalModelDiagram(
        title: 'Lookup follows links; memory follows references',
        caption: 'An object can inherit behavior and share nested values.',
        asciiOrSteps: 'own property? → prototype → next prototype → null; reachable references keep objects available',
        connections: 'The object-reference lesson in Level 1 explains why multiple bindings can point to the same object.',
        steps: [
          'Check the object itself for the requested property.',
          'If absent, follow its prototype link and check there.',
          'Continue until the property is found or the chain reaches null.',
          'For memory, start at program roots and follow references; unreachable objects may be collected.',
        ],
      ),
      demoCode: '''const shared = {
  describe() { return this.name + ' item'; },
};
const book = Object.create(shared);
book.name = 'Blue';
console.log(book.describe());
console.log(Object.hasOwn(book, 'describe'));
console.log(Object.hasOwn(book, 'name'));''',
      demoLineNotes: [
        CodeLineNote(
          lineLabel: 'Line 1',
          explanation:
              '`shared` will be the prototype object used by another object.',
        ),
        CodeLineNote(
          lineLabel: 'Line 2',
          explanation: 'The prototype stores one method that can describe an object using its receiver.',
        ),
        CodeLineNote(
          lineLabel: 'Line 3',
          explanation: 'This brace ends the method body.',
        ),
        CodeLineNote(
          lineLabel: 'Line 4',
          explanation: 'This brace ends the prototype object literal.',
        ),
        CodeLineNote(
          lineLabel: 'Line 5',
          explanation:
              '`Object.create` makes book with shared as its prototype.',
        ),
        CodeLineNote(
          lineLabel: 'Line 6',
          explanation: '`name` is added directly to book as an own property.',
        ),
        CodeLineNote(
          lineLabel: 'Line 7',
          explanation: 'book has no own describe, so lookup finds it on shared; this is book during the method call.',
        ),
        CodeLineNote(
          lineLabel: 'Line 8',
          explanation: 'The method is inherited, so this own-property check displays false.',
        ),
        CodeLineNote(
          lineLabel: 'Line 9',
          explanation:
              '`name` belongs directly to book, so this check displays true.',
        ),
      ],
      demoExpectedOutput: 'Blue item\nfalse\ntrue',
      demoWhyItOccurs: 'The method is shared through the prototype link, but name is stored on book itself. A member call supplies book as the method receiver.',
      workedExamples: [
        WorkedExample(
          title: 'Class instances share prototype methods',
          code: '''class Lamp {
  constructor(color) {
    this.color = color;
  }
  describe() {
    return this.color + ' lamp';
  }
}
const deskLamp = new Lamp('green');
console.log(deskLamp.describe());
console.log(Object.hasOwn(deskLamp, 'describe'));''',
          expectedOutput: 'green lamp\nfalse',
          explanation: 'The constructor stores instance data. The class method is shared on Lamp.prototype, so it can be called by an instance without being an own property.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: '`class` starts a declaration for a family of Lamp instances.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'The constructor runs when new Lamp is evaluated.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'The supplied argument is received as color.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: '`this` refers to the new instance, which receives its own color property.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'This brace closes the constructor.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation:
                  'describe is a method shared through Lamp.prototype.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation: 'The method reads the instance color through this.',
            ),
            CodeLineNote(
              lineLabel: 'Line 8',
              explanation: 'This brace closes describe.',
            ),
            CodeLineNote(
              lineLabel: 'Line 9',
              explanation: 'This brace closes the class declaration.',
            ),
            CodeLineNote(
              lineLabel: 'Line 10',
              explanation: '`new` creates an instance, runs the constructor, and stores it in deskLamp.',
            ),
            CodeLineNote(
              lineLabel: 'Line 11',
              explanation: 'The instance call finds describe on the class prototype and displays green lamp.',
            ),
            CodeLineNote(
              lineLabel: 'Line 12',
              explanation: 'The method is inherited, so it is not an own property; this displays false.',
            ),
          ],
        ),
        WorkedExample(
          title: 'A shallow copy still shares nested data',
          code: '''const user = { profile: { name: 'Ada' } };
const copy = { ...user };
copy.profile.name = 'Sam';
console.log(user.profile.name);
console.log(copy !== user);''',
          expectedOutput: 'Sam\ntrue',
          explanation: 'Spread creates a distinct outer object but copies the nested profile reference. Updating that shared nested object is visible through both outer objects.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: '`user` points to an outer object that points to a nested profile object.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'Spread makes a new outer object and copies the profile reference into it.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'This updates the shared nested profile object.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'The original user reaches the updated nested value, so Sam is displayed.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'The two outer object references differ, so this comparison displays true.',
            ),
          ],
        ),
      ],
      prediction: PredictionPrompt(
        question: 'Which statements about the prototype method are true?',
        code: '''const base = { kind: 'record' };
const entry = Object.create(base);
entry.id = 3;
console.log(entry.kind, entry.id);
console.log(Object.hasOwn(entry, 'kind'));''',
        options: [
          'record 3, then true',
          'undefined 3, then false',
          'record 3, then false',
          'record undefined, then false',
        ],
        correctIndex: 2,
        whyItOccurs: 'Lookup finds kind on base and id directly on entry. Only id is an own property of entry.',
        wrongOptionFeedback: {
          0: 'An inherited property can be read, but it is not an own property.',
          1: 'The prototype provides kind during property lookup.',
          3: 'id is assigned directly to entry before the logs.',
        },
      ),
      experiment: ExperimentPrompt(
        instructions: 'Create a base object and an object that uses it as its prototype. Compare a read with an own-property check, then test a shallow copy.',
        starterHtml: '<p>Watch which object directly stores a property.</p>',
        starterCss: 'body { font-family: sans-serif; padding: 16px; }',
        starterJs: '''const settings = { theme: 'dark' };
const panel = Object.create(settings);
panel.width = 320;
console.log(panel.theme, Object.hasOwn(panel, 'theme'));
const copy = { ...panel };
console.log(copy.width, copy.theme);''',
        thingsToTry: [
          'Add a theme property directly to panel and compare the own-property result.',
          'Give the object a nested setting, spread-copy it, and change the nested value.',
        ],
      ),
      explanationSummary: 'An object checks its own properties and then follows its prototype chain. Class methods are shared through the class prototype. Copies and garbage collection depend on references and reachability.',
      underlyingRule: 'Property access follows prototype links only when the current object lacks a matching property. An object can be collected only when it is no longer reachable from program roots.',
      howToApplyElsewhere: 'Use classes or prototypes to share behavior, inspect own properties when inheritance matters, and decide whether a shallow copy is safe by checking for nested objects that remain shared.',
      exercises: [
        LessonExercise(
          id: 'l2_prototype_ex1',
          type: AssessmentType.multipleChoice,
          conceptTag: 'prototype_lookup',
          learningObjective:
              'Distinguish inherited properties from own properties.',
          instructions: 'If `child` inherits `run` from `parent`, what does `Object.hasOwn(child, "run")` return when child has no run property of its own?',
          options: ['false', 'true', 'undefined', 'It throws'],
          correctOptionIndex: 0,
          wrongOptionFeedback: {
            1: 'The method can be found through lookup but is not stored directly on child.',
            2: 'Object.hasOwn returns a Boolean.',
            3: 'This valid check returns false when the property is inherited.',
          },
          hints: [
            'Own means stored directly on that exact object.',
            'Prototype lookup and own-property checks answer different questions.',
          ],
          explanation: 'The inherited method is reachable through lookup, but Object.hasOwn checks only properties stored on child itself.',
        ),
        LessonExercise(
          id: 'l2_prototype_ex2',
          type: AssessmentType.codeCompletion,
          conceptTag: 'prototype_property_lookup',
          learningObjective: 'Create an object that inherits a property.',
          instructions: 'Complete `makeCard(base)` so it returns an object whose prototype is base.',
          starterCode: 'function makeCard(base) {\n  // return a new object linked to base\n}',
          behavioralTests: [
            BehavioralTestCase(
              description: 'reads a property from the prototype',
              assertionScript: 'const base = {kind: "note"}; const card = makeCard(base); return card.kind === "note" && !Object.hasOwn(card, "kind");',
            ),
          ],
          hints: [
            'The base object should be the new object’s prototype.',
            'Use Object.create with base.',
          ],
          referenceSolution:
              'function makeCard(base) {\n  return Object.create(base);\n}',
          explanation: 'Object.create links the new object to base, so missing-property lookup can continue there.',
        ),
      ],
    ),
  ],
);
