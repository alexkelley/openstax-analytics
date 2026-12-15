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
them (row). Darker = more shared concepts. Both axes list every chapter of all three
volumes in reading order (labels are volume.chapter); blank areas are chapter pairs with
no cross-volume link, including all pairs within one volume.

```js
const key = (v, c) => `${v}.${String(c).padStart(2, "0")}`;
const label = (k) => k.replace(/\.0?/, ".");
// Every chapter, in reading order, with its title for tooltips.
const chapterTitle = new Map(sections.map((d) => [key(d.volume, d.chapter_number), d.chapter_title]));
const allChapters = d3.sort(chapterTitle.keys());
const cells = d3.flatRollup(cross, (v) => d3.sum(v, (d) => d.shared_concepts),
  (d) => key(d.from_volume, d.from_chapter), (d) => key(d.to_volume, d.to_chapter))
  .map(([from, to, value]) => ({from, to, value}));
display(Plot.plot({
  width: Math.max(640, width),
  height: Math.max(640, width) - 40,
  marginLeft: 50,
  marginBottom: 50,
  padding: 0.05,
  x: {domain: allChapters, label: "Dependent chapter (vol.chapter)", tickRotate: -90, tickFormat: label},
  y: {domain: allChapters, label: "Defining chapter (vol.chapter)", tickFormat: label},
  color: {scheme: "blues", legend: true, label: "Shared concepts"},
  marks: [
    Plot.frame({stroke: "var(--theme-foreground-faintest)"}),
    Plot.cell(cells, {
      x: "to", y: "from", fill: "value",
      tip: true,
      channels: {
        Defines: (d) => `Vol ${label(d.from)} ${chapterTitle.get(d.from)}`,
        Uses: (d) => `Vol ${label(d.to)} ${chapterTitle.get(d.to)}`
      }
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
