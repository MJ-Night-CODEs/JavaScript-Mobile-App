import '../../learning/domain/curriculum_models.dart';
import '../domain/guided_project.dart';

const _data =
    r'''// The Little Bookshop. Prices are in cents, so sums never pick up
// rounding errors such as 0.1 + 0.2.
const books = [
  { id: 'b1', title: 'The Clockwork Garden', author: 'Mira Okafor', price: 1250 },
  { id: 'b2', title: 'Salt and Lanterns', author: 'Tomás Ibarra', price: 899 },
  { id: 'b3', title: 'A Map of Small Rivers', author: 'Ines Halvorsen', price: 1500 },
  { id: 'b4', title: 'Night Trains to Nowhere', author: 'Kofi Mensah', price: 1099 },
  { id: 'b5', title: 'The Patient Lighthouse', author: 'Ada Whitlow', price: 750 },
  { id: 'b6', title: 'Fish & Chips <and> Other Poems', author: 'Rosa Delacroix', price: 600 },
];
const $ = (selector) => document.querySelector(selector);
const money = (cents) => `$${(cents / 100).toFixed(2)}`;''';

const _catalogue = r'''

function bookItem(book) {
  const item = document.createElement('li');
  const title = document.createElement('strong');
  title.textContent = book.title; // text stays text, even "<and>"
  const details = document.createElement('span');
  details.textContent = ` by ${book.author} · ${money(book.price)} `;
  const add = document.createElement('button');
  add.type = 'button';
  add.textContent = 'Add';
  add.dataset.id = book.id;
  add.setAttribute('aria-label', `Add ${book.title} to the basket`);
  item.append(title, details, add);
  return item;
}

function renderBooks(list) {
  $('#books').replaceChildren(...list.map(bookItem));
  $('#count').textContent = `${list.length} ${list.length === 1 ? 'book' : 'books'}`;
}''';

const _search = r'''

function matches(book, query) {
  const text = `${book.title} ${book.author}`.toLowerCase();
  return text.includes(query.trim().toLowerCase());
}

$('#search').addEventListener('input', (event) => {
  renderBooks(books.filter((book) => matches(book, event.target.value)));
});''';

const _basketDefs = r'''

const basket = new Map(); // book id → how many
const bookById = new Map(books.map((book) => [book.id, book]));''';

const _renderBasketStart = r'''

function renderBasket() {
  const items = [...basket].map(([id, count]) => {
    const book = bookById.get(id);
    const item = document.createElement('li');
    item.textContent = `${book.title} × ${count} — ${money(book.price * count)}`;
    return item;
  });
  $('#basket').replaceChildren(...items);
  let total = 0;
  for (const [id, count] of basket) total += bookById.get(id).price * count;
  $('#total').textContent = `Total: ${money(total)}`;''';

const _renderBasket = '$_renderBasketStart\n}';
const _renderBasketSaving = '$_renderBasketStart\n  saveBasket();\n}';

const _basketListeners = r'''

// One listener on the list handles every Add button, even after a search
// redraws the list.
$('#books').addEventListener('click', (event) => {
  const button = event.target.closest('button[data-id]');
  if (!button) return;
  const id = button.dataset.id;
  basket.set(id, (basket.get(id) ?? 0) + 1);
  renderBasket();
});

$('#clear').addEventListener('click', () => {
  basket.clear();
  renderBasket();
});''';

const _storage = r'''

const BASKET_KEY = 'bookshop.basket.v1';

function saveBasket() {
  localStorage.setItem(BASKET_KEY, JSON.stringify(Object.fromEntries(basket)));
}

function loadBasket() {
  try {
    const saved = JSON.parse(localStorage.getItem(BASKET_KEY)) ?? {};
    for (const [id, count] of Object.entries(saved)) {
      // Only books we sell, in sensible amounts: saved data can be edited.
      if (bookById.has(id) && Number.isInteger(count) && count > 0) basket.set(id, count);
    }
  } catch {
    // Damaged data: start with an empty basket.
  }
}''';

