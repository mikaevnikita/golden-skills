# Lesson format

One self-contained HTML file per lesson in `.scratch/tour/lessons/`, `NNNN-<slug>.html` (review lessons `NNNN-review-<slug>.html`), numbered after the highest existing one. It links `../assets/tour.css` and `../assets/quiz.js`; no CDN, no external fonts or scripts, so it opens offline from disk. Clean typography, printable: the owner may come back to it.

## Shape

5-10 minutes, one **tangible win**: after it the owner can do one thing in this repo they could not before ("trace a request from route to DB in billing").

1. **Title and win**: the win in one sentence, and the mission item it serves.
2. **Knowledge**: only what the win needs. Short prose, a small Mermaid-free diagram if needed (inline SVG or an ASCII block), code excerpts with `file:line@sha`. Terms as in `GLOSSARY.md`.
3. **Quiz**: 3-5 questions with instant feedback through the quiz component.
4. **Exercise on the repo**: one task the owner does in their terminal or editor and answers in chat: find, run, explain, predict. Nothing that edits code.
5. **Read next**: one primary source in this repo (a file, ADR or test) worth reading whole, and the person to ask (Wisdom).
6. **Links**: previous and next lesson, the map and any reference page used.
7. **Ask**: a line reminding the owner to ask the agent anything unclear in the session.

`tour.css` styles these hooks: `p.win` under the title, `.ref` for `file:line@sha`, `section.quiz`, `div.exercise`, `nav.lesson-links`, `p.ask`. New reusable pieces go into `assets/` as components, not into the lesson.

## Quiz markup

```html
<section class="quiz">
  <div class="q" data-why="createInvoice takes the lock before reading the last number (src/billing/invoice.ts:52@a1b2c3d).">
    <p>Why can two invoices never get the same number?</p>
    <button data-correct>An advisory lock wraps the number read</button>
    <button>A unique index rejects the second insert</button>
    <button>The worker processes invoices one by one</button>
  </div>
</section>
<script src="../assets/quiz.js"></script>
```

- The component shuffles options at render and shows the right answer and `data-why` on the first click. Write the correct option anywhere; position carries no signal.
- **Equal options**: the same number of words, and characters as close as you can; the same grammatical form; no option alone carrying a qualifier, a `file:line` or the only reason. Count them before saving.
- Distractors are real misconceptions about this code (a plausible module, a pattern the repo does not use), not jokes.
- `data-why` cites `file:line@sha` for the right answer.

## Review lesson

No new material. 5-8 questions and one exercise drawn from the lessons since the last review, interleaved (topics mixed, not in lesson order), favouring what the learning records show as missed or shaky. Name the file `NNNN-review-<slug>.html`.

## Before saving

- [ ] Every code claim has a `file:line@sha` opened this session.
- [ ] Options counted equal; `data-correct` on exactly one per question.
- [ ] Links resolve (relative paths), `tour.css` and `quiz.js` linked, nothing loaded from the network.
