# Book-to-curriculum coverage

## Source review

Source: Chuck Easttom, *Learn JavaScript: Web Programming/Development*, Wordware Publishing, 2002, supplied as a 270-page PDF outside this project. The complete PDF text was extracted locally (52,055 words) and reviewed for its chapter contents, examples, and historical browser techniques. The book is useful as a topic and project source, but its JavaScript, HTML, browser, and security guidance is old. Every example in the app is rewritten and checked against current JavaScript behavior. No book prose, figure, exercise, or PDF is included in the app.

**Readability:** prose pages are text-readable. Seventeen interior pages are blank. PDF page 52 (printed page 36, Chapter 3) contains two rendered Internet Explorer screenshots labelled Figure 3-2 and Figure 3-3. On inspection at full-page render, their labels are readable: the first shows a JavaScript `prompt` asking for a name, and the second shows an `alert` greeting. These historical dialogs do not change the Event Loop lesson. Their modernized context is mapped to Level 6 Module 4; native prompt/alert dialogs block the page until dismissed, so lessons will favor accessible in-page interaction. The cover is an image. The book's external resource appendix is not reused because its links may be stale.

**Coverage status:** `Covered` means represented by current bundled lesson content; `In progress` means current module enrichment is underway; `Planned` means a destination is mapped but its lesson content has not been authored; `Historical` means the book topic is obsolete and is discussed only as history or a modern replacement.

## Book chapter mapping

