import '../../domain/curriculum_models.dart';

/// Level 8, Module 4: SVG shapes, scales and the data join with D3.
///
/// Book connection: Chapter 6 (the DOM), where pages wrote tables and
/// stretched images with document.write. Modernized with SVG elements
/// bound to data.
final CurriculumModule level8Module4 = CurriculumModule(
  id: 'l8_m4_svg_d3',
  level: CurriculumLevel.level8Frameworks,
  title: 'Module 4: Drawing with D3 & SVG',
  description: 'Scales turn numbers into positions; the data join keeps shapes in step with data.',
  lessons: const [
    Lesson(
      id: 'l8_svg_d3',
      contentVersion: 1,
      level: CurriculumLevel.level8Frameworks,
      moduleId: 'l8_m4_svg_d3',
      moduleTitle: 'Module 4: Drawing with D3 & SVG',
      orderIndex: 38,
      title: 'Drawing With Data: D3 and SVG',
      subtitle: 'SVG shapes are real elements; scales map values to pixels; join keeps one shape per value',
      estimatedMinutes: 26,
      prerequisiteLessonIds: [
        'l8_charts_chartjs',
        'l4_finding_traversing_nodes',
      ],
      analogy: 'A scale is a ruler with two sets of marks: one side in your units, such as sales, the other in pixels. You read a value on one side and the ruler tells you where it goes on the screen. The data join is a seating plan: one chair per guest. When guests arrive, chairs are added; when they leave, chairs are taken away; the guests who stay keep their chairs.',
      tokenDefinitions: {
        'd3': 'The global D3 defines; its functions hang off it.',
        '<svg>': 'An element for vector drawings whose shapes are themselves elements.',
        '<rect>':
            'An SVG rectangle, placed with x, y, width and height attributes.',
        'd3.max / d3.extent':
            'The largest value, and the smallest and largest together.',
        'd3.scaleLinear': 'A function mapping a range of numbers (domain) to another (range).',
        'domain': 'The input values a scale expects, such as 0 to 12 sales.',
        'range': 'The output values, such as 0 to 120 pixels.',
        'invert': 'Runs a scale backwards: from pixels to a value.',
        'd3.scaleBand': 'Divides a length into equal bands, one per category.',
        'bandwidth': 'The width of one band.',
        'd3.select': 'Finds the first element matching a selector and wraps it in a selection.',
        'selectAll': 'Selects every matching element.',
        'data': 'Pairs a list of values with the selected elements.',
        'join': 'Adds elements for new values, removes elements for missing ones, and returns them all.',
        'attr': 'Sets an attribute, from a value or a function of each item’s data.',
      },
      keyTerms: {
        'SVG': 'Scalable Vector Graphics: shapes described as elements, sharp at any size.',
        'Scale': 'A function from data values to visual values, such as pixels or colours.',
        'Data join': 'Matching a list of data to elements, so there is exactly one element per item.',
        'Selection': 'D3’s wrapper around a group of elements, with methods that act on them all.',
      },
      introduction: 'Chart.js gives you finished charts. D3 gives you the parts to build any picture of data. Two ideas carry most of it. A scale turns a value into a position or size on screen. The data join pairs a list of numbers with SVG shapes, so there is always exactly one shape per number, and updating the data updates the picture. Unlike a canvas, every SVG shape is an element you can style, click and inspect.',
      problemSolved: 'Charts that no ready-made chart type fits, maths for turning numbers into pixels, and keeping a picture in step with data that keeps changing without rebuilding everything.',
      whyJsNeedsIt: 'D3 is the foundation of most custom data graphics on the web, from news sites to research tools, and many chart libraries are built on it. Its ideas, scales and binding data to elements, are worth knowing even if you use something else.',
      commonMisunderstandings: [
        'D3 is not a chart library with ready-made charts. It gives you scales, shapes and selections to build your own.',
        'SVG’s y axis points down: y = 0 is the top, so tall bars start higher up.',
        'Setting .data() alone changes nothing on screen; join adds and removes elements, and attr sets their look.',
        'join returns every element, old and new. Set attributes after join, or the old elements keep old values.',
        'A scale is just a function: y(6) gives pixels, and y.invert(60) gives the value back.',
        'SVG is great for hundreds or thousands of shapes; for hundreds of thousands, a canvas is faster.',
      ],
      mentalModel: MentalModelDiagram(
        title: 'Data in, shapes out',
        caption: 'Scales turn values into pixels; the join makes one element per value.',
        asciiOrSteps: 'data  [4, 9, 6, 12]\n  │ scale: 0–12 ─▶ 0–120 px\n  ▼\nselectAll(\'rect\').data(data).join(\'rect\')\n  ├ new values    → rects added\n  ├ kept values   → rects reused\n  └ missing values→ rects removed\n  .attr(...) on all of them',
        connections: 'Level 4 created and removed elements by hand. The data join does that bookkeeping for you. The previous lesson’s canvas had no elements; SVG brings them back.',
        steps: [
          'Make scales from the data: domain from the values, range from the drawing size.',
          'Select the shapes that should exist, even if there are none yet.',
          'Join the data: D3 adds, keeps and removes elements so there is one per value.',
          'Set attributes from each value through the scales.',
        ],
      ),
      demoCode: r'''const sales = [4, 9, 6, 12];
const y = d3.scaleLinear().domain([0, d3.max(sales)]).range([0, 120]);
console.log(d3.max(sales), d3.extent(sales).join(' to '));
console.log(sales.map(y).join(', '));
const x = d3.scaleBand().domain(['Q1', 'Q2', 'Q3', 'Q4']).range([0, 200]);
console.log(x('Q2'), x.bandwidth());
console.log(y.invert(60));''',
      demoLineNotes: [
        CodeLineNote(
          lineLabel: 'Line 1',
          explanation: 'Sales for four quarters.',
        ),
        CodeLineNote(
          lineLabel: 'Line 2',
          explanation: 'd3 was defined by vendor/d3.js. A scale from 0–12 sales to 0–120 pixels.',
        ),
        CodeLineNote(
          lineLabel: 'Line 3',
          explanation: 'The largest value, and the smallest and largest.',
        ),
        CodeLineNote(
          lineLabel: 'Line 4',
          explanation: 'The scale is a function, so map can use it: each value in pixels.',
        ),
        CodeLineNote(
          lineLabel: 'Line 5',
          explanation:
              'A band scale gives each quarter an equal slice of 200 pixels.',
        ),
        CodeLineNote(
          lineLabel: 'Line 6',
          explanation: 'Q2 starts at 50, and each band is 50 wide.',
        ),
        CodeLineNote(
          lineLabel: 'Line 7',
          explanation: 'Backwards: 60 pixels stands for 6 sales.',
        ),
      ],
      demoExpectedOutput: '12 4 to 12\n40, 90, 60, 120\n50 50\n6',
      demoWhyItOccurs: 'The linear scale maps 0 to 0 and 12 to 120, so every sale is worth 10 pixels. The band scale splits 200 pixels into four equal bands, Q1 at 0, Q2 at 50. invert reverses the scale. None of this needs a page: scales are plain functions.',
      workedExamples: [
        WorkedExample(
          title: 'A scale is a small function',
          code: r'''function linear([d0, d1], [r0, r1]) {
  return (value) => r0 + ((value - d0) / (d1 - d0)) * (r1 - r0);
}
const mine = linear([0, 12], [0, 120]);
const theirs = d3.scaleLinear().domain([0, 12]).range([0, 120]);
console.log([3, 6, 12].map(mine).join(', '));
console.log([3, 6, 12].every((v) => mine(v) === theirs(v)));''',
          expectedOutput: '30, 60, 120\ntrue',
          explanation: 'A linear scale works out how far along the domain a value is, from 0 to 1, and goes the same distance along the range. D3’s version adds invert, nice rounding, clamping, ticks for axes and colours as ranges, but the idea fits in two lines.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'Takes a domain and a range, each as two numbers.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation:
                  'How far along the domain, times the length of the range.',
            ),
            CodeLineNote(lineLabel: 'Line 3', explanation: 'linear ends.'),
            CodeLineNote(lineLabel: 'Line 4', explanation: 'Our scale.'),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'D3’s scale with the same settings.',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: 'Each sale is 10 pixels.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation: 'They agree on every value.',
            ),
          ],
        ),
        WorkedExample(
          title: 'The data join adds and removes shapes',
          code: r'''const svg = d3.select('body').append('svg').attr('width', 200).attr('height', 120);
svg.selectAll('rect')
  .data([4, 9, 6])
  .join('rect')
  .attr('x', (d, i) => i * 50)
  .attr('width', 40)
  .attr('y', (d) => 120 - d * 10)
  .attr('height', (d) => d * 10);
console.log(svg.selectAll('rect').size());
svg.selectAll('rect').data([5, 2]).join('rect');
console.log(document.querySelectorAll('rect').length);
console.log(document.querySelector('rect').getAttribute('height'));''',
          expectedOutput: '3\n2\n40',
          explanation: 'The first join finds no rects, so it adds three, one per value, and attr sets each from its value: because SVG’s y points down, a bar starts at 120 minus its height. The second join has two values, so the third rect is removed and the other two are kept. But no attr follows it, so the first rect still has its old height for 4, not 5. Always set attributes after join.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'Adds a 200 × 120 SVG to the page.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'Selects the rects that should exist; none yet.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'Pairs them with three values.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'Adds the missing rects.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'Each bar 50 pixels further right.',
            ),
            CodeLineNote(lineLabel: 'Line 6', explanation: 'All 40 wide.'),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation: 'y points down, so the top of the bar is 120 minus its height.',
            ),
            CodeLineNote(
              lineLabel: 'Line 8',
              explanation: '10 pixels per unit.',
            ),
            CodeLineNote(
              lineLabel: 'Line 9',
              explanation: 'Three rect elements.',
            ),
            CodeLineNote(
              lineLabel: 'Line 10',
              explanation: 'Joins two values: one rect is removed.',
            ),
            CodeLineNote(
              lineLabel: 'Line 11',
              explanation: 'Two real elements in the page.',
            ),
            CodeLineNote(
              lineLabel: 'Line 12',
              explanation:
                  'Still 40: nothing set the new height after the join.',
            ),
          ],
        ),
      ],
      prediction: PredictionPrompt(
        question: 'The range runs from 100 down to 0. What do the three values map to?',
        code: r'''const y = d3.scaleLinear().domain([0, 10]).range([100, 0]);
console.log(y(0), y(10), y(2.5));''',
        options: ['100 0 75', '0 100 25', '100 0 25', '0 10 2.5'],
        correctIndex: 0,
        whyItOccurs: 'The range is backwards on purpose: SVG’s y counts down from the top, so 0 should be at the bottom (100) and 10 at the top (0). 2.5 is a quarter of the way up, which is 75 pixels from the top.',
        wrongOptionFeedback: {
          1: 'That would be range([0, 100]). Here the range starts at 100.',
          2: 'y(0) and y(10) are right, but a quarter of the way from 100 to 0 is 75.',
          3: 'A scale returns values in its range, pixels, not the data values.',
        },
      ),
      experiment: ExperimentPrompt(
        instructions: 'A bar chart of real SVG elements, drawn with D3 from the app’s offline copy. Change the data with the buttons and watch the join add and remove bars; then inspect a bar and click it.',
        starterHtml: r'''<h1>Sales</h1>
<svg id="chart" role="img" aria-labelledby="summary"></svg>
<p id="summary"></p>
<button id="random" type="button">New numbers</button>
<button id="add" type="button">Add a bar</button>
<button id="remove" type="button">Remove a bar</button>
<script src="vendor/d3.js"></script>''',
        starterCss: r'''body { font: 16px sans-serif; padding: 12px; }
svg { width: 100%; max-width: 420px; background: #f3f4f6; }
rect:hover { fill: #f28c28; }
button { min-height: 44px; margin: 4px 8px 4px 0; font: inherit; }''',
        starterJs: r'''const width = 300;
const height = 160;
const svg = d3.select('#chart').attr('viewBox', `0 0 ${width} ${height}`);
let data = [4, 9, 6, 12];

function render() {
  const x = d3.scaleBand().domain(data.map((d, i) => i)).range([0, width]).padding(0.2);
  const y = d3.scaleLinear().domain([0, d3.max(data) || 1]).range([height, 0]);
  svg.selectAll('rect')
    .data(data)
    .join('rect')
    .attr('x', (d, i) => x(i))
    .attr('width', x.bandwidth())
    .attr('y', (d) => y(d))
    .attr('height', (d) => height - y(d))
    .attr('fill', '#0f5c45')
    .on('click', (event, d) => console.log('you clicked the bar for', d))
    .selectAll('title')
    .data((d) => [d])
    .join('title')
    .text((d) => `${d} sales`);
  d3.select('#summary').text(`${data.length} bars, highest ${d3.max(data) ?? 0}`);
  console.log('rect elements on the page:', document.querySelectorAll('#chart rect').length);
}

const random = () => Math.round(Math.random() * 14) + 1;
d3.select('#random').on('click', () => { data = data.map(random); render(); });
d3.select('#add').on('click', () => { data = [...data, random()]; render(); });
d3.select('#remove').on('click', () => { data = data.slice(0, -1); render(); });
render();''',
        thingsToTry: [
          'Add and remove bars. The Console counts rect elements: always one per value, kept in step by join.',
          'Click a bar. It is an element with its own listener, and CSS :hover recolours it, which a canvas bar could not do.',
          'Move .attr(\'height\', ...) to before .join(\'rect\'). New bars get no height: attributes belong after join.',
          'Change range([height, 0]) to range([0, height]). The bars hang from the top: SVG’s y axis points down.',
          'Long-press or hover a bar to see its <title>, which screen readers also use.',
        ],
      ),
      explanationSummary: 'D3’s scales are functions from data values to pixels, built from a domain and a range. Its data join matches a list of values with elements: missing elements are added, extra ones removed, and the attributes you set after join come from each value. SVG shapes are elements you can style, click and inspect.',
      underlyingRule: 'selection.data(values) pairs values with the selected elements by index (or by a key function). join then appends elements for unmatched values (enter), removes elements with no value (exit), and returns the merged selection, on which attr calls run a function once per element with its value and index. SVG coordinates start at the top left, with y increasing downwards.',
      howToApplyElsewhere: 'Use D3 when your picture does not fit a standard chart, or when you need full control; use Chart.js for standard charts quickly. Keep the pattern: scales from data, select, data, join, then attr. Add a key function, data(values, (d) => d.id), when items can move, so each element follows its own item. Give SVG charts a title and a text summary.',
      legacyComparison: LegacyComparison(
        bookChapter: 'Chapter 6, The Document Object Model',
        legacyCode: r'''// Book-era style (paraphrased)
document.write("<table>");
for (var i = 0; i < sales.length; i++) {
  document.write("<tr><td><img src='bar.gif' height='10' " +
    "width='" + sales[i] * 10 + "'></td></tr>");
}
document.write("</table>");''',
        modernCode: r'''const x = d3.scaleLinear()
  .domain([0, d3.max(sales)]).range([0, 300]);
svg.selectAll('rect')
  .data(sales)
  .join('rect')
  .attr('y', (d, i) => i * 20)
  .attr('width', x)
  .attr('height', 16);''',
        whatChanged: [
          'Stretched images were blurry and could not be styled; SVG shapes are sharp at any size and take CSS.',
          'document.write could only build the page once; the join updates the same chart whenever the data changes.',
          'A magic number, times 10, became a scale that fits the largest value to the space available.',
          'HTML built from strings risks injection (Level 9 Module 4); D3 sets attributes and text through the DOM.',
          'Each bar is an element that can have a title, a listener and a hover style.',
        ],
      ),
      exercises: [
        LessonExercise(
          id: 'l8_d3_ex1',
          type: AssessmentType.multipleChoice,
          conceptTag: 'svg_vs_canvas',
          learningObjective: 'Tell SVG shapes from canvas pixels.',
          instructions: 'Which is true of a bar drawn with D3 in SVG, but not of a bar drawn with Chart.js on a canvas?',
          options: [
            'It is an element you can select, style with CSS and listen to for clicks',
            'It draws faster when there are 100,000 bars',
            'It needs no JavaScript to change when the data changes',
            'It is invisible to screen readers',
          ],
          correctOptionIndex: 0,
          wrongOptionFeedback: {
            1: 'Many thousands of elements are slow; that is where a canvas wins.',
            2: 'Both need code, such as a join or chart.update(), to follow new data.',
            3: 'SVG elements, with a title, can be read; a canvas cannot.',
          },
          hints: [
            'Count the rect elements in the experiment’s Console.',
            'What did document.body.textContent show for the canvas pie chart?',
          ],
          explanation: 'SVG shapes are DOM elements: selectable, styleable, clickable and describable. A canvas keeps only pixels, which is faster for huge numbers of shapes.',
        ),
        LessonExercise(
          id: 'l8_d3_ex2',
          type: AssessmentType.codeCompletion,
          conceptTag: 'linear_scale',
          learningObjective: 'Use a scale to turn values into sizes.',
          instructions: 'D3 is loaded. Complete barHeights(values, maxHeight): make a linear scale from 0–largest value to 0–maxHeight, and return each value’s height, rounded to a whole number.',
          starterCode: 'function barHeights(values, maxHeight) {\n  // const y = d3.scaleLinear()...\n}',
          page: ExercisePage(
            html: '<div id="app"></div>\n<script src="vendor/d3.js"></script>',
          ),
          behavioralTests: [
            BehavioralTestCase(
              description: 'the largest value fills the height',
              assertionScript: 'return JSON.stringify(barHeights([4, 9, 6, 12], 120)) === "[40,90,60,120]";',
            ),
            BehavioralTestCase(
              description: 'heights are rounded',
              assertionScript:
                  'return JSON.stringify(barHeights([1, 3], 10)) === "[3,10]";',
            ),
          ],
          hints: [
            'd3.scaleLinear().domain([0, d3.max(values)]).range([0, maxHeight])',
            'A scale is a function: values.map((value) => Math.round(y(value))).',
          ],
          referenceSolution: 'function barHeights(values, maxHeight) {\n  const y = d3.scaleLinear().domain([0, d3.max(values)]).range([0, maxHeight]);\n  return values.map((value) => Math.round(y(value)));\n}',
          explanation: 'The domain comes from the data and the range from the space available, so the tallest bar always fits however large the numbers are.',
        ),
        LessonExercise(
          id: 'l8_d3_ex3',
          type: AssessmentType.debugging,
          conceptTag: 'data_join',
          learningObjective: 'Keep one shape per value with join.',
          instructions: 'drawBars(svg, values) should show one bar per value. Calling it a second time with new values adds bars on top of the old ones instead of replacing them. Fix it with a data join.',
          starterCode: "function drawBars(svg, values) {\n  values.forEach((value, i) => {\n    svg.append('rect')\n      .attr('x', i * 20)\n      .attr('width', 15)\n      .attr('height', value);\n  });\n}",
          page: ExercisePage(
            html: '<div id="app"></div>\n<script src="vendor/d3.js"></script>',
          ),
          behavioralTests: [
            BehavioralTestCase(
              description: 'one rect per value',
              assertionScript: "const svg = d3.select('body').append('svg'); drawBars(svg, [5, 8, 3]); return svg.selectAll('rect').size() === 3;",
            ),
            BehavioralTestCase(
              description: 'drawing again replaces the old bars',
              assertionScript: "const svg = d3.select('body').append('svg'); drawBars(svg, [5, 8, 3]); drawBars(svg, [2, 4]); return svg.selectAll('rect').size() === 2 && svg.select('rect').attr('height') === '2';",
            ),
          ],
          hints: [
            "Start from svg.selectAll('rect').data(values).join('rect').",
            'Then set x, width and height with functions of each value and index.',
          ],
          referenceSolution: "function drawBars(svg, values) {\n  svg.selectAll('rect')\n    .data(values)\n    .join('rect')\n    .attr('x', (value, i) => i * 20)\n    .attr('width', 15)\n    .attr('height', (value) => value);\n}",
          explanation: 'append always adds. The join compares the values with the rects already there, removes the extra one, reuses the rest and returns them all, so the attributes set afterwards apply to every bar.',
        ),
      ],
    ),
  ],
);
