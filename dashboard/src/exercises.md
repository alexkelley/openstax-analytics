# Exercises

End-of-chapter exercises are numbered chapter-wide in the printed book (conceptual
questions, then problems, additional problems, challenge problems). The source stores
them unnumbered; `int_exercises_numbered` derives the numbers, and a test reconciles
every chapter's totals with the printed books.

```js
import {slugToVolume} from "./components/load.js";
const chapters = (await FileAttachment("data/chapter_metrics.csv").csv({typed: true}))
  .map((d) => ({...d, volume: slugToVolume(d.section__book_slug), chapter: d.section__chapter_number}));
```

<div class="card">

## Exercises per chapter, and how many the book answers

```js
display(Plot.plot({
  height: 300,
  marginLeft: 50,
  x: {label: "Chapter", tickFormat: "d"},
  y: {label: "End-of-chapter exercises", grid: true},
  fx: {label: null, tickFormat: (v) => `Volume ${v}`},
  color: {legend: true, domain: ["Answered in the book", "Not answered"]},
  marks: [
    Plot.barY(chapters.flatMap((d) => [
      {volume: d.volume, chapter: d.chapter, kind: "Answered in the book", n: d.answered_exercises},
      {volume: d.volume, chapter: d.chapter, kind: "Not answered", n: d.end_of_chapter_exercises - d.answered_exercises}
    ]), {fx: "volume", x: "chapter", y: "n", fill: "kind", tip: true}),
    Plot.ruleY([0])
  ]
}));
```

</div>

<div class="card">

## Practice density: exercises per section

```js
display(Plot.plot({
  height: 260,
  marginLeft: 50,
  x: {label: "Chapter", tickFormat: "d"},
  y: {label: "Exercises per section", grid: true},
  fx: {label: null, tickFormat: (v) => `Volume ${v}`},
  marks: [
    Plot.dot(chapters, {fx: "volume", x: "chapter", y: "exercises_per_section", r: 4, fill: "var(--theme-foreground-focus)", tip: true}),
    Plot.ruleY([0])
  ]
}));
```

</div>