| Book chapter / appendix | App destination | Coverage and treatment |
| --- | --- | --- |
| 1 — HTML Primer | Level 1 Module 1; Level 4 Modules 1–4 | **Partial.** Module 1 explains the roles of HTML, CSS, JavaScript, and the browser host. Modern semantic HTML, CSS, DOM structure, forms, and accessibility are planned for Level 4. Old presentational tags and `<marquee>` are not taught as current practice. |
| 2 — JavaScript Primer | Level 1 Modules 1–5; Levels 2–3 | **Partial.** Module 1 covers runtime context, syntax, statements, expressions, and parse/runtime errors. Bindings, values, operators, functions, and control flow map to the remaining Level 1 modules. Execution contexts, scope, closures, and async behavior need substantial new material. Legacy script-tag guidance is modernized. |
| 3 — Alerts, Prompts, and User Feedback | Level 5 Module 1; Level 6 Module 4; Level 1 exercises | **Planned.** PDF page 52 (printed page 36) shows the `prompt` then `alert` interaction. Teach these as blocking legacy host APIs, not preferred app interaction; use accessible inline feedback and safe DOM updates for modern examples. |
| 4 — Image Effects | Level 4 Modules 2–3; Level 5 Modules 1–3; Level 9 Module 4 | **Planned.** Rebuild rollovers, previews, galleries, and image selection with semantic markup, CSS, DOM APIs, and events. Include safe text/URL handling and avoid unsolicited popups or rotating ads. |
| 5 — Background Effects | Level 4 Module 3 | **Planned.** Teach style changes through classes and CSS custom properties, with a small controlled live preview. Do not reproduce old `document.bgColor` patterns. |
| 6 — The Document Object Model | Level 4 Modules 1–4 | **Planned.** The old `window`/`document`/`history`/`navigator` object tour is modernized into document-to-tree structure, node kinds, selection, traversal, mutation, rendering, and safe updates. |
| 7 — Working with Date and Time | Level 6 Module 2; Level 1 Module 2 | **Planned.** Teach `Date`, timestamps, local time versus UTC, formatting with `Intl`, and timer limitations. Examples use deterministic inputs where possible. |
| 8 — Working with Cookies | Level 6 Module 1; Level 9 Module 4 | **Planned.** Explain cookie scope and security, including `Secure`, `HttpOnly`, and `SameSite`; compare cookies with local/session storage. Never imply JavaScript can read `HttpOnly` cookies or treat cookies as a general-purpose database. |
| 9 — Working with the Status Bar | Historical only | **Historical.** `window.status` and status-bar manipulation are obsolete and unreliable. No current feature is planned. |
| 10 — Creating Dynamic Menus | Level 4 Module 3; Level 5 Modules 1–3 | **Planned.** Rebuild menus with semantic controls, DOM state, keyboard access, event propagation, and ARIA where needed. |
| 11 — Working with Forms | Level 4 Module 4; Level 5 Module 1; Level 6 Module 4 | **Planned.** Modern form controls, values, validation, submit/reset events, constraint validation, accessible feedback, and safe handling of user input. |
| 12 — Strings in JavaScript | Level 1 Modules 2 and 5 | **Planned.** Expand the book's string construction and basic methods with immutable strings, modern methods, templates, Unicode caveats, and tested examples. |
| 13 — Math in JavaScript | Level 1 Modules 2–3 | **Planned.** Cover number operators and `Math` through useful examples; add floating-point limits, `NaN`, safe integer bounds, and `BigInt` distinctions absent from the book. |
| 14 — Adding Plug-ins | Level 8 Modules 1–5 | **Historical / modernized.** Browser plug-ins such as LiveAudio are retired. The modern destination is JavaScript libraries, packages, browser capabilities, offline bundling, licensing, and supply-chain awareness. |
| 15 — Objects in JavaScript | Level 1 Module 4; Level 2 Modules 3–5 | **Partial.** Level 1 introduces useful object values. Deeper properties, methods, constructors, `this`, prototypes, classes, getters/setters, references, copying, and memory are planned for Level 2. |
| 16 — Tips and Tricks | Level 5 Module 1; Level 6 Modules 2–4; Level 9 Modules 1 and 4 | **Modernized.** Browser detection is replaced by feature detection; password-handling snippets are excluded; directory inspection is excluded; iframe, mouse, print, and browser-info topics are taught only with current capability, privacy, and security context. |
| 17 — JavaScript Games | Level 1 Module 3; Level 5 Modules 1–3; later practical projects | **Planned.** Recast button, dice, and small-game ideas as offline projects using state, randomness, DOM updates, event listeners, and accessible controls. |
| 18 — ActiveX and JavaScript | Historical only | **Historical.** ActiveX is retired, Windows-specific, and unsafe as a current web capability. Explain only why it is absent from modern browser JavaScript. |
| 19 — Programming and JavaScript | Level 1 Modules 3–5; Level 9 Modules 1–3 | **Partial.** General problem-solving connects to existing Level 1 lessons. Debugging, assertions, testing, profiling, and refactoring need dedicated Level 9 lessons. |
| 20 — Antique Bookstore Project | Level 9 Module 5 and staged projects after Levels 4–6 | **Planned.** Reimagine the integrated site as an offline, accessible project built in small steps. Do not copy the book's site, text, imagery, or code. |
| Appendix A — Online Resources | Not carried forward | **Excluded.** The addresses are historical and may be unsafe or stale. |
| Appendix B — HTML Reference | Level 4 Modules 1 and 4 | **Planned.** Create a concise modern reference for semantic elements, forms, and attributes rather than reproduce the appendix. |
| Appendix C — JavaScript Reference | Levels 1, 2, 3, and 6 | **Planned.** Create a current, scoped reference only after the corresponding lessons exist; verify all syntax and APIs. |
| Appendix D — Common Errors | Level 1 Module 1; Level 9 Modules 1–2 | **Partial.** Module 1 explains parse-time syntax failures versus runtime failures. Broader error families, stack traces, debugging, and tests are planned. |

## Curriculum coverage plan

All Level 1 lesson IDs remain stable so existing progress is preserved. New levels use permanent lesson IDs and content versions. Modules are ordered prerequisites; each lesson will use original, checked examples and the existing seven-stage lesson format.

