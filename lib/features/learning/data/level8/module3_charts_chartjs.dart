import '../../domain/curriculum_models.dart';

/// Level 8, Module 3: drawing charts on a canvas, by hand and with
/// Chart.js.
///
/// Book connection: Chapter 4 (image effects), which swapped prepared
/// pictures. Modernized with charts drawn from live data, and with care for
/// people who cannot see the canvas.
final CurriculumModule level8Module3 = CurriculumModule(
  id: 'l8_m3_charts_chartjs',
  level: CurriculumLevel.level8Frameworks,
  title: 'Module 3: Charts with Chart.js',
  description: 'Turn numbers into pictures on a canvas, and keep them readable for everyone.',
  lessons: const [
    Lesson(
      id: 'l8_charts_chartjs',
      contentVersion: 1,
      level: CurriculumLevel.level8Frameworks,
      moduleId: 'l8_m3_charts_chartjs',
      moduleTitle: 'Module 3: Charts with Chart.js',
      orderIndex: 37,
      title: 'Pictures of Numbers: Chart.js',
      subtitle: 'Canvas pixels, a chart from one settings object, updating, destroying and accessibility',
      estimatedMinutes: 24,
      prerequisiteLessonIds: [
        'l8_using_libraries',
        'l4_creating_updating_page',
      ],
      analogy: 'A canvas is a painting: once the paint is down, there are only colours, no separate bars you can pick up. Chart.js is a painter you hand a description to, such as “a bar chart of these numbers with these labels”. It paints it, and when you change the description and ask it to update, it paints the picture again.',
      tokenDefinitions: {
        '<canvas>':
            'An element that is a grid of pixels you draw on with JavaScript.',
        'getContext':
            'Gets the drawing tools for a canvas; "2d" is for flat drawing.',
        'fillRect':
            'Paints a filled rectangle at x, y with a width and height.',
        'fillStyle': 'The colour the next shapes are filled with.',
        'getImageData': 'Reads the colours of pixels back from the canvas.',
        'Chart': 'The global Chart.js defines; new Chart(canvas, config) draws a chart.',
        'type': 'The kind of chart: bar, line, pie and others.',
        'data.labels': 'The names along the axis, one per value.',
        'datasets': 'One or more series of values, each with its own label and colours.',
        'options': 'Settings such as animation, axes and legends.',
        'update()': 'Redraws the chart after its data has changed.',
        'destroy()':
            'Removes a chart and its listeners so the canvas can be reused.',
        'Chart.getChart': 'Finds the chart already drawn on a canvas, if any.',
        'role="img"': 'Tells assistive technology an element is a picture, to be described by its label.',
        'aria-label':
            'Text that names or describes an element for screen readers.',
      },
      keyTerms: {
        'Canvas':
            'A pixel surface. What is drawn is not part of the page’s DOM.',
        'Chart configuration':
            'One object describing the chart’s type, data and options.',
        'Declarative': 'Describing what you want, a bar chart of these numbers, and letting the library work out how.',
        'Text alternative':
            'Words or a table that give the same information as a picture.',
      },
      introduction: 'Numbers are easier to compare as pictures. A canvas element lets JavaScript paint pixels, and you could draw every bar, axis and label yourself. Chart.js does that work: you describe the chart in one object, its type, labels and values, and it draws, scales and labels it, and redraws when the data changes. Because a canvas is only pixels, this lesson also shows how to keep the information available to people who cannot see it.',
      problemSolved: 'Hand-drawing charts takes many lines of maths for scales, axes, labels and resizing. Prepared chart images go out of date. A chart library draws from live data with a short description.',
      whyJsNeedsIt: 'Dashboards, progress screens, fitness and money apps all show numbers as charts. The canvas API is fast but very low level, so libraries such as Chart.js are how most pages draw charts.',
      commonMisunderstandings: [
        'Bars on a canvas are not elements. You cannot select them, style them with CSS or read them with textContent.',
        'Screen readers cannot see a canvas. Give it role="img" and an aria-label, and offer the numbers as text or a table.',
        'Changing chart.data does nothing on screen until chart.update() runs.',
        'A canvas can hold only one chart. Destroy the old chart before drawing a new one on the same canvas.',
        'Chart.js needs its script loaded first; Chart is undefined otherwise.',
        'Animations look nice but make charts slower to settle; turn them off when testing or for people who prefer reduced motion.',
      ],
      mentalModel: MentalModelDiagram(
        title: 'Describe, draw, change, redraw',
        caption: 'The configuration describes the chart; Chart.js turns it into pixels whenever you ask.',
        asciiOrSteps: "config { type: 'bar', data: { labels, datasets }, options }\n        │ new Chart(canvas, config)\n        ▼\n   pixels on the canvas      (no elements for the bars)\n        ▲\n        │ change chart.data, then chart.update()",
        connections: 'Level 4 created and updated elements in the DOM. A canvas is the opposite: one element, and everything inside is paint. The next lesson uses SVG, where every bar is a real element again.',
        steps: [
          'Put a canvas on the page.',
          'Describe the chart in a configuration object and create it with new Chart.',
          'Change chart.data, then call update() to redraw.',
          'Describe the chart in words for people who cannot see it, and destroy it when it is no longer needed.',
        ],
      ),
      demoCode: r'''const canvas = document.createElement('canvas');
document.body.append(canvas);
const chart = new Chart(canvas, {
  type: 'bar',
  data: {
    labels: ['Mon', 'Tue', 'Wed'],
    datasets: [{ label: 'Pages read', data: [12, 30, 18] }],
  },
  options: { animation: false },
});
console.log(chart.config.type);
console.log(chart.data.datasets[0].data.length);
chart.data.labels.push('Thu');
chart.data.datasets[0].data.push(25);
chart.update();
console.log(chart.scales.x.ticks.length);
console.log(canvas.childElementCount);''',
      demoLineNotes: [
        CodeLineNote(lineLabel: 'Line 1', explanation: 'A canvas to draw on.'),
        CodeLineNote(lineLabel: 'Line 2', explanation: 'Put on the page.'),
        CodeLineNote(
          lineLabel: 'Line 3',
          explanation: 'Chart was defined by vendor/chart.js. It draws on the canvas from a description.',
        ),
        CodeLineNote(lineLabel: 'Line 4', explanation: 'The kind of chart.'),
        CodeLineNote(lineLabel: 'Line 5', explanation: 'The data.'),
        CodeLineNote(lineLabel: 'Line 6', explanation: 'One label per bar.'),
        CodeLineNote(
          lineLabel: 'Line 7',
          explanation:
              'One series of values, with its own label for the legend.',
        ),
        CodeLineNote(lineLabel: 'Line 8', explanation: 'data ends.'),
        CodeLineNote(
          lineLabel: 'Line 9',
          explanation: 'No animation, so it is drawn at once.',
        ),
        CodeLineNote(
          lineLabel: 'Line 10',
          explanation: 'The chart is drawn now.',
        ),
        CodeLineNote(
          lineLabel: 'Line 11',
          explanation: 'The chart keeps its configuration: bar.',
        ),
        CodeLineNote(lineLabel: 'Line 12', explanation: 'Three values.'),
        CodeLineNote(lineLabel: 'Line 13', explanation: 'A new day…'),
        CodeLineNote(lineLabel: 'Line 14', explanation: '…and its value.'),
        CodeLineNote(
          lineLabel: 'Line 15',
          explanation: 'Redraws from the changed data.',
        ),
        CodeLineNote(
          lineLabel: 'Line 16',
          explanation: 'The x axis now has four labels.',
        ),
        CodeLineNote(
          lineLabel: 'Line 17',
          explanation:
              'Still no elements inside the canvas: the bars are pixels.',
        ),
      ],
      demoExpectedOutput: 'bar\n3\n4\n0',
      demoWhyItOccurs: 'new Chart reads the configuration and paints the chart. The chart object keeps the data, so pushing a label and a value and calling update() redraws it with four bars. All of it is paint on the canvas, so the canvas has no child elements.',
      workedExamples: [
        WorkedExample(
          title: 'A bar chart by hand',
          code: r'''const canvas = document.createElement('canvas');
canvas.width = 200;
canvas.height = 120;
document.body.append(canvas);
const ctx = canvas.getContext('2d');
const pages = [12, 30, 18];
const max = Math.max(...pages);
const heights = pages.map((value) => Math.round((value / max) * canvas.height));
heights.forEach((height, i) => {
  ctx.fillStyle = '#0f5c45';
  ctx.fillRect(i * 60 + 10, canvas.height - height, 40, height);
});
console.log('bar heights:', heights.join(', '));
console.log('pixel alpha:', ctx.getImageData(30, 119, 1, 1).data[3]);''',
          expectedOutput: 'bar heights: 48, 120, 72\npixel alpha: 255',
          explanation: 'This is what Chart.js does underneath, without axes, labels, legends, resizing or animation. Each value is scaled so the biggest fills the height, and canvas y counts down from the top, so a bar starts at height minus its own height. Afterwards only pixel colours remain: reading one inside the first bar gives full opacity, 255.',
          lineNotes: [
            CodeLineNote(lineLabel: 'Line 1', explanation: 'A canvas.'),
            CodeLineNote(lineLabel: 'Line 2', explanation: '200 pixels wide.'),
            CodeLineNote(lineLabel: 'Line 3', explanation: '120 pixels high.'),
            CodeLineNote(lineLabel: 'Line 4', explanation: 'Put on the page.'),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'The 2D drawing tools.',
            ),
            CodeLineNote(lineLabel: 'Line 6', explanation: 'The values.'),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation: 'The largest value, 30.',
            ),
            CodeLineNote(
              lineLabel: 'Line 8',
              explanation: 'Scales each value to the canvas height.',
            ),
            CodeLineNote(
              lineLabel: 'Line 9',
              explanation: 'One bar per value.',
            ),
            CodeLineNote(lineLabel: 'Line 10', explanation: 'Emerald paint.'),
            CodeLineNote(
              lineLabel: 'Line 11',
              explanation: 'x, then y from the bottom up, width 40, height.',
            ),
            CodeLineNote(lineLabel: 'Line 12', explanation: 'The loop ends.'),
            CodeLineNote(
              lineLabel: 'Line 13',
              explanation: 'The scaled heights.',
            ),
            CodeLineNote(
              lineLabel: 'Line 14',
              explanation: 'Reads one pixel back: only colour is stored.',
            ),
          ],
        ),
        WorkedExample(
          title: 'One chart per canvas',
          code: r'''const canvas = document.createElement('canvas');
document.body.append(canvas);
const config = () => ({ type: 'line', data: { labels: ['a', 'b'], datasets: [{ data: [1, 2] }] }, options: { animation: false } });
new Chart(canvas, config());
try {
  new Chart(canvas, config());
} catch (error) {
  console.log(error.message.startsWith('Canvas is already in use'));
}
Chart.getChart(canvas).destroy();
const fresh = new Chart(canvas, config());
console.log(Chart.getChart(canvas) === fresh);''',
          expectedOutput: 'true\ntrue',
          explanation: 'A chart attaches listeners and memory to its canvas, so Chart.js refuses to draw a second chart on top. Chart.getChart finds the existing one and destroy() releases it, after which the canvas can be reused. Forgetting this is a common leak in pages that redraw charts, like the listeners in Level 9 Module 3.',
          lineNotes: [
            CodeLineNote(lineLabel: 'Line 1', explanation: 'A canvas.'),
            CodeLineNote(lineLabel: 'Line 2', explanation: 'Put on the page.'),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation:
                  'A function returning a fresh configuration each time.',
            ),
            CodeLineNote(lineLabel: 'Line 4', explanation: 'The first chart.'),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'Try a second on the same canvas.',
            ),
            CodeLineNote(lineLabel: 'Line 6', explanation: 'This throws.'),
            CodeLineNote(lineLabel: 'Line 7', explanation: 'Caught here.'),
            CodeLineNote(
              lineLabel: 'Line 8',
              explanation: 'The message says the canvas is in use.',
            ),
            CodeLineNote(lineLabel: 'Line 9', explanation: 'catch ends.'),
            CodeLineNote(
              lineLabel: 'Line 10',
              explanation: 'Finds the old chart and destroys it.',
            ),
            CodeLineNote(
              lineLabel: 'Line 11',
              explanation: 'Now a new chart is allowed.',
            ),
            CodeLineNote(
              lineLabel: 'Line 12',
              explanation: 'The canvas holds the new chart.',
            ),
          ],
        ),
      ],
      prediction: PredictionPrompt(
        question: 'A pie chart labelled Yes and No is drawn. Does the page’s text contain “Yes”?',
        code: r'''const canvas = document.createElement('canvas');
document.body.append(canvas);
new Chart(canvas, {
  type: 'pie',
  data: { labels: ['Yes', 'No'], datasets: [{ data: [3, 1] }] },
  options: { animation: false },
});
console.log(document.body.textContent.includes('Yes'));''',
        options: [
          'false',
          'true',
          'undefined',
          'TypeError: Cannot read properties of null',
        ],
        correctIndex: 0,
        whyItOccurs: 'The legend shows “Yes” on screen, but it is painted pixels, not text in the DOM. That is also what a screen reader finds: nothing. The chart needs a text alternative.',
        wrongOptionFeedback: {
          1: 'You can see the word, but it is paint on the canvas, not page text.',
          2: 'includes always returns true or false.',
          3: 'The canvas exists on the page, so the chart is drawn without errors.',
        },
      ),
      experiment: ExperimentPrompt(
        instructions: 'A reading log drawn with Chart.js from the app’s offline copy. Add days, switch the chart type, and keep the table, the text alternative, in step with the picture.',
        starterHtml: r'''<h1>Pages read</h1>
<canvas id="chart" role="img" aria-label="Bar chart of pages read each day"></canvas>
<form id="add">
  <label>Day <input id="day" value="Thu" size="5"></label>
  <label>Pages <input id="pages" type="number" value="25" min="0"></label>
  <button type="submit">Add</button>
</form>
<button id="type" type="button">Switch to line</button>
<table><caption>The same numbers as a table</caption><tbody id="rows"></tbody></table>
<script src="vendor/chart.js"></script>''',
        starterCss: r'''body { font: 16px sans-serif; padding: 12px; }
canvas { max-height: 240px; }
form, #type { margin: 8px 0; }
input, button { font: inherit; min-height: 44px; }
td { padding: 2px 12px 2px 0; }''',
        starterJs: r'''const $ = (selector) => document.querySelector(selector);
const labels = ['Mon', 'Tue', 'Wed'];
const values = [12, 30, 18];
const reduceMotion = matchMedia('(prefers-reduced-motion: reduce)').matches;

function makeChart(type) {
  return new Chart($('#chart'), {
    type,
    data: { labels, datasets: [{ label: 'Pages read', data: values, backgroundColor: '#0f5c45', borderColor: '#0f5c45' }] },
    options: { animation: reduceMotion ? false : { duration: 400 } },
  });
}
let chart = makeChart('bar');

function renderTable() {
  $('#rows').replaceChildren(...labels.map((label, i) => {
    const row = document.createElement('tr');
    row.append(Object.assign(document.createElement('td'), { textContent: label }));
    row.append(Object.assign(document.createElement('td'), { textContent: values[i] }));
    return row;
  }));
  const total = values.reduce((a, b) => a + b, 0);
  $('#chart').setAttribute('aria-label', `Chart of pages read: ${total} pages over ${labels.length} days`);
}

$('#add').addEventListener('submit', (event) => {
  event.preventDefault();
  labels.push($('#day').value);
  values.push(Number($('#pages').value));
  chart.update();
  renderTable();
});

$('#type').addEventListener('click', () => {
  const next = chart.config.type === 'bar' ? 'line' : 'bar';
  chart.destroy();
  chart = makeChart(next);
  $('#type').textContent = `Switch to ${next === 'bar' ? 'line' : 'bar'}`;
});
renderTable();
console.log('Chart.js', Chart.version);''',
        thingsToTry: [
          'Add a day. The chart and the table both update: the chart from chart.update(), the table from renderTable().',
          'Remove chart.update() and add another day. The table changes but the picture does not.',
          'Remove chart.destroy() from the type button and tap it. The Console shows that the canvas is already in use.',
          'Change type to \'pie\' or \'doughnut\' in makeChart. The same data, a different picture.',
          'Read the canvas’s aria-label in the Elements view: that sentence is all a screen reader hears about the chart.',
        ],
      ),
      explanationSummary: 'A canvas is pixels. Chart.js draws a chart on it from one configuration object, keeps the data so you can change it and call update(), and must be destroyed before the canvas is reused. Because the bars are not elements, give the canvas a label and offer the numbers as text.',
      underlyingRule: 'The 2D canvas context paints into a bitmap; nothing drawn keeps an identity, so the browser has no elements to style, select or read aloud. Chart.js keeps its own model of the chart in JavaScript, works out scales and layout from the data and the canvas size, and repaints the whole bitmap on update, resize or animation frames.',
      howToApplyElsewhere: 'Use a chart library when you need axes, legends, tooltips and resizing; draw by hand only for tiny, simple graphics. Always pair a chart with a text alternative: a summary in aria-label and the numbers in a table. Respect prefers-reduced-motion. Destroy charts in parts of the page that open and close.',
      legacyComparison: LegacyComparison(
        bookChapter: 'Chapter 4, Image Effects (swapping prepared pictures)',
        legacyCode: r'''<!-- Book-era style (paraphrased) -->
<img name="chart" src="sales-week1.gif">
<a href="#" onclick="document.images['chart'].src =
   'sales-week2.gif'; return false;">Next week</a>
<!-- someone draws a new image every week -->''',
        modernCode: r'''<canvas id="chart" role="img"
        aria-label="Sales by week"></canvas>
<script src="vendor/chart.js"></script>
<script type="module" src="main.js"></script>

// main.js: drawn from the data itself
const chart = new Chart(canvas, { type: 'bar', data });
chart.data = nextWeek; chart.update();''',
        whatChanged: [
          'Prepared images had to be redrawn by hand whenever the numbers changed. A chart library draws from live data.',
          'Images were blurry on high-resolution screens; Chart.js draws at the screen’s real resolution.',
          'Inline onclick handlers are replaced by listeners in a module, which the sandbox’s security rules allow.',
          'Charts can respond: tooltips, resizing, and switching type without new pictures.',
          'Accessibility is part of the job: role="img", a written summary and a table give the same information without sight.',
        ],
      ),
      exercises: [
        LessonExercise(
          id: 'l8_charts_ex1',
          type: AssessmentType.multipleChoice,
          conceptTag: 'canvas_accessibility',
          learningObjective:
              'Make a canvas chart’s information available to everyone.',
          instructions: 'A Chart.js bar chart shows monthly sales. How does someone using a screen reader get the numbers?',
          options: [
            'Give the canvas role="img" and an aria-label summary, and offer the numbers as a table too',
            'Screen readers read the bars from the canvas automatically',
            'Chart.js adds hidden text for every bar to the page',
            'Set the chart’s title option; it becomes text on the page',
          ],
          correctOptionIndex: 0,
          wrongOptionFeedback: {
            1: 'A canvas holds only pixels; there is nothing for a screen reader to read.',
            2: 'Remember the prediction: the labels were not in the page’s text.',
            3: 'The title is painted on the canvas like everything else.',
          },
          hints: [
            'Is the word “Yes” in the page text after drawing a pie chart?',
            'The information must exist somewhere as text.',
          ],
          explanation: 'Canvas content is invisible to assistive technology. A label describes the picture and a table gives the exact values, so nobody depends on seeing the chart.',
        ),
        LessonExercise(
          id: 'l8_charts_ex2',
          type: AssessmentType.codeCompletion,
          conceptTag: 'chart_config',
          learningObjective: 'Describe a chart in a configuration object.',
          instructions: "Chart.js is loaded. Complete makeChart(canvas, labels, values): it draws a bar chart on canvas with those labels, one dataset labelled 'Pages' holding values, and animation turned off, and returns the chart.",
          starterCode: "function makeChart(canvas, labels, values) {\n  // return new Chart(canvas, { ... })\n}",
          page: ExercisePage(
            html:
                '<div id="app"></div>\n<script src="vendor/chart.js"></script>',
          ),
          behavioralTests: [
            BehavioralTestCase(
              description: 'draws a bar chart of the values',
              assertionScript: "const c = document.createElement('canvas'); document.body.append(c); const chart = makeChart(c, ['Mon', 'Tue'], [3, 5]); return chart.config.type === 'bar' && chart.data.labels.length === 2 && chart.data.datasets[0].data[1] === 5;",
            ),
            BehavioralTestCase(
              description: "the dataset is labelled 'Pages'",
              assertionScript: "const c = document.createElement('canvas'); document.body.append(c); return makeChart(c, ['a'], [1]).data.datasets[0].label === 'Pages';",
            ),
            BehavioralTestCase(
              description: 'it does not animate',
              assertionScript: "const c = document.createElement('canvas'); document.body.append(c); return makeChart(c, ['a'], [1]).options.animation === false;",
            ),
          ],
          hints: [
            "The configuration has type, data: { labels, datasets: [...] } and options.",
            "Each dataset is an object: { label: 'Pages', data: values }.",
          ],
          referenceSolution: "function makeChart(canvas, labels, values) {\n  return new Chart(canvas, {\n    type: 'bar',\n    data: { labels, datasets: [{ label: 'Pages', data: values }] },\n    options: { animation: false },\n  });\n}",
          explanation: 'The whole chart is one description. Chart.js fills in everything you leave out, such as colours, axes and the legend, from its defaults.',
        ),
        LessonExercise(
          id: 'l8_charts_ex3',
          type: AssessmentType.debugging,
          conceptTag: 'chart_update',
          learningObjective: 'Redraw a chart after changing its data.',
          instructions: 'addDay(chart, label, value) adds a day to the data, but the chart on screen does not change. Fix it.',
          starterCode: 'function addDay(chart, label, value) {\n  chart.data.labels.push(label);\n  chart.data.datasets[0].data.push(value);\n}',
          page: ExercisePage(
            html:
                '<div id="app"></div>\n<script src="vendor/chart.js"></script>',
          ),
          behavioralTests: [
            BehavioralTestCase(
              description: 'the chart is redrawn with the new day',
              assertionScript: "const c = document.createElement('canvas'); document.body.append(c); const chart = new Chart(c, { type: 'bar', data: { labels: ['Mon', 'Tue'], datasets: [{ data: [1, 2] }] }, options: { animation: false } }); addDay(chart, 'Wed', 3); return chart.scales.x.ticks.length === 3;",
            ),
            BehavioralTestCase(
              description: 'the data holds the new day',
              assertionScript: "const c = document.createElement('canvas'); document.body.append(c); const chart = new Chart(c, { type: 'bar', data: { labels: ['Mon'], datasets: [{ data: [1] }] }, options: { animation: false } }); addDay(chart, 'Tue', 4); return chart.data.labels[1] === 'Tue' && chart.data.datasets[0].data[1] === 4;",
            ),
          ],
          hints: [
            'Changing chart.data only changes numbers in memory.',
            'Which method tells Chart.js to draw again?',
          ],
          referenceSolution: 'function addDay(chart, label, value) {\n  chart.data.labels.push(label);\n  chart.data.datasets[0].data.push(value);\n  chart.update();\n}',
          explanation: 'Chart.js does not watch its data for changes. update() recalculates the scales and repaints, which is when the third bar and its label appear.',
        ),
      ],
    ),
  ],
);
