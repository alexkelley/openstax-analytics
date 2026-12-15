# Prerequisites

A section **depends on** an earlier section when it uses concepts first defined there.
Edge weight is the number of shared concepts. Data: `mart_section_prerequisites`.

```js
const edges = await FileAttachment("data/prerequisites.csv").csv({typed: true});
const sections = await FileAttachment("data/sections.csv").csv({typed: true});
const cross = edges.filter((d) => d.is_cross_book);
```

<div class="card">

## Which chapters lean on earlier volumes

Shared concepts between a chapter (column) and the earlier-volume chapter that defined
them (row). Darker = more shared concepts.

```js
const key = (v, c) => `${v}.${String(c).padStart(2, "0")}`;
const cells = d3.flatRollup(cross, (v) => d3.sum(v, (d) => d.shared_concepts),
  (d) => key(d.from_volume, d.from_chapter), (d) => key(d.to_volume, d.to_chapter))
  .map(([from, to, value]) => ({from, to, value}));
display(Plot.plot({
  height: 520,
  marginLeft: 60,
  marginBottom: 50,
  x: {label: "Dependent chapter (vol.chapter)", tickRotate: -90},
  y: {label: "Defining chapter (vol.chapter)"},
  color: {scheme: "blues", legend: true, label: "Shared concepts"},
  marks: [Plot.cell(cells, {x: "to", y: "from", fill: "value", tip: true})]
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
  .map((d) => ({...d, label: `Vol ${d.volume} §${d.section_label} ${d.section_title}`}));
display(Plot.plot({
  height: 520,
  marginLeft: 330,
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
