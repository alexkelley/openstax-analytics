# Prerequisites

A section **depends on** an earlier section when it uses concepts first defined there.
Edge weight is the number of shared concepts. Data: `mart_section_prerequisites`.

```js
const edges = await FileAttachment("data/prerequisites.csv").csv({typed: true});
const sections = await FileAttachment("data/sections.csv").csv({typed: true});
const cross = edges.filter((d) => d.is_cross_book);
```

<div class="card">

## Which chapters lean on earlier chapters

The three volumes are read as one course: chapters are numbered 1–44 in reading order.
Each cell counts the concepts a chapter (column) uses that were first defined in an
earlier chapter (row). Darker = more shared concepts. Links between sections of the same
chapter are left out, so everything sits above the diagonal.

```js
// One sequence of chapters across all three volumes, in reading order.
const chapterList = d3.sort(
  d3.rollups(sections, (v) => v[0].chapter_title, (d) => d.volume, (d) => d.chapter_number)
    .flatMap(([volume, chs]) => chs.map(([chapter, title]) => ({volume, chapter, title}))),
  (d) => d.volume, (d) => d.chapter
).map((d, i) => ({...d, course: i + 1}));
const courseOf = new Map(chapterList.map((d) => [`${d.volume}.${d.chapter}`, d]));
const chapterLinks = d3.flatRollup(
  edges.filter((d) => !(d.from_volume === d.to_volume && d.from_chapter === d.to_chapter)),
  (v) => d3.sum(v, (d) => d.shared_concepts),
  (d) => courseOf.get(`${d.from_volume}.${d.from_chapter}`).course,
  (d) => courseOf.get(`${d.to_volume}.${d.to_chapter}`).course
).map(([from, to, value]) => ({from, to, value}));
const courseName = (n) => {
  const c = chapterList[n - 1];
  return `Ch ${n}: ${c.title} (Vol ${c.volume} ch ${c.chapter})`;
};
const domain = chapterList.map((d) => d.course);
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
      tip: true,
      channels: {Defines: (d) => courseName(d.from), Uses: (d) => courseName(d.to)}
    })
  ]
}));
```

</div>

<div class="card">

## Strongest cross-volume links

```js
display(Inputs.table(cross.slice(0, 40), {
  columns: ["from_volume", "from_section", "from_title", "to_volume", "to_section", "to_title", "shared_concepts", "concepts"],
  header: {from_volume: "From vol", from_section: "§", from_title: "Defines", to_volume: "To vol", to_section: "§", to_title: "Uses", shared_concepts: "Shared", concepts: "Concepts"},
  width: {concepts: 320},
  rows: 15
}));
```

</div>

<div class="card">

## Most dependent sections

```js
const top = d3.sort(sections, (d) => -d.prerequisite_concepts).slice(0, 20)
  .map((d) => {
    const title = d.section_title.length > 38 ? d.section_title.slice(0, 37) + "…" : d.section_title;
    return {...d, label: `Vol ${d.volume} §${d.section_label} ${title}`};
  });
display(Plot.plot({
  height: 520,
  marginLeft: 340,
  x: {label: "Prerequisite concept uses", grid: true},
  y: {label: null},
  color: {legend: true, domain: ["Same volume", "Earlier volume"]},
  marks: [
    Plot.barX(top.flatMap((d) => [
      {label: d.label, source: "Same volume", value: d.prerequisite_concepts - d.prerequisite_concepts_other_books},
      {label: d.label, source: "Earlier volume", value: d.prerequisite_concepts_other_books}
    ]), {y: "label", x: "value", fill: "source", sort: {y: "-x"}, tip: true}),
    Plot.ruleX([0])
  ]
}));
```

</div>