| Level / module | Planned lesson coverage | Book connection | Status |
| --- | --- | --- | --- |
| **1 Foundations / 1 Runtime, HTML/CSS/JS & Syntax** | What JavaScript is and where it runs; statements, expressions, syntax, and errors | Chapters 1–2, Appendix D | **Enriched; device follow-up pending** |
| **1 / 2 Variables, Primitives & References** | `var`, `let`, `const`; primitive and object values; strings, numbers, booleans, `null`, `undefined`, `BigInt`, symbols; reassignment versus mutation | Chapters 2, 12, 13, 15 | **Enriched and host-verified.** Two lessons, stable IDs, content version 2; Node examples and all 31 Flutter tests passed. Phone check deferred until the full curriculum is authored. |
| **1 / 3 Logic, Decisions & Functions** | Operators, coercion, comparisons, truthiness, conditions, loops, functions, parameters, return values, arrow functions | Chapters 2, 12, 13, 17, 19 | **Enriched and host-verified.** Three lessons, stable IDs, content version 2; all 19 Node examples and all 32 Flutter tests passed. Phone check deferred until the full curriculum is authored. |
| **1 / 4 Arrays & Objects** | Arrays, object literals, references, mutation, `map`, `filter`, `reduce`, `forEach`, `find`, `some`, `every` | Chapters 15, 17, 20 | **Enriched and host-verified.** One lesson, stable ID, content version 2; six Node snippets and two behavioral cases passed. All 33 Flutter tests passed. Phone check deferred until the full curriculum is authored. |
| **1 / 5 Data Patterns & Error Handling** | Destructuring, spread/rest, template literals, `try`/`catch`/`finally`, practical debugging | Chapters 2, 12, 13, 19, Appendix D | **Enriched and host-verified.** One lesson, stable ID, content version 2; five Node snippets and three behavioral cases passed. All 34 Flutter tests passed. Phone check deferred until the full curriculum is authored. |
| **2 Internal Mechanics / 1 Source Processing & Call Stack** | Parsing, script/module processing, global/function execution contexts, stack frames and return flow | Chapter 2, Appendix D | **Authored and host-verified.** One original lesson; five Node snippets and two behavioral cases passed. All 35 Flutter tests passed. Level 2 modules are now grouped and discoverable in the curriculum screen. Phone check deferred until all modules are authored. |
| **2 / 2 Bindings, Scope & Hoisting** | Lexical environments, global/function/block scope, scope chain, hoisting, `var` behavior, TDZ | Chapter 2 | **Authored and host-verified.** One original lesson; five Node snippets and one behavioral case passed. All 36 Flutter tests passed. Phone check deferred until all modules are authored. |
| **2 / 3 Functions, Callbacks & Closures** | Lexical scope, closure lifetime, first-class/higher-order functions, callbacks, pass-by-value and shared references | Chapters 2, 15 | **Authored and host-verified.** One original lesson; five Node snippets and two behavioral cases passed. All 37 Flutter tests passed. Phone check deferred until all modules are authored. |
| **2 / 4 `this` and Function Invocation** | Method calls, detached calls, `this`, `call`, `apply`, `bind`, constructor calls | Chapter 15 | **Authored and host-verified.** One original lesson; six Node snippets and one behavioral case passed. All 38 Flutter tests passed. Phone check deferred until all modules are authored. |
| **2 / 5 Prototypes, Classes & Memory** | Property lookup, prototype chain, inheritance, classes, getters/setters, shallow/deep copying, garbage collection and leaks | Chapter 15 | **Authored and host-verified.** One original lesson; five Node snippets and one behavioral case passed. All 39 Flutter tests passed. Phone check deferred until all modules are authored. |
| **3 Asynchronous JavaScript / 1 Event Loop & Scheduling** | Blocking versus non-blocking, stack, tasks, microtasks, rendering, `queueMicrotask`, prediction of execution order | Chapters 7, 17 | **Authored and verified in Firefox 162.** Six snippets (demo, two worked examples, prediction, DOM experiment, behavioral exercise) produced the documented output in a headless browser. The log order was also checked against the WHATWG/MDN model. All 40 Flutter tests passed. |
| **3 / 2 Timers & Callbacks** | `setTimeout`, `setInterval`, callback flow, timer delays and cleanup | Chapters 7, 17 | **Planned; modern timer semantics required** |
| **3 / 3 Promises** | States, chaining, errors, `all`, `race`, `allSettled`, `any` | No direct coverage | **Planned; current independent material** |
| **3 / 4 `async`/`await` and Data Loading** | Async functions, Fetch, JSON, loading/error states, local mock responses, network failure | No direct coverage; Chapter 7 provides timing context | **Planned; offline examples required** |
| **3 / 5 Races, Cancellation & Recovery** | Race conditions, stale results, `AbortController`, cancellation limits | No direct coverage | **Planned; current independent material** |
| **4 HTML, CSS & DOM / 1 From Markup to a DOM Tree** | Semantic HTML, CSS role, document/element/attribute/text nodes, parent/child relationships | Chapters 1, 6, Appendix B | **Planned** |
| **4 / 2 Finding and Traversing Nodes** | `document`, `window`, selectors, collections, traversal, live versus static results | Chapter 6 | **Planned; current DOM APIs required** |
| **4 / 3 Creating and Updating the Page** | Create/append/remove/replace, attributes, `dataset`, `textContent`, `innerText`, `innerHTML`, `classList`, styles | Chapters 4–6, 10 | **Planned; safe DOM patterns required** |
| **4 / 4 Forms, Rendering & Safe Updates** | Form values, validation, CSS classes, reflow/repaint basics, efficient updates, input safety | Chapters 5, 11, Appendix B | **Planned; modern accessibility/security required** |
| **5 DOM Events / 1 Event Basics** | Listener lifecycle, event object, mouse, keyboard, input, change, submit, reset | Chapters 3, 10, 11, 17 | **Planned; use `addEventListener`** |
| **5 / 2 Event Flow** | Target/currentTarget, capture/target/bubble, cancellation, propagation controls | Chapters 10–11 | **Planned; propagation model absent from book** |
| **5 / 3 Delegation & Custom Events** | Delegation, dynamic children, `CustomEvent`, dispatch, accessible interaction | Chapters 10, 17 | **Planned; current DOM event model required** |
| **6 Browser APIs / 1 Browser Storage & Cookies** | local/session storage, cookie scope/security, persistence trade-offs | Chapter 8 | **Planned; security model substantially modernized** |
| **6 / 2 Time, URLs & Navigation** | `Date`, `Intl`, `URL`, `URLSearchParams`, history, location | Chapters 6–7 | **Planned** |
| **6 / 3 Observers & Timers** | timers, `MutationObserver`, `IntersectionObserver`, `ResizeObserver` | Chapters 4–7 | **Planned; modern APIs absent from the book** |
| **6 / 4 Permissions & Browser Capabilities** | Geolocation, Clipboard, form validation, browser events, Web Workers; permission, network, and WebView labels; legacy modal `alert`/`prompt` context | Chapters 3, 6, 11, 14, 16 | **Planned; modern capability/security model required.** Chapter 3 figures at PDF page 52 show a blocking prompt/alert exchange; explain it historically and favor accessible in-page UI. |
| **7 Modules / 1 ES Modules** | module purpose/scope, named/default exports, imports, relative paths and errors | Chapter 2 external scripts | **Planned; ESM is absent from the book** |
| **7 / 2 Module Loading & Graphs** | caching, dynamic imports, cycles, import maps, offline loading | No direct coverage | **Planned; current independent material** |
| **7 / 3 Node.js and CommonJS** | `require`, `module.exports`, Node built-ins, browser versus Node capabilities | Chapters 2, 6 | **Planned; Node is absent from the book** |
| **7 / 4 Build Tools** | bundling purpose and a small comparison of Vite, Webpack, Rollup | No direct coverage | **Planned; current independent material** |
| **8 Libraries & Frameworks / 1 Choosing Tools** | libraries versus frameworks, reactive tools, when vanilla JavaScript is enough | Chapters 14–15 | **Planned; plugin model retired** |
| **8 / 2 Utility & Date Libraries** | pinned offline Lodash and Day.js examples, licenses and loading | Chapters 12–14 | **Planned; verify bundle and license before teaching** |
| **8 / 3 Data Visualization** | Chart.js and D3/SVG concepts, DOM interaction, offline assets | Chapters 4–5, 13–14 | **Planned; modern libraries absent from book** |
| **8 / 4 Small Reactive Interfaces** | Alpine.js; Petite-Vue as reference only unless maintenance is verified | Chapters 10, 14–15 | **Planned; verify current support before claims** |
| **8 / 5 Ecosystem Map** | UI, state, data fetching, testing, bundlers, runtimes, server frameworks, licenses and supply-chain basics | Chapters 14–16 | **Planned; contemporary ecosystem source required** |
| **9 Advanced JavaScript / 1 Debugging & Errors** | DevTools concepts, stack traces, error families, debugging strategy | Chapters 2, 16, 19, Appendix D | **Planned; browser tooling modernized** |
| **9 / 2 Tests & Assertions** | deterministic tests, assertions, behavioral checks, edge cases | Chapters 19–20 | **Planned; dedicated material absent from the book** |
| **9 / 3 Performance & Memory** | profiling, long tasks, leaks, debounce/throttle, efficient rendering | Chapters 4, 7, 16–17 | **Planned; modern performance sources required** |
| **9 / 4 Web Security** | XSS, safe DOM updates, URL/input handling, `eval` risks, cookie/storage threat models | Chapters 8, 16, 18, Appendix D | **Planned; book's security context is outdated** |
| **9 / 5 Design, Refactoring & Project** | readable code, separation, refactoring, small project tests, bookstore idea reimagined | Chapters 16–20 | **Planned; original project and prose only** |

