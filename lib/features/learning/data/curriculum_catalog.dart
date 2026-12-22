import '../domain/curriculum_models.dart';
import 'level1/module1_runtime_and_syntax.dart';
import 'level1/module2_bindings_and_types.dart';
import 'level1/module3_logic_and_problem_solving.dart';
import 'level2/module1_source_and_call_stack.dart';
import 'level2/module2_scope_hoisting.dart';
import 'level2/module3_functions_callbacks_closures.dart';
import 'level2/module4_this_invocation.dart';
import 'level2/module5_prototypes_classes_memory.dart';
import 'level3/module1_event_loop_scheduling.dart';
import 'level3/module2_timers_callbacks.dart';
import 'level3/module3_promises.dart';
import 'level3/module4_async_data_loading.dart';
import 'level3/module5_races_cancellation.dart';
import 'level4/module1_markup_dom_tree.dart';
import 'level4/module2_selectors_traversal.dart';
import 'level4/module3_creating_updating_page.dart';
import 'level4/module4_forms_rendering.dart';
import 'level5/module1_event_basics.dart';
import 'level5/module2_event_flow.dart';
import 'level5/module3_delegation_custom_events.dart';
import 'level6/module1_storage_cookies.dart';
import 'level6/module2_time_urls_navigation.dart';
import 'level6/module3_observers_scheduling.dart';
import 'level6/module4_capabilities_permissions.dart';
import 'level7/module1_es_modules.dart';
import 'level7/module2_module_graph.dart';
import 'level7/module3_dynamic_import.dart';
import 'level7/module4_commonjs_node.dart';
import 'level8/module1_using_libraries.dart';
import 'level8/module2_dates_dayjs.dart';
import 'level8/module3_charts_chartjs.dart';
import 'level8/module4_svg_d3.dart';
import 'level8/module5_alpine_tradeoffs.dart';
import 'level9/module1_debugging_errors.dart';
import 'level9/module2_tests_assertions.dart';
import 'level9/module3_performance_memory.dart';
import 'level9/module4_web_security.dart';

/// Locally bundled curriculum currently available in the learning flow.
final level1Modules = <CurriculumModule>[
  level1Module1,
  level1Module2,
  level1Module3,
  level1Module4,
  level1Module5,
];

final level2Modules = <CurriculumModule>[
  level2Module1,
  level2Module2,
  level2Module3,
  level2Module4,
  level2Module5,
];

final level3Modules = <CurriculumModule>[
  level3Module1,
  level3Module2,
  level3Module3,
  level3Module4,
  level3Module5,
];

final level4Modules = <CurriculumModule>[
  level4Module1,
  level4Module2,
  level4Module3,
  level4Module4,
];

final level5Modules = <CurriculumModule>[
  level5Module1,
  level5Module2,
  level5Module3,
];

final level6Modules = <CurriculumModule>[
  level6Module1,
  level6Module2,
  level6Module3,
  level6Module4,
];

final level7Modules = <CurriculumModule>[
  level7Module1,
  level7Module2,
  level7Module3,
  level7Module4,
];

final level8Modules = <CurriculumModule>[
  level8Module1,
  level8Module2,
  level8Module3,
  level8Module4,
  level8Module5,
];

final level9Modules = <CurriculumModule>[
  level9Module1,
  level9Module2,
  level9Module3,
  level9Module4,
];

final allCurriculumModules = <CurriculumModule>[
  ...level1Modules,
  ...level2Modules,
  ...level3Modules,
  ...level4Modules,
  ...level5Modules,
  ...level6Modules,
  ...level7Modules,
  ...level8Modules,
  ...level9Modules,
];

List<CurriculumModule> modulesForLevel(CurriculumLevel level) =>
    allCurriculumModules.where((module) => module.level == level).toList();

List<Lesson> get level1Lessons =>
    [for (final module in level1Modules) ...module.lessons]
      ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));

/// All bundled lessons in curriculum order. Built once: the catalog is
/// constant for the lifetime of the app.
final List<Lesson> availableLessons = List.unmodifiable(
  [for (final module in allCurriculumModules) ...module.lessons]
    ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex)),
);

final Map<String, Lesson> _lessonsById = {
  for (final lesson in availableLessons) lesson.id: lesson,
};

Lesson? lessonById(String id) => _lessonsById[id];
