# Exercises

End-of-chapter exercises are numbered chapter-wide in the printed book (conceptual
questions, then problems, additional problems, challenge problems). The source stores
them unnumbered; `int_exercises_numbered` derives the numbers, and a test reconciles
every chapter's totals with the printed books. Chapters are numbered 1–44 across the
course.

```js
import {chapterIndex, chapterName} from "./components/load.js";
const sections = await FileAttachment("data/sections.csv").csv({typed: true});
const index = chapterIndex(sections);
const chapters = (await FileAttachment("data/chapter_metrics.csv").csv({typed: true}))
  .map((d) => ({...d, chapter: d.section__course_chapter_number, name: chapterName(index, d.section__course_chapter_number)}));
```

<div class="card">

## Exercises per chapter, and how many the book answers

```js
display(Plot.plot({
  width,
  height: 300,
  marginLeft: 50,
  x: {label: "Chapter", tickFormat: "d", interval: 1},
  y: {label: "End-of-chapter exercises", grid: true},
  color: {legend: true, domain: ["Answered in the book", "Not answered"]},
  marks: [
    Plot.barY(chapters.flatMap((d) => [
      {chapter: d.chapter, name: d.name, kind: "Answered in the book", n: d.answered_exercises},
      {chapter: d.chapter, name: d.name, kind: "Not answered", n: d.end_of_chapter_exercises - d.answered_exercises}
    ]), {x: "chapter", y: "n", fill: "kind", tip: {format: {x: false}}, channels: {Chapter: "name"}}),
    Plot.ruleY([0])
  ]
}));
```

</div>

<div class="card">

## Practice density: exercises per section

```js
display(Plot.plot({
  width,
  height: 260,
  marginLeft: 50,
  x: {label: "Chapter", tickFormat: "d"},
  y: {label: "Exercises per section", grid: true, zero: true},
  marks: [
    Plot.lineY(chapters, {x: "chapter", y: "exercises_per_section", stroke: "var(--theme-foreground-faint)"}),
    Plot.dot(chapters, {x: "chapter", y: "exercises_per_section", r: 4, fill: "var(--theme-foreground-focus)",
      tip: {format: {x: false}}, channels: {Chapter: "name"}})
  ]
}));
```

</div>