## Supplemental knowledge and verification references

These current references fill material missing from the 2002 book. Lesson wording and examples remain original and are checked locally; the references are for correctness, not copied lesson text.

- [MDN JavaScript execution model](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Execution_model) — engine/host split, execution contexts, stack, jobs, and closures.
- [MDN closures guide](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Guide/Closures) — lexical environments and closure behavior.
- [MDN inheritance and the prototype chain](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Guide/Inheritance_and_the_prototype_chain) and [using classes](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Guide/Using_classes) — modern prototype and class semantics.
- [MDN microtask guide](https://developer.mozilla.org/en-US/docs/Web/API/HTML_DOM_API/Microtask_guide) and [in-depth runtime guide](https://developer.mozilla.org/en-US/docs/Web/API/HTML_DOM_API/Microtask_guide/In_depth) — task/microtask ordering and rendering checkpoints.
- [WHATWG HTML event-loop model](https://html.spec.whatwg.org/multipage/webappapis.html#event-loops) — task selection, microtask checkpoints, and browser rendering opportunities.
- [MDN `Window.prompt`](https://developer.mozilla.org/en-US/docs/Web/API/Window/prompt) and [`Window.alert`](https://developer.mozilla.org/en-US/docs/Web/API/Window/alert) — blocking legacy dialog behavior represented by the figure on PDF page 52.
- [MDN DOM events](https://developer.mozilla.org/en-US/docs/Web/API/Document_Object_Model/Events) and [`addEventListener`](https://developer.mozilla.org/en-US/docs/Web/API/EventTarget/addEventListener) — listener lifecycle, event phases, and propagation.

Additional module-specific references will be recorded as the corresponding modules are authored. Any time-sensitive package or API status will be checked again when that lesson is built.