const _reviews = r'''

$('#reviewForm').addEventListener('submit', (event) => {
  event.preventDefault(); // stay on the page
  const field = $('#reviewText');
  const text = field.value.trim();
  if (!text) return;
  const item = document.createElement('li');
  item.textContent = text; // a review is text, even if it looks like HTML
  $('#reviews').append(item);
  field.value = '';
});''';

const _start = '$_data$_catalogue$_search';
const _step1 = '$_data$_catalogue\n\nrenderBooks(books);';
const _step2 = '$_start\n\nrenderBooks(books);';
const _step3 =
    '$_start$_basketDefs$_renderBasket$_basketListeners\n\nrenderBooks(books);\nrenderBasket();';
const _step4 =
    '$_start$_basketDefs$_renderBasketSaving$_basketListeners$_storage\n\nrenderBooks(books);\nloadBasket();\nrenderBasket();';
const _step5 =
    '$_start$_basketDefs$_renderBasketSaving$_basketListeners$_storage$_reviews\n\nrenderBooks(books);\nloadBasket();\nrenderBasket();';

final littleBookshop = GuidedProject(
  id: 'little_bookshop',
  title: 'The Little Bookshop',
  summary: 'An offline shop front: a catalogue drawn safely from data, search, a basket that adds up and is remembered, and reviews that can never inject code.',
  afterLevel: CurriculumLevel.level9Advanced,
  concepts: const [
    'Safe rendering',
    'Filtering arrays',
    'Event delegation',
    'Map',
    'localStorage',
    'Safe user input',
  ],
  html: r'''<main>
  <h1>The Little Bookshop</h1>
  <label for="search">Search by title or author</label>
  <input id="search" type="search" autocomplete="off">
  <p id="count" aria-live="polite"></p>
  <ul id="books" class="books"></ul>
  <h2>Basket</h2>
  <ul id="basket"></ul>
  <p id="total">Total: $0.00</p>
  <button id="clear" type="button">Empty basket</button>
  <h2>Reviews</h2>
  <form id="reviewForm">
    <label for="reviewText">Your review</label>
    <textarea id="reviewText" rows="2"></textarea>
    <button type="submit">Post review</button>
  </form>
  <ul id="reviews"></ul>
</main>''',
  css: r'''body { font: 16px system-ui, sans-serif; margin: 16px; color: #1f2937; }
input, textarea { display: block; width: 100%; box-sizing: border-box; font: inherit; padding: 8px; margin: 4px 0 8px; }
.books { list-style: none; padding: 0; }
.books li { padding: 8px 0; border-bottom: 1px solid #e5e7eb; }
#total { font-weight: 600; }
button { min-height: 44px; padding: 0 16px; font: inherit; border-radius: 8px; margin: 4px 0; }''',
  starterJs:
      '$_data\n\n// Step 1: show every book in #books, safely, with an Add button.',
  steps: const [
    ProjectStep(
      title: 'Show the catalogue safely',
      goal: 'Every book appears in the list with its author, price and an Add button, and odd titles show exactly as written.',
      instructions: [
        'Write bookItem(book) that builds an <li> with createElement: the title, “by” the author and the price from money(book.price), and an Add button.',
        'Give each Add button data-id set to the book’s id (button.dataset.id = book.id); the basket will need it.',
        'Write renderBooks(list) that replaces the contents of #books with an item per book and shows “6 books” in #count.',
        'Use textContent for every piece of text. One title contains <and>: it must show as those characters, not become a tag.',
      ],
      hints: [
        'list.replaceChildren(...items) swaps everything in one go.',
        'innerHTML would turn <and> into an element. textContent never does.',
      ],
      js: _step1,
      checks: [
        BehavioralTestCase(
          description: 'all six books are listed with a count',
          assertionScript: r"return document.querySelectorAll('#books li').length === 6 && document.querySelector('#count').textContent === '6 books';",
        ),
        BehavioralTestCase(
          description: 'each book has an Add button carrying its id',
          assertionScript: r'''return document.querySelectorAll('#books button[data-id]').length === 6 && document.querySelector('#books button[data-id="b1"]') !== null;''',
        ),
        BehavioralTestCase(
          description: 'prices show, and markup in a title stays text',
          assertionScript: r"const items = [...document.querySelectorAll('#books li')]; return items[0].textContent.includes('$12.50') && items.some((li) => li.textContent.includes('Fish & Chips <and> Other Poems')) && document.querySelector('#books and') === null;",
        ),
      ],
    ),
    ProjectStep(
      title: 'Search',
      goal: 'Typing in the search box narrows the list to books whose title or author matches, ignoring capital letters.',
      instructions: [
        'Listen for the input event on #search, which fires on every change.',
        'Keep the books whose title or author contains the search text, comparing in lower case, and trim spaces.',
        'Draw the matching books with renderBooks, so the count updates too (“1 book”, “0 books”).',
        'The list is short, so filtering on every key is fine. With a server, you would debounce, as in Level 9.',
      ],
      hints: [
        'books.filter((book) => …) returns a new array of the matches.',
        '"Rivers".toLowerCase().includes("river") is true.',
      ],
      js: _step2,
      checks: [
        BehavioralTestCase(
          description: 'finds books by title, ignoring case',
          assertionScript: r"const s = document.querySelector('#search'); s.value = 'RIVER'; s.dispatchEvent(new Event('input', { bubbles: true })); const items = document.querySelectorAll('#books li'); return items.length === 1 && items[0].textContent.includes('A Map of Small Rivers') && document.querySelector('#count').textContent === '1 book';",
        ),
        BehavioralTestCase(
          description: 'finds books by author',
          assertionScript: r"const s = document.querySelector('#search'); s.value = 'okafor'; s.dispatchEvent(new Event('input', { bubbles: true })); const items = document.querySelectorAll('#books li'); return items.length === 1 && items[0].textContent.includes('The Clockwork Garden');",
        ),
        BehavioralTestCase(
          description: 'an empty search shows every book again',
          assertionScript: r"const s = document.querySelector('#search'); s.value = ''; s.dispatchEvent(new Event('input', { bubbles: true })); return document.querySelectorAll('#books li').length === 6 && document.querySelector('#count').textContent === '6 books';",
        ),
      ],
    ),
    ProjectStep(
      title: 'A basket that adds up',
      goal: 'Add puts books in the basket with a running total, it keeps working after a search, and Empty basket clears it.',
      instructions: [
        'Keep the basket in a Map from book id to how many: basket.set(id, (basket.get(id) ?? 0) + 1).',
        'Use one click listener on #books (event delegation): find the button with event.target.closest("button[data-id]") and read its data-id.',
        'Write renderBasket(): an <li> per book such as “Salt and Lanterns × 2 — \$17.98”, and “Total: \$17.98” in #total.',
        'Empty basket (#clear) clears the Map and renders again.',
      ],
      hints: [
        'A listener on the list still works after renderBooks replaces the buttons, because the list itself stays.',
        'Add the prices in cents and format once at the end with money(total).',
      ],
      js: _step3,
      checks: [
        BehavioralTestCase(
          description: 'Add puts books in the basket with a total',
          assertionScript: r"const add = (id) => document.querySelector(`#books button[data-id='${id}']`).click(); add('b1'); add('b1'); add('b2'); return document.querySelector('#total').textContent === 'Total: $33.99' && document.querySelectorAll('#basket li').length === 2;",
        ),
        BehavioralTestCase(
          description: 'Empty basket clears it',
          assertionScript: r"document.querySelector('#clear').click(); return document.querySelector('#total').textContent === 'Total: $0.00' && document.querySelectorAll('#basket li').length === 0;",
        ),
        BehavioralTestCase(
          description: 'Add still works after a search redraws the list',
          assertionScript: r"const s = document.querySelector('#search'); s.value = 'salt'; s.dispatchEvent(new Event('input', { bubbles: true })); document.querySelector(`#books button[data-id='b2']`).click(); const ok = document.querySelector('#total').textContent === 'Total: $8.99'; s.value = ''; s.dispatchEvent(new Event('input', { bubbles: true })); return ok;",
        ),
      ],
    ),
    ProjectStep(
      title: 'Remember the basket',
      goal: 'The basket is saved after every change and comes back when the shop opens again, ignoring anything that does not make sense.',
      instructions: [
        'Save the basket in localStorage under bookshop.basket.v1 as JSON: an object from book id to count, such as {"b3": 2}.',
        'Save at the end of renderBasket(), so every change is saved.',
        'When the page starts, read it back before the first renderBasket().',
        'Skip ids that are not in the catalogue and counts that are not whole numbers above 0, and survive damaged JSON with try … catch.',
      ],
      hints: [
        'Object.fromEntries(basket) turns the Map into a plain object; Object.entries(saved) turns it back into pairs.',
        'Number.isInteger(count) && count > 0 checks the amount.',
      ],
      setup: r"localStorage.setItem('bookshop.basket.v1', JSON.stringify({ b3: 2, nope: 1 }));",
      js: _step4,
      checks: [
        BehavioralTestCase(
          description: 'restores the saved basket and skips unknown books',
          assertionScript: r"return document.querySelector('#total').textContent === 'Total: $30.00' && document.querySelectorAll('#basket li').length === 1;",
        ),
        BehavioralTestCase(
          description: 'saves every change',
          assertionScript: r"document.querySelector(`#books button[data-id='b5']`).click(); const saved = JSON.parse(localStorage.getItem('bookshop.basket.v1')); return saved.b3 === 2 && saved.b5 === 1 && !('nope' in saved);",
        ),
      ],
    ),
    ProjectStep(
      title: 'Reviews that stay text',
      goal: 'Posting a review adds it to the list as plain text and clears the box; empty reviews are ignored.',
      instructions: [
        'Listen for submit on #reviewForm and call event.preventDefault(), so the page does not reload.',
        'Trim the text from #reviewText and do nothing if it is empty.',
        'Add an <li> to #reviews with the text set through textContent, then clear the box.',
        'Try posting <b>wow</b>: it should show the tags as characters. That is what keeps other people’s code out of your page.',
      ],
      hints: [
        'form submit fires for the button and for Enter in a field.',
        'Never use innerHTML for text someone typed.',
      ],
      js: _step5,
      checks: [
        BehavioralTestCase(
          description: 'posts a review, stays on the page and clears the box',
          assertionScript: r"const post = () => { let prevented = false; const guard = (e) => { prevented = e.defaultPrevented; e.preventDefault(); }; window.addEventListener('submit', guard); document.querySelector('#reviewForm').dispatchEvent(new Event('submit', { bubbles: true, cancelable: true })); window.removeEventListener('submit', guard); return prevented; }; const field = document.querySelector('#reviewText'); field.value = '  Lovely shop!  '; const prevented = post(); const items = document.querySelectorAll('#reviews li'); return items.length === 1 && items[0].textContent === 'Lovely shop!' && field.value === '' && prevented;",
        ),
        BehavioralTestCase(
          description: 'markup in a review stays text',
          assertionScript: r'''const post = () => { let prevented = false; const guard = (e) => { prevented = e.defaultPrevented; e.preventDefault(); }; window.addEventListener('submit', guard); document.querySelector('#reviewForm').dispatchEvent(new Event('submit', { bubbles: true, cancelable: true })); window.removeEventListener('submit', guard); return prevented; }; document.querySelector('#reviewText').value = '<img src="x" onerror="window.hacked = true">Great'; post(); const items = document.querySelectorAll('#reviews li'); return items.length === 2 && items[1].textContent.includes('<img') && document.querySelector('#reviews img') === null && window.hacked !== true;''',
        ),
        BehavioralTestCase(
          description: 'an empty review is ignored',
          assertionScript: r"const post = () => { let prevented = false; const guard = (e) => { prevented = e.defaultPrevented; e.preventDefault(); }; window.addEventListener('submit', guard); document.querySelector('#reviewForm').dispatchEvent(new Event('submit', { bubbles: true, cancelable: true })); window.removeEventListener('submit', guard); return prevented; }; document.querySelector('#reviewText').value = '   '; post(); return document.querySelectorAll('#reviews li').length === 2;",
        ),
      ],
    ),
  ],
);
