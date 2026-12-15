# Prerequisites

A section **depends on** an earlier section when it uses concepts first defined there.
Edge weight is the number of shared concepts. The three volumes are read as one course,
chapters 1–44; sections are labelled by course chapter (37.4 = Vol 3 §6.4), with the
printed reference in tooltips. Data: `mart_section_prerequisites`.

```js
import {chapterIndex, chapterName, courseSection, printedSection, shorten} from "./components/load.js";
const edges = await FileAttachment("data/prerequisites.csv").csv({typed: true});
const sections = await FileAttachment("data/sections.csv").csv({typed: true});
const index = chapterIndex(sections);
const crossChapter = edges.filter((d) => d.is_cross_chapter);
```

<div class="card">

## Which chapters lean on earlier chapters

Each cell counts the concepts a chapter (column) uses that were first defined in an
earlier chapter (row). Darker = more shared concepts. Links between sections of the same
chapter are left out, so everything sits above the diagonal. Tick rows in
**Strongest links between chapters** below to outline their chapter pairs here.

```js
const chapterLinks = d3.flatRollup(crossChapter, (v) => d3.sum(v, (d) => d.shared_concepts),
  (d) => d.from_course_chapter, (d) => d.to_course_chapter)
  .map(([from, to, value]) => ({from, to, value}));
const domain = d3.range(1, index.size + 1);
// Chapter pairs of the rows ticked in the table below (one outline per pair).
const pickedPairs = d3.groups(picked, (d) => `${d.fromCh}>${d.toCh}`)
  .map(([, rows]) => ({from: rows[0].fromCh, to: rows[0].toCh}));
display(Plot.plot({
  width: Math.max(640, width),
  height: Math.max(640, width) - 40,
  marginLeft: 40,
  marginBottom: 45,
  padding: 0.05,
  x: {domain, label: "Dependent chapter", tickRotate: -90},
  y: {domain, label: "Defining chapter"},
  color: {type: "sqrt", scheme: "blues", legend: true, label: "Shared concepts"},
  marks: [
    Plot.frame({stroke: "var(--theme-foreground-faintest)"}),
    Plot.cell(chapterLinks, {
      x: "to", y: "from", fill: "value",
      tip: {format: {x: false, y: false}},
      channels: {Defines: (d) => chapterName(index, d.from), Uses: (d) => chapterName(index, d.to)}
    }),
    Plot.cell(pickedPairs, {x: "to", y: "from", fill: "none", stroke: "var(--theme-foreground)", strokeWidth: 2.5, inset: -1.5}),
    Plot.ruleX(pickedPairs, {x: "to", stroke: "var(--theme-foreground-focus)", strokeOpacity: 0.35}),
    Plot.ruleY(pickedPairs, {y: "from", stroke: "var(--theme-foreground-focus)", strokeOpacity: 0.35})
  ]
}));
```

</div>

<div class="card">

## Strongest links between chapters

Section pairs in different chapters, by number of shared concepts. Tick a row to outline
its chapter pair on the heatmap above.

```js
const strongest = crossChapter.slice(0, 40).map((d) => ({
  fromCh: d.from_course_chapter, toCh: d.to_course_chapter,
  from: courseSection(d.from_course_chapter, d.from_section), from_title: d.from_title,
  to: courseSection(d.to_course_chapter, d.to_section), to_title: d.to_title,
  gap: d.to_course_chapter - d.from_course_chapter,
  shared_concepts: d.shared_concepts, concepts: d.concepts,
  printed: `${printedSection(d.from_volume, d.from_chapter, d.from_section)} → ${printedSection(d.to_volume, d.to_chapter, d.to_section)}`
}));
const picked = view(Inputs.table(strongest, {
  columns: ["from", "from_title", "to", "to_title", "gap", "shared_concepts", "concepts", "printed"],
  header: {from: "From §", from_title: "Defines", to: "To §", to_title: "Uses", gap: "Chapters apart", shared_concepts: "Shared", concepts: "Concepts", printed: "In the books"},
  width: {from: 60, from_title: 200, to: 60, to_title: 200, gap: 80, shared_concepts: 60, concepts: 320, printed: 200},
  layout: "auto",
  rows: 15
}));
```

</div>

<div class="card">

## Most dependent sections

```js
const top = d3.sort(sections, (d) => -d.prerequisite_concepts).slice(0, 20)
  .map((d) => ({...d,
    label: `§${courseSection(d.course_chapter, d.section_number)} ${shorten(d.section_title)}`,
    printed: printedSection(d.volume, d.chapter_number, d.section_number)}));
display(Plot.plot({
  height: 520,
  marginLeft: 300,
  x: {label: "Prerequisite concept uses", grid: true},
  y: {label: null},
  color: {legend: true, domain: ["Same chapter", "Earlier chapters"]},
  marks: [
    Plot.barX(top.flatMap((d) => [
      {label: d.label, printed: d.printed, source: "Same chapter", value: d.prerequisite_concepts - d.prerequisite_concepts_earlier_chapters},
      {label: d.label, printed: d.printed, source: "Earlier chapters", value: d.prerequisite_concepts_earlier_chapters}
    ]), {y: "label", x: "value", fill: "source", sort: {y: "-x"}, tip: true, channels: {"In the books": "printed"}}),
    Plot.ruleX([0])
  ]
}));
```

</div>
