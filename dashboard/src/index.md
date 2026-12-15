---
toc: false
---

# OpenStax Textbook Analytics

How the three volumes of OpenStax *University Physics* build on each other: which sections
depend on concepts defined earlier, where terms appear before the book defines them, and
how practice is spread across chapters. Built with **dbt v2 + DuckDB** from the books'
CNXML source; every number below comes from the project's
[Semantic Layer](./about#metrics) metrics.

```js
import {slugToVolume} from "./components/load.js";
const volumes = (await FileAttachment("data/volume_metrics.csv").csv({typed: true}))
  .map((d) => ({...d, volume: slugToVolume(d.section__book_slug)}));
const chapters = (await FileAttachment("data/chapter_metrics.csv").csv({typed: true}))
  .map((d) => ({...d, volume: slugToVolume(d.section__book_slug), chapter: d.section__chapter_number}));
const fmt = d3.format(",");
const pct = d3.format(".0%");
```

<div class="grid grid-cols-3">
${volumes.map((v) => html`<div class="card">
  <h2>Volume ${v.volume}</h2>
  <span class="big">${fmt(v.sections)}</span> sections · ${fmt(Math.round(v.reading_minutes / 60))} h reading
  <p>${fmt(v.end_of_chapter_exercises)} end-of-chapter exercises (${pct(v.answer_coverage)} answered in the book)<br>
  ${fmt(v.concepts_defined)} concepts defined · <b>${pct(v.cross_book_prerequisite_share)}</b> of prerequisite uses come from earlier volumes</p>
</div>`)}
</div>

<div class="card">

## Reading time per chapter

```js
Plot.plot({
  height: 260,
  marginLeft: 50,
  x: {label: "Chapter", tickFormat: "d"},
  y: {label: "Minutes", grid: true},
  fx: {label: null, tickFormat: (v) => `Volume ${v}`},
  marks: [
    Plot.barY(chapters, {fx: "volume", x: "chapter", y: "reading_minutes", fill: "var(--theme-foreground-focus)", tip: true}),
    Plot.ruleY([0])
  ]
})
```

</div>

<div class="card">

## Prerequisite concepts per chapter, by where they were defined

Concept uses in each chapter that rely on a definition from an earlier section: in the
same volume, or in an earlier volume.

```js
const stacked = chapters.flatMap((d) => [
  {volume: d.volume, chapter: d.chapter, source: "Same volume", value: d.prerequisite_concepts - d.prerequisite_concepts_other_books},
  {volume: d.volume, chapter: d.chapter, source: "Earlier volume", value: d.prerequisite_concepts_other_books}
]);
display(Plot.plot({
  height: 280,
  marginLeft: 50,
  color: {legend: true, domain: ["Same volume", "Earlier volume"]},
  x: {label: "Chapter", tickFormat: "d"},
  y: {label: "Prerequisite concept uses", grid: true},
  fx: {label: null, tickFormat: (v) => `Volume ${v}`},
  marks: [
    Plot.barY(stacked, {fx: "volume", x: "chapter", y: "value", fill: "source", tip: true}),
    Plot.ruleY([0])
  ]
}));
```

</div>

Pages: [Prerequisites](./prerequisites) · [Concepts](./concepts) ·
[Exercises](./exercises) · [Method & metrics](./about) ·
[dbt docs](./docs/) · [Source on GitHub](https://github.com/alexkelley/openstax-analytics)
