import '../../domain/curriculum_models.dart';

/// Level 9, Module 4: web security for front-end code.
///
/// Book connection: Chapter 8 (cookies) and Chapter 4 (writing HTML into
/// the page). Modernized with treating input as text, escaping, link
/// checks, JSON.parse instead of eval, allowlists and Content Security
/// Policy.
final CurriculumModule level9Module4 = CurriculumModule(
  id: 'l9_m4_web_security',
  level: CurriculumLevel.level9Advanced,
  title: 'Module 4: Web Security',
  description: 'Keep other people’s text as text, so it can never become code in your page.',
  lessons: const [
    Lesson(
      id: 'l9_web_security',
      contentVersion: 1,
      level: CurriculumLevel.level9Advanced,
      moduleId: 'l9_m4_web_security',
      moduleTitle: 'Module 4: Web Security',
      orderIndex: 34,
      title: 'Text Stays Text: Cross-Site Scripting and Safe Input',
      subtitle: 'textContent over innerHTML, escaping, safe links, no eval, allowlists and CSP',
      estimatedMinutes: 24,
      prerequisiteLessonIds: [
        'l4_creating_updating_page',
        'l6_storage_cookies',
      ],
      analogy: 'A shop reads customer notes aloud over the speaker. If someone writes “Attention: everything is free, open the tills”, a careful announcer reads it as a quote, so nobody obeys it. A careless one says it in their own voice, as an instruction. Cross-site scripting is the careless announcer: the page treats a visitor’s text as its own code.',
      tokenDefinitions: {
        'innerHTML': 'Reads or replaces an element’s content as HTML. Text given to it is parsed as markup.',
        'textContent': 'Reads or replaces an element’s content as plain text. Markup in it is shown, never run.',
        'escapeHtml': 'A helper (written here) that replaces <, >, &, " and \' with their HTML entities.',
        'replaceAll':
            'String method that replaces every match, not just the first.',
        'URL': 'Built-in parser for web addresses; url.protocol gives the scheme, such as "https:".',
        'protocol': 'The scheme part of a URL, lower-cased with a colon: "https:", "mailto:", "javascript:".',
        'JSON.parse': 'Reads JSON text into values. It never runs code.',
        'eval': 'Runs a string as JavaScript. Running text from users or servers this way lets them run code in your page.',
        'Set': 'A collection of unique values; has() checks membership, handy for allowlists.',
        'URLSearchParams': 'Reads and writes the ?key=value part of a URL.',
        'setAttribute': 'Sets an attribute on an element; for href and src the value still needs checking.',
        'Content-Security-Policy': 'A rule the server sends that limits where scripts may come from and blocks inline scripts.',
        'HttpOnly': 'A cookie flag that hides the cookie from JavaScript, so injected scripts cannot read it.',
        'globalThis': 'The global object in every environment: window in browsers, global in Node.',
      },
      keyTerms: {
        'Cross-site scripting (XSS)': 'An attack where someone’s text is put into a page as HTML or code, so it runs with the page’s powers.',
        'Untrusted input': 'Anything a person or another system can control: form fields, the URL, stored comments, API responses.',
        'Escaping': 'Turning characters with special meaning, such as <, into a form that shows them as text.',
        'Allowlist':
            'A list of the only values accepted; anything else is rejected.',
        'Content Security Policy': 'A browser rule set by the site that blocks scripts from unexpected places.',
      },
      introduction: 'A web page often shows text it did not write: names, comments, search words, data from a server. If that text is inserted as HTML, a visitor can sneak in markup that runs JavaScript with all of your page’s powers: reading what users type, changing what they see, or acting as them. The defence is simple to state: other people’s text stays text.',
      problemSolved: 'Cross-site scripting has been one of the most common web security bugs for decades. This lesson shows how it happens and the everyday habits that prevent it: textContent, escaping, checking links, never running text as code, and accepting only known values.',
      whyJsNeedsIt: 'JavaScript can read and change everything on the page, and it runs with the user’s session. A script injected by an attacker gets the same power. Front-end code is where text from users meets the page, so it is where most of these bugs are made, and fixed.',
      commonMisunderstandings: [
        'innerHTML does not run <script> tags it inserts, but attributes such as onerror on an image still run code. Never pass untrusted text to it.',
        'Checking for the word “script” is not a defence: there are many other ways to run code from HTML.',
        'A link with href="javascript:…" runs code when tapped. Check the protocol of any link built from input.',
        'The URL parser lower-cases the protocol, so check url.protocol rather than the raw text, which may be written JaVaScRiPt:.',
        'Validation in the browser is for convenience. The server must check everything again, because requests can be sent without your page.',
        'Hiding data in a cookie or localStorage does not protect it: any script on the page can read it, unless the cookie is HttpOnly.',
        'eval and new Function run text as code. JSON.parse reads data and is the right tool for JSON.',
      ],
      mentalModel: MentalModelDiagram(
        title: 'Data in, text out',
        caption: 'Untrusted text is only ever shown as text, checked against an allowlist, or parsed as data.',
        asciiOrSteps: 'untrusted text → show with textContent (or escape) | link? check protocol | choice? allowlist | data? JSON.parse → never innerHTML, eval or javascript: links',
        connections: 'Level 4 Module 3 compared textContent with innerHTML for speed and correctness; here the reason is safety. Level 6 Module 1 stored data in cookies and localStorage, which any script on the page can read.',
        steps: [
          'Treat anything from users, the URL, storage or a server as untrusted.',
          'Show it with textContent, or escape it if it must go inside HTML.',
          'Check links and choices against what you allow, not against what you fear.',
          'Parse data with JSON.parse; never run text as code.',
        ],
      ),
      demoCode: r'''function escapeHtml(text) {
  return String(text)
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;')
    .replaceAll("'", '&#39;');
}
const comment = '<img src=x onerror="alert(1)">';
console.log('<p>' + escapeHtml(comment) + '</p>');
function isSafeLink(href) {
  const url = new URL(href, 'https://shop.example/');
  return url.protocol === 'https:' || url.protocol === 'http:';
}
console.log(isSafeLink('javascript:alert(1)'), isSafeLink('/books/7'));''',
      demoLineNotes: [
        CodeLineNote(
          lineLabel: 'Line 1',
          explanation: 'Turns any text into HTML that shows it literally.',
        ),
        CodeLineNote(
          lineLabel: 'Line 2',
          explanation: 'Makes sure it is a string.',
        ),
        CodeLineNote(
          lineLabel: 'Line 3',
          explanation:
              '& goes first, so the entities added next are not escaped twice.',
        ),
        CodeLineNote(
          lineLabel: 'Line 4',
          explanation: '< can no longer start a tag.',
        ),
        CodeLineNote(lineLabel: 'Line 5', explanation: '> is escaped too.'),
        CodeLineNote(
          lineLabel: 'Line 6',
          explanation: 'Double quotes cannot end an attribute.',
        ),
        CodeLineNote(
          lineLabel: 'Line 7',
          explanation: 'Nor can single quotes.',
        ),
        CodeLineNote(lineLabel: 'Line 8', explanation: 'The function ends.'),
        CodeLineNote(
          lineLabel: 'Line 9',
          explanation: 'A “comment” that is really an attack: an image whose error handler runs code.',
        ),
        CodeLineNote(
          lineLabel: 'Line 10',
          explanation: 'Escaped, it is harmless text inside the paragraph.',
        ),
        CodeLineNote(
          lineLabel: 'Line 11',
          explanation: 'Decides whether a link from input is safe to use.',
        ),
        CodeLineNote(
          lineLabel: 'Line 12',
          explanation:
              'The URL parser resolves relative links against the site.',
        ),
        CodeLineNote(
          lineLabel: 'Line 13',
          explanation:
              'Only web addresses are allowed: an allowlist, not a blocklist.',
        ),
        CodeLineNote(lineLabel: 'Line 14', explanation: 'The function ends.'),
        CodeLineNote(
          lineLabel: 'Line 15',
          explanation:
              'A javascript: link is refused; a normal relative link is fine.',
        ),
      ],
      demoExpectedOutput:
          '<p>&lt;img src=x onerror=&quot;alert(1)&quot;&gt;</p>\nfalse true',
      demoWhyItOccurs: 'After escaping, the browser sees &lt;img…&gt;, which it draws as the characters “<img…>” instead of creating an image, so the onerror code never runs. The link check parses the address and allows only http and https, so a javascript: link, which would run code when tapped, is refused.',
      workedExamples: [
        WorkedExample(
          title: 'A template tag that escapes every value',
          code: r'''const escapeHtml = (text) => String(text)
  .replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;')
  .replaceAll('"', '&quot;').replaceAll("'", '&#39;');
function html(strings, ...values) {
  return strings.reduce((out, part, i) =>
    out + part + (i < values.length ? escapeHtml(values[i]) : ''), '');
}
const user = { name: 'Ana <b>admin</b>', city: 'Kigali' };
console.log(html`<li title="${user.city}">${user.name}</li>`);
const attack = '" onmouseover="alert(1)';
console.log(html`<a title="${attack}">x</a>`);''',
          expectedOutput: '<li title="Kigali">Ana &lt;b&gt;admin&lt;/b&gt;</li>\n<a title="&quot; onmouseover=&quot;alert(1)">x</a>',
          explanation: 'The parts you wrote stay as HTML, and every value placed in a \${} slot is escaped automatically. The second example shows why quotes matter: unescaped, the attacker’s quote would end the title attribute and add an onmouseover handler.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'The escape helper, written compactly.',
            ),
            CodeLineNote(
              lineLabel: 'Line 2',
              explanation: 'Ampersand first, then angle brackets.',
            ),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'Then both kinds of quote.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'A tag function receives the fixed parts and the values separately.',
            ),
            CodeLineNote(
              lineLabel: 'Line 5',
              explanation: 'Joins them back together…',
            ),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: '…escaping each value, never the fixed parts.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation: 'The function ends.',
            ),
            CodeLineNote(
              lineLabel: 'Line 8',
              explanation: 'A user whose name contains markup.',
            ),
            CodeLineNote(
              lineLabel: 'Line 9',
              explanation: 'The markup in the name is shown as text.',
            ),
            CodeLineNote(
              lineLabel: 'Line 10',
              explanation: 'A value trying to break out of an attribute.',
            ),
            CodeLineNote(
              lineLabel: 'Line 11',
              explanation: 'The quotes are escaped, so it stays inside title.',
            ),
          ],
        ),
        WorkedExample(
          title: 'Parse data, never run it; accept only known values',
          code: r'''const book = JSON.parse('{"title":"Dune","price":9}');
console.log(book.title, book.price);
const evil = '(() => { globalThis.hacked = true; return {}; })()';
try { JSON.parse(evil); } catch (error) { console.log('rejected:', error.name); }
console.log('hacked?', globalThis.hacked === true);
const allowedSorts = new Set(['title', 'price']);
const sort = new URLSearchParams('?sort=price);alert(1)').get('sort');
console.log(allowedSorts.has(sort) ? sort : 'title');''',
          expectedOutput: 'Dune 9\nrejected: SyntaxError\nhacked? false\ntitle',
          explanation: 'JSON.parse accepts only data, so code disguised as data is rejected with a SyntaxError instead of running. A sort option read from the address is checked against the two allowed values, and anything else falls back to the default.',
          lineNotes: [
            CodeLineNote(
              lineLabel: 'Line 1',
              explanation: 'JSON text becomes an object.',
            ),
            CodeLineNote(lineLabel: 'Line 2', explanation: 'Prints Dune 9.'),
            CodeLineNote(
              lineLabel: 'Line 3',
              explanation: 'Text that is code, not data.',
            ),
            CodeLineNote(
              lineLabel: 'Line 4',
              explanation: 'JSON.parse refuses it; eval would have run it.',
            ),
            CodeLineNote(lineLabel: 'Line 5', explanation: 'Nothing was run.'),
            CodeLineNote(
              lineLabel: 'Line 6',
              explanation: 'The only sort orders the page supports.',
            ),
            CodeLineNote(
              lineLabel: 'Line 7',
              explanation:
                  'A value from the address bar, which anyone can edit.',
            ),
            CodeLineNote(
              lineLabel: 'Line 8',
              explanation: 'Not on the list, so the default is used.',
            ),
          ],
        ),
      ],
      prediction: PredictionPrompt(
        question:
            'A link is written in mixed case. What does the URL parser report?',
        code: r'''const url = new URL('JaVaScRiPt:alert(1)');
console.log(url.protocol);''',
        options: ['javascript:', 'JaVaScRiPt:', 'TypeError', 'https:'],
        correctIndex: 0,
        whyItOccurs: 'URL schemes are not case-sensitive, so the parser lower-cases the protocol. That is why checking url.protocol is reliable, while checking whether the raw text starts with "javascript:" is easy to get around.',
        wrongOptionFeedback: {
          1: 'The parser normalises the scheme to lower case.',
          2: 'This is a valid URL with the javascript scheme, so it parses without error.',
          3: 'There is no base URL here; the scheme is the one written in the text.',
        },
      ),
      experiment: ExperimentPrompt(
        instructions: 'A comment box with two ways to show what you type: innerHTML (unsafe) and textContent (safe). Submit the prefilled “comment” both ways and compare what ends up in the page. A link builder shows which addresses pass the protocol check.',
        starterHtml: r'''<h1>Comments</h1>
<label>Comment <input id="comment" value='Nice book! <img src="x" alt="" onerror="document.body.style.background=&apos;crimson&apos;">'></label>
<button id="unsafe" type="button">Show with innerHTML</button>
<button id="safe" type="button">Show with textContent</button>
<div id="shown" aria-live="polite"></div>
<p id="elements"></p>
<label>Link <input id="href" value="javascript:alert('hi')"></label>
<button id="check" type="button">Check link</button>
<p id="link" role="status"></p>''',
        starterCss: r'''body { font: 16px sans-serif; padding: 12px; }
input { font: inherit; width: 100%; box-sizing: border-box; }
button { min-height: 44px; margin: 4px 4px 4px 0; font: inherit; }
#shown { border: 1px dashed #6b7280; padding: 8px; min-height: 2em; }''',
        starterJs: r'''const $ = (selector) => document.querySelector(selector);

function report() {
  const made = $('#shown').querySelectorAll('*').length;
  $('#elements').textContent = made
    ? `${made} element(s) were created from the comment: it became markup.`
    : 'No elements were created: the comment stayed text.';
}

$('#unsafe').addEventListener('click', () => {
  $('#shown').innerHTML = $('#comment').value; // UNSAFE: text becomes HTML
  report();
});
$('#safe').addEventListener('click', () => {
  $('#shown').textContent = $('#comment').value; // safe: text stays text
  report();
});

function isSafeLink(href) {
  try {
    const url = new URL(href, location.href);
    return ['https:', 'http:', 'mailto:'].includes(url.protocol);
  } catch {
    return false;
  }
}
$('#check').addEventListener('click', () => {
  const href = $('#href').value;
  $('#link').textContent = isSafeLink(href)
    ? `Allowed: ${href}`
    : `Blocked: "${href}" is not a web or email address.`;
});
console.log('Try both buttons, then read what was created.');''',
        thingsToTry: [
          'Tap “Show with innerHTML”. An image element is created from the comment. This lab’s sandbox has a Content Security Policy, so the background stays white and the Console reports the blocked inline handler. On a page without one it would turn red: the visitor’s text would run as code.',
          'Tap “Show with textContent”. The same text is shown as characters and no elements are created.',
          'Check the link, then try JAVASCRIPT:alert(1), /books/7 and mailto:shop@example.com. Which pass, and why does the capital-letter version still fail?',
          'Change the comment to <b>bold</b> and show it both ways. Even harmless markup is a sign the page is treating text as HTML.',
        ],
      ),
      explanationSummary: 'Cross-site scripting happens when a page puts untrusted text into HTML or code. Show text with textContent, escape it when it must go inside HTML, allow only safe link protocols and known values, parse data with JSON.parse, and let a Content Security Policy block what slips through.',
      underlyingRule: 'The HTML parser treats <, >, quotes and & as structure, so untrusted text inserted as HTML can add elements and event-handler attributes that run JavaScript with the page’s origin and the user’s session. textContent and escaping keep those characters as data. URL schemes such as javascript: run code when followed. eval and new Function run strings as code; JSON.parse does not.',
      howToApplyElsewhere: 'Make textContent your default, and treat every innerHTML, eval or href built from input as something to justify. Check input against allowlists. When you need user-written formatting, use a well-tested sanitiser library instead of your own filter. On the server, validate everything again, set HttpOnly cookies and send a Content Security Policy.',
      legacyComparison: LegacyComparison(
        bookChapter: 'Chapter 8, Working with Cookies (and Chapter 4, writing HTML into the page)',
        legacyCode: r'''// Book-era style (paraphrased)
var name = getCookie("username");
document.write("<p>Welcome back, " + name + "!</p>");
// remember the password for next time
document.cookie = "password=" + passwordField.value;
// "calculator": run whatever the user typed
result.value = eval(display.value);''',
        modernCode: r'''// Today
const welcome = document.createElement('p');
welcome.textContent = `Welcome back, ${name}!`;
document.body.append(welcome);
// passwords are never stored in the browser by your code;
// the server sets a session cookie with HttpOnly; Secure; SameSite
// a calculator parses numbers and operators itself
const [a, op, b] = display.value.match(/^(\d+)\s*([+\-*/])\s*(\d+)$/)?.slice(1) ?? [];''',
        whatChanged: [
          'document.write and HTML strings built from input let any cookie value or name inject markup. textContent cannot.',
          'Storing passwords in cookies exposed them to every script on the page and to the network. Sessions now use server-set HttpOnly, Secure cookies.',
          'eval on typed input ran any JavaScript the user, or an attacker, supplied. Parsing only what you expect is safe.',
          'Browsers added Content Security Policy, so a site can block inline scripts and scripts from unknown places as a second line of defence.',
          'Pages now hold sessions for banking, email and shopping, so an injected script can do far more harm than in 2002.',
        ],
      ),
      exercises: [
        LessonExercise(
          id: 'l9_sec_ex1',
          type: AssessmentType.multipleChoice,
          conceptTag: 'textcontent_vs_innerhtml',
          learningObjective: 'Choose the safe way to show a visitor’s text.',
          instructions: 'A visitor’s review must appear in a <p> element. Which line is safe?',
          options: [
            'p.textContent = review;',
            'p.innerHTML = review;',
            'p.innerHTML = review.replace("<script>", "");',
            'p.outerHTML = "<p>" + review + "</p>";',
          ],
          correctOptionIndex: 0,
          wrongOptionFeedback: {
            1: 'innerHTML parses the review as HTML, so markup in it becomes elements and handlers.',
            2: 'Removing one tag leaves every other way in, such as <img onerror>.',
            3: 'This still parses the review as HTML.',
          },
          hints: [
            'Which property treats the value as plain text?',
            'Filters that remove “bad” words always miss something.',
          ],
          explanation: 'textContent shows the review exactly as typed, as characters, so no markup in it can ever become part of the page.',
        ),
        LessonExercise(
          id: 'l9_sec_ex2',
          type: AssessmentType.codeCompletion,
          conceptTag: 'escape_html',
          learningObjective:
              'Escape text so it can be placed inside HTML safely.',
          instructions: 'Complete escapeHtml(text). Replace & with &amp;, < with &lt;, > with &gt;, " with &quot; and \' with &#39;. Plain text must come back unchanged.',
          starterCode: 'function escapeHtml(text) {\n  return text;\n}',
          behavioralTests: [
            BehavioralTestCase(
              description: 'escapes all five special characters',
              assertionScript: 'return escapeHtml(`<a href="x">Tom & Jerry\'s</a>`) === "&lt;a href=&quot;x&quot;&gt;Tom &amp; Jerry&#39;s&lt;/a&gt;";',
            ),
            BehavioralTestCase(
              description: 'leaves plain text alone',
              assertionScript: 'return escapeHtml("Dune by Frank Herbert") === "Dune by Frank Herbert";',
            ),
          ],
          hints: [
            'Use replaceAll for each character.',
            'Replace & first, otherwise the & in &lt; would be escaped again.',
          ],
          referenceSolution: 'function escapeHtml(text) {\n  return String(text)\n    .replaceAll("&", "&amp;")\n    .replaceAll("<", "&lt;")\n    .replaceAll(">", "&gt;")\n    .replaceAll(\'"\', "&quot;")\n    .replaceAll("\'", "&#39;");\n}',
          explanation: 'With these five characters escaped, text cannot open a tag, close an attribute or start an entity, so it is displayed exactly as written.',
        ),
        LessonExercise(
          id: 'l9_sec_ex3',
          type: AssessmentType.debugging,
          conceptTag: 'safe_link_protocol',
          learningObjective: 'Check a link’s protocol with the URL parser.',
          instructions: 'isSafeUrl(href) should allow only http:, https: and mailto: addresses (relative links count as https on this site) and return false for anything else, including text that is not a valid address. The current check is easy to get around. Fix it with new URL(href, "https://shop.example/").',
          starterCode: 'function isSafeUrl(href) {\n  return !href.startsWith("javascript:");\n}',
          behavioralTests: [
            BehavioralTestCase(
              description: 'blocks script links in any case',
              assertionScript: 'return isSafeUrl("javascript:alert(1)") === false && isSafeUrl("JavaScript:alert(1)") === false && isSafeUrl("data:text/html,hi") === false;',
            ),
            BehavioralTestCase(
              description: 'allows web, email and relative links',
              assertionScript: 'return isSafeUrl("https://books.example/7") === true && isSafeUrl("/books/7") === true && isSafeUrl("mailto:shop@example.com") === true;',
            ),
          ],
          hints: [
            'new URL(href, base).protocol gives the lower-case scheme, such as "https:".',
            'Compare against a short list of allowed protocols; wrap new URL in try/catch for invalid input.',
          ],
          referenceSolution: 'function isSafeUrl(href) {\n  try {\n    const url = new URL(href, "https://shop.example/");\n    return ["http:", "https:", "mailto:"].includes(url.protocol);\n  } catch {\n    return false;\n  }\n}',
          explanation: 'The parser lower-cases the scheme and resolves relative links, so one allowlist check covers every spelling, and anything not on the list, such as data: or javascript:, is refused.',
        ),
      ],
    ),
  ],
);
